# Next-gen ecosystem — evaluation and base-architecture comparison (Scope C)

Evaluated 2026-12-13 by fetching the three evaluation remotes into this repository and reading the repos themselves (READMEs, trees, commit history, contracts). Web-sourced descriptions were treated as untrusted claims and checked against the actual code; corrections are noted inline. Quick-glance repos were fetched shallowly (depth 3) for a keep/reject call only.

## TudorAndrei/grocy-next

**Claim check (web claims vs repo):**

| Web claim | Verified in repo | Result |
|---|---|---|
| FastAPI/SQLite/FastMCP rewrite | README: "Python household-management API built with FastAPI, SQLite and FastMCP"; Python 3.13 + uv; MCP at `/api/v2/mcp` (streamable HTTP) | **Confirmed** |
| React frontend | README: the React client **was removed**; current web client is "Native Shell" (NSH 0.8.1) with TSX signals, DOM/Wasm renderer | **Corrected** — not React anymore |
| Compat API pinned to Grocy v4.5.0 | `docs/compatibility.md`: baseline Grocy 4.5.0 commit `21aa5eab…`, OpenAPI file + checksum in `contracts/`; differential test suite runs against a real PHP Grocy 4.5.0 server (UTC and Europe/Bucharest profiles) | **Confirmed, unusually disciplined** |

**Evidence of quality (from the repo):**

