# Docker expression: grocy (int/mcp) + mcp-grocy sidecar

Self-built stack for arm64 routers (OpenWrt) and x86 hosts:

- **grocy** - built FROM the operator's branch `demyanrogozhin/grocy@int/mcp`,
  pinned to the exact commit in `SRC_SHA` (default:
  `eaa206dee0c50ae896db630713829678b9f44669`). Single container with
  php-fpm (8.5, extensions per upstream requirements) + nginx, based on
  multi-arch `php:8.5-fpm-alpine`.
- **mcp-grocy** - published multi-arch image
  `ghcr.io/miguelangel-nubla/mcp-grocy:v2.10.0`
  (linux/arm64 + linux/amd64, manifest-verified 2026-12-13), HTTP transport
  enabled, reachable only inside the compose network by default.

The operator runs this stack; nothing here deploys anything.

## Files

| File | Purpose |
| --- | --- |
| `Dockerfile` | grocy app image; fetches the pinned commit, compiles PHP extensions, installs composer + yarn production deps |
| `compose.yaml` | grocy (port 8080 host default, `./data` persistence) + mcp-grocy (internal only), healthchecks, router-safe restart policy |
| `.env.example` | copy to `.env`: port, tags, source pin, secret file instructions |
| `.hadolint.yaml` | lint config for `Dockerfile` (documents the two deliberate ignores) |
| `nginx.conf`, `entrypoint.sh` | vhost (root `/app/public`, try_files rewriting) and data-dir bootstrap |
| `.dockerignore`, `.gitignore` | keep runtime state (`data/`, `secrets/`, `.env`) out of builds and git |

## First run

```sh
cd docker
cp .env.example .env
mkdir -p secrets
printf 'PUT-YOUR-GROCY-API-KEY-HERE' > secrets/grocy_api_key   # see below
openssl rand -hex 32 > secrets/mcp_http_access_token
docker compose build          # add --platform linux/arm64 when cross-building
docker compose up -d
```

1. Open `http://<router>:8080`, log in (`admin`/`admin`), **change the password**.
2. User menu -> "Manage API keys": create a key and put it into
   `secrets/grocy_api_key`, then `docker compose up -d mcp-grocy` (restarts the
   sidecar with the real key; the file never leaves the operator host).
3. MCP clients connect to `http://mcp-grocy:8080/mcp` **from inside the compose
   network** (e.g. a client container), using
   `Authorization: Bearer <contents of secrets/mcp_http_access_token>`. To serve
   it on the LAN instead, add a `ports:` mapping to the `mcp-grocy` service
   yourself - the token then is mandatory, keep it secret.

Secrets are files mounted from `./secrets/` (write-only policy: nothing is
embedded in images or compose files; `secrets/` is git- and dockerignored).

## Verification status

2026-12-14 GHCR build note: opcache ships compiled-in on php:8.5-fpm-alpine;
`docker-php-ext-enable opcache` is NOT used (it errors on built-in modules). (2026-12-13)

Verified offline (no docker daemon on the build host):

- Base and sidecar image availability + arm64 support, via registry manifest
  index queries: `php:8.5-fpm-alpine` (linux/amd64, linux/arm64), `composer:2`,
  `node:24-alpine` (multi-arch), `ghcr.io/miguelangel-nubla/mcp-grocy:v2.10.0`
  (linux/amd64 + **linux/arm64**).
- No-docker build rehearsal (2026-12-13, on the build host): the js build is
  the only node version constraint in the tree - `@zxing/library@0.23.0`
  (yarn.lock) declares `engines.node >= 24.0.0`, so `yarn install
  --frozen-lockfile --production` hard-fails on node 22 and completes on
  node 24. Hence `NODE_IMAGE=node:24-alpine` (multi-arch manifest verified).
  The php side rehearsed clean on PHP 8.5.13 with the required extension set
  (composer install --no-dev into `packages/` per composer.json `vendor-dir`,
  migrations + login + API-key product query verified on a throwaway SQLite
  data dir via `php -S`).
- ARG consistency: the same `SRC_SHA` pin recorded in `Dockerfile`,
  `compose.yaml` and `.env.example`; extension list checked against
  `helpers/PrerequisiteChecker.php` (`REQUIRED_PHP_EXTENSIONS`,
  `REQUIRED_PHP_VERSION = 8.5.0`) and `composer.json` (`php: 8.5.*`).
- Build assembly mirrors upstream semantics: `composer install --no-dev`,
  `yarn install --production` (project `.yarnrc` -> `public/packages`),
  `data/config.php` bootstrap from `config-dist.php`, webserver root at
  `public/` with try_files rewriting.

Not tested (needs a docker host with arm64 - operator side, or binfmt/qemu):

- `docker build --platform linux/arm64` end-to-end and container boot
  (php-fpm + nginx startup, healthchecks, first-boot migration timing).