- `docs/api-parity-status.md` claims **21 of 21 mandatory API gates verified (100%)**, covering 86 OpenAPI operations and 33 listable entities, with certification artifacts (`contracts/api-certification-results.json` — hashes, run records). Route coverage is explicitly separated from behavioral parity, and skips are not counted as passes — the acceptance framing is stricter than most commercial projects.
- Differential tests against checksum-pinned PHP Grocy, including stock undo booking arrays, permission-replacement ordering, transaction/partial-failure rules, MIME/streaming behavior, LDAP, and libgd-identical image output.
- 652 commits between 2026-10-14 and 2026-12-07 (tip 2026-12-07, PR #14 merged). Very active.
- Backend pytest suite plus fixtures; **no GitHub Actions CI** (their docs say the React client's CI was removed; API checks run as local/profile suites).
- **No `LICENSE` file found at the repo root** (checked `LICENSE` on `main`: absent). Until a license exists, redistribution of this code is legally ambiguous.
- Single main contributor; mobile-app compatibility is a claim to test, not a documented contract (see comparison below).

## miguelangel-nubla/grocy-next

**Claim check:**

| Web claim | Verified in repo | Result |
|---|---|---|
| Enhanced drop-in Docker distribution | `Dockerfile` + `compose.yaml` + `grocy-source` **submodule** (pinned `c2ecb1df` of their own `miguelangel-nubla/grocy-source` fork) — it is real PHP Grocy packaged with extra features | **Confirmed** (drop-in = their fork of grocy source, not upstream master) |
| (mcp-grocy README adds:) "100% compatible", container inventory mgmt, smart-scale/scanner integration, live screens, calorie breakdown | README lists the same features; mechanism is submodule + patches, so stock API behavior is inherited from the PHP codebase | **Consistent with structure**; feature set is additive UI/sensors, not an API change |

**Facts:** MIT license (Bernd Bestel 2017 + Miguel Angel Nubla 2025). Docker CI with multi-arch arm64, `dev` branch channel, protected `latest`. 74 commits, last activity 2026-09-25. Small maintainer surface; the fork pins its own grocy source, so upstream drift is manual.

## miguelangel-nubla/mcp-grocy

**Facts (README + tree):** TypeScript MCP server, published to npm (`mcp-grocy`) and GHCR; MIT; semantic-release CI/CD with commitlint/husky; **532 commits, v2.10.0 released 2026-11-18** — the most actively maintained artifact in this evaluation. Recent work adds OIDC OAuth token acceptance with review-hardening commits and an external contributor PR (#8) — it has real-world usage beyond its author.

**Positioning (verified from README):** an opinionated fork of `saya6k/mcp-grocy-api` that deliberately does **not** expose the whole Grocy API to the LLM; it curates/augments tools to reduce hallucination and call chains. Works with stock upstream Grocy **v4.x+**; recommends (but does not require) their grocy-next backend.

## Quick-glance rejects

| Repo | Observed | Verdict |
|---|---|---|
| hackathi/not-grocy | Last commit 2021-07-03 (merged CI PR); a from-scratch "not grocy" rewrite experiment (Vue.js branch). Dead 5 years | **Reject** — dead; nothing to take |
| datagen24/victual | Active hard fork (tip 2026-12-02, v0.5.5, 27 branches) targeting k3s + PostgreSQL + Helm + Home Assistant, with explicit intent to keep diverging (hashed expiring API keys, own `/api/consumption/*` routes, response-contract snapshot). Dual-license note in `LICENSE.md` | **Reject for adoption** — the API contract intentionally deviates from grocy 4.x, so the mobile apps would break; single-household project. Watch it for patterns (release discipline, HA integration), don't run it |

## Base-architecture comparison — MCP + web + app

Requirements: **MCP** (assistant control), **web** (browser UI), **app** (the grocy mobile apps, which speak the stock Grocy 4.x REST API — they are built against a server version range, not an abstract contract, so any API deviation or version-pin needs a real-device test).

| Criterion | A: upstream + cherry-picks | B: TudorAndrei rewrite | C: nubla drop-in + mcp-grocy |
|---|---|---|---|
| MCP | No native support. Options: cherry-pick konradbjk's PHP adapter (review needed, `mcp/sdk` pre-1.0) or run nubla mcp-grocy as a sidecar (works with 4.x today) | **Native** FastMCP endpoint, curated tools, part of the certified API | **Proven** external server (v2.10.0, OAuth, multi-contributor) against stock API |
| Web | Stock grocy web — mature, exactly upstream | NSH/TSX signals client — new stack, UI parity explicitly out of the certified scope ("browser layout, cameras… outside this completion target") | Stock grocy web + additive container-inventory UI |
| App (mobile) | Stock 4.7.1 API — the apps' native habitat | Pinned **4.5.0** contract: 86 operations certified equivalent, but 4.5.0 ≠ 4.7.1; apps checking server version ranges or newer endpoints are **unverified** — pilot must test a real device | Stock 4.x PHP behavior (their fork is grocy + extras) — app compatibility should hold; their pinned fork lags upstream master |
| Maintenance risk | Lowest: stays on upstream; cherry-picks are ours to rebase. Forks studied are 21–125 commits behind upstream, confirming upstream moves fast | High concentration: single contributor, no LICENSE, no CI, client stack replaced twice already (React → NSH). Parity discipline is exceptional, but bus factor is 1 | Low for mcp-grocy (active, tested); medium for grocy-next (small vendor, manual upstream drift) |
| Effort delta | Cherry-pick + rebase work in Phase B; no migration | Deploy + data migration to a new SQLite schema (import path exists: snapshot import, pinned views/triggers), app re-test | One compose file; data stays in grocy's MySQL/SQLite schema |

## Ranked recommendation

1. **Stay on upstream PHP master and add MCP via the nubla `mcp-grocy` sidecar.** It satisfies all three requirements with the least risk: web and mobile apps keep the stock 4.7.1 API; MCP comes from the most actively maintained, most battle-tested component in this evaluation. Phase B cherry-picks (receipt import, konradbjk MCP adapter if the sidecar proves insufficient, conghongbo fixes, tbrkkup bulk-edit) layer on top without architectural commitment.
2. **Cherry-pick in Phase B** in this order: konradbjk MCP adapter (only if we prefer in-process MCP over the sidecar after review), oliversum-ch logout fix, conghongbo fix chain, tbrkkup bulk-edit, oliversum-ch receipt-import chain if receipts are wanted.
3. **Pilot TudorAndrei/grocy-next in the homelab as an experiment, not a platform switch.** Two gates before any wider consideration: (a) the missing LICENSE must be resolved with the author, (b) a real grocy mobile app must pass daily-driver tasks against the pinned 4.5.0 compat API. Its parity certification is the most credible rewrite evidence I have seen, but the bus factor and license are disqualifying for production today.
4. **nubla grocy-next only if container-inventory features become a requirement** — otherwise it adds a fork pin we don't need.
5. **not-grocy, victual: rejected.** Dead, and deliberately API-divergent respectively.

## Homelab pilot order

1. **mcp-grocy against our current grocy** (one container, one API key): exercise stock query, purchase, chore-complete tools; check OAuth option against our auth.
2. **TudorAndrei grocy-next** compose stack on a spare instance: create admin key, run the mobile app against it (purchase → consume → stock list), exercise `/api/v2/mcp` with a desktop assistant, note anything the app can't do.
3. Only if (2) raises interest: repeat with **nubla grocy-next** + mcp-grocy pairing to see their container-inventory UX in practice.