- Runtime behavior of grocy int/mcp itself and the mcp-grocy -> grocy API path.

If arm64 emulation is available later, the check is simply:
`docker compose build --platform linux/arm64 && docker compose up -d`.

## Update procedure

1. Back up: `tar -czf ../grocy-data-$(date +%F).tgz data/` (from `docker/`).
2. Pick the new pin: `git ls-remote origin int/mcp` and put the full sha into
   `.env` (`SRC_SHA=...`) - it overrides the defaults in `compose.yaml` and the
   `Dockerfile` ARG.
3. `docker compose build --pull && docker compose up -d`.
   grocy runs its database migrations automatically on the first request.
4. Optional: bump `MCP_GROCY_TAG` in `.env` to the newest mcp-grocy release and
   `docker compose pull mcp-grocy`.

## Rollback

- Image: the previous build stays until pruned. Before rebuilding, tag it:
  `docker tag grocy-int-mcp:local grocy-int-mcp:previous`; then rollback with
  `docker tag grocy-int-mcp:previous grocy-int-mcp:local && docker compose up -d grocy`.
- Data: grocy database migrations are **one-way**. To roll back data, stop the
  stack and restore the backup tarball from step 1 (or the pre-migration state
  of `data/grocy_ide.db`).

## OpenWrt notes

- **Kernel/storage**: install the docker packages from the OpenWrt feed
  (`docker`, `dockerd`, `docker-compose` via `opkg` or in the image builder);
  docker needs kernel modules for overlayfs, loop devices and nftables/iptables.
  Put docker's data root on persistent storage formatted ext4 or f2fs - not on
  the squashfs overlay; overlay2 on squashfs-backed storage is a common failure.
- **Memory**: routers have no swap and little RAM. Grocy's first-boot migration
  and the UI can be memory-hungry; keep the `deploy.resources.limits.memory`
  (uncomment in `compose.yaml`, ~512M) and leave headroom for mcp-grocy
  (node, ~100-200M). OOM on a router takes out dnsmasq/wifi daemons too.
- **Firewall**: docker inserts its own nftables/iptables rules and does DNAT
  for published ports, bypassing OpenWrt's zone model. Published ports
  (`GROCY_PORT` by default 8080) become reachable from **all** interfaces
  including WAN unless you restrict them. Keep the docker bridge in its own
  untrusted firewall zone with no WAN forwarding, or bind the port to LAN only
  (`"127.0.0.1:8080:80"` / `"<lan-ip>:8080:80"` in `compose.yaml`).
- **Port conflicts**: 8080 is LuCI's default on some builds; 9000 (php-fpm
  fastcgi) and 8081-8090 ranges are also common on router images. The only
  host-facing port here is `GROCY_PORT`; mcp-grocy has none by default.
- **DNS**: docker's embedded DNS (127.0.0.11 inside containers) does not
  clash with dnsmasq on the router; service names resolve inside the compose
  network (`mcp-grocy` reaches grocy as `http://grocy`).
- **cgroups**: recent OpenWrt kernels ship cgroup v2; older ones need the
  cgroup mount fixes from the OpenWrt docker feed. If containers fail to start
  with `oci runtime error`, check `kmod-cgroup*` packages.
- **Updates over SSH**: run the update procedure inside a `tmux`/`screen`
  session - a dropped SSH connection mid-`compose build` leaves dangling state.
- **Do not** run watchtower-style auto-updates on this stack: the grocy image
  is pinned to a commit and database migrations are one-way; update deliberately.

## Notes

- LDAP authentication is **not** compiled in (not in grocy's required
  extension list). If needed: add `openldap-dev` to the build deps and
  `ldap` to `docker-php-ext-install` in `Dockerfile`.
- SQLite on Alpine is newer than the Debian stable version upstream mentions;
  grocy-on-Alpine (linuxserver, grocy-next) works in practice. The app checks
  `>= 3.40`, Alpine's sqlite satisfies that.
- If a future mcp-grocy release ever drops arm64, pin the last arm64 tag - or
  build it from source instead: their repo ships a `node:22-alpine`
  multi-stage Dockerfile (`git clone https://github.com/miguelangel-nubla/mcp-grocy`,
  `docker build -t mcp-grocy:local .`, then set `MCP_GROCY_TAG=local` and add a
  `build:` section for the service in `compose.yaml`).
- Timezone is UTC (`php.ini-production` default); override by mounting a php
  ini snippet if the operator wants local time in the UI.

## Pull-not-build (GHCR)

`docker.yml` workflow builds this Dockerfile on a native
arm64 GitHub runner and publishes `ghcr.io/demyanrogozhin/grocy-int:latest`(+sha tag).
On the router:

```sh
docker compose -f compose.yaml -f compose.pull.yaml pull
docker compose -f compose.yaml -f compose.pull.yaml up -d
```
