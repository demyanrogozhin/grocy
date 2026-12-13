# Active community branches — evaluation (Scope B)

Evaluated 2026-12-13 against `upstream/master` = grocy/grocy @ `7104a984` (tip 2026-12-12, release 4.7.1 dated 2026-09-04). Same data method as `legacy-branches.md` (pre-fetched refs, merge-base divergence, diffstat). No merges or cherry-picks performed.

Bare `refs/remotes/<remote>` entries are fetch-refspec artifacts duplicating each remote's default tip and are not listed as rows. Verdicts: **CHERRY-PICK** / **ADOPT-BRANCH** / **REJECT**.

## conghongbo/grocy (21 refs)

Two independent lines of work on one fork: (1) a chain of upstream-issue-referenced bugfixes and small features in stock Blade/JS style, and (2) an agentic React-frontend migration experiment (React + Vite + Vitest under `frontend/`, transcripts and week reports committed under `alaric/`, `evidence/`). The `fix/*` and `feature/*` branches are cumulative prefixes; commits are small and individually self-contained.

| Branch | Last commit | Behind/ahead | Adds (clusters) | Quality | License | Risk | Verdict |
|---|---|---|---|---|---|---|---|
| `fix/2945-chore-name` | 2026-08-09 | 54 / 12 | Chore name in tracking notification (#2945), date-picker fixes across fields | Upstream-style Blade/JS edits, no tests | Untouched | small, focused | **CHERRY-PICK** — `Fix chore name missing from context menu tracking notification` + the multi-field date-picker fix |
| `fix/tasks-clear-assignment-filter` | 2026-08-09 | 54 / 12 | Task filter reset fix | same | Untouched | superset of #2945 branch | **CHERRY-PICK** (this tip rather than 2945; one more fix, same base) |
| `fix/tasks-assignment-exact-match` | 2026-08-09 | 54 / 19 | + exact-match assignment filter, shopping-list total fix | same | Untouched | cumulative | **CHERRY-PICK** individual commits (#tasks filter, shopping total) |
| `fix/2774-product-duplicate-name-error` | 2026-08-15 | 54 / 26 | + duplicate product name error (#2774), combobox keyboard fix, product copy fix, Feature #2847 | same | Untouched | cumulative | **CHERRY-PICK** — the #2774 and #2847 commits are the cleanest upstream-style units in the fork |
| `fix/2781-partial-consumption-open` | 2026-09-06 | 54 / 30 | + auto-open remaining stock after partial consumption (#2781), low-stock badge | same | Untouched | cumulative | **CHERRY-PICK** — #2781 commit; low-stock badge is UI-choice, optional |
| `feature/2796-ical-action-links` | 2026-09-01 | 54 / 24 | iCal action links for chores (#2796 lineage), CalendarApiController addition (+88 lines openapi) | same; adds API surface | Untouched | new API endpoints need upstream review | **CHERRY-PICK** if calendar action links are wanted; otherwise skip |
| `feature/shopping-list-low-stock-reminder` | 2026-09-19 | 54 / 50 | + low-stock reminder, meal-plan shopping shortage sources, battery UI | same | Untouched | cumulative | **CHERRY-PICK** selected commits (reminder logic) |
| `feature/ical-chore-status-details` | 2026-09-13 | 54 / 48 | + iCal chore status details, RecipesService shopping-requirement reconciliation (+357) | same | Untouched | cumulative | **CHERRY-PICK** selected |
| `feature/ical-edge-case-tests` | 2026-09-19 | 54 / 56 | + edge-case handling, first real PHP test (`test/IcalChoreDescriptionServiceTest.php`), inventory UI | tests added | Untouched | cumulative | **CHERRY-PICK** the test + edge-case commits |
| `feature/low-stock-reminder-count` | 2026-09-19 | 54 / 60 | + singular/plural reminder strings | same | Untouched | cumulative tip of feature chain | **CHERRY-PICK** selected; this is the tip of the non-experiment chain |
| `fix/2721-inventory-freezer-due-date` | 2026-09-27 | 54 / 67 | + freezer due-date prefill (#2721), transfer/recipes UX | same | Untouched | cumulative | **CHERRY-PICK** the #2721 commit |
| `workflow-a-big-prompt` | 2026-10-01 | 54 / 71 | Agentic frontend experiment: autonomous React Tasks pilot | `frontend/tests/client.test.ts`; experiment commits + baseline | Untouched | experiment artifact | **REJECT** — experiment branch |
| `workflow-b-plan-execute` | 2026-10-01 | 54 / 74 | Workflow B pilot + committed transcript (`evidence/workflow-b/transcript.md` +499) | adds `PrepareReactPilot.php`, `ReactAssetsTest.php` | Untouched | evidence files in tree | **REJECT** |
| `workflow-c-iterative` | 2026-10-01 | 54 / 73 | Workflow C pilot + transcript | integration tests | Untouched | evidence files | **REJECT** |
| `alaric/task-plan-first` | 2026-10-07 | 54 / 75 | React migration stage 1 + `alaric/doc/` API catalogues (+11k lines of generated docs) | Vitest suite | Untouched | parallel frontend stack | **REJECT** — diverges from upstream's no-build vanilla JS |
| `refactor/react-frontend` | 2026-10-10 | 54 / 84 | Full React Tasks/Chores/Batteries migration (merged PR #26) | frontend tests | Untouched | 25.8k insertions; replaces Blade views wholesale | **REJECT** — a different frontend product; conflicts with every future upstream UI change |
| `master` (= default ref) | 2026-10-10 | 54 / 98 | Experiment chain + React migration merged; 67 commits | mixed | Untouched | fork's master IS the experiment | **REJECT** |
| `week1-d-baseline-tests-evidence` | 2026-10-11 | 54 / 101 | + committed test report / CSV / message files | — | Untouched | process artifacts | **REJECT** |
| `week2-d-e2e-regression` | 2026-10-11 | 54 / 99 | + Week 2 E2E results docs | — | Untouched | process artifacts | **REJECT** |
| `release` | 2026-03-06 | 89 / 0 | Nothing (stale) | — | — | — | **REJECT** |

## tbrkkup/grocy-with-receipts (21 refs)

A personal-deployment fork built iteratively (German commit messages, `CLAUDE.md`/`ROADMAP` agent docs committed to the tree, a 1663-line standalone `public/grocy-import.html` widget, dedicated `test-deploy` branches). Feature clusters: receipts entity + web UI + stock-entry linking; native bulk-purchase („Sammeleinkauf") upload/analyze/import with an AI analysis service; store/chain→branch location hierarchy; equipment groups + locations with Playwright E2E tests; origin country/quality per purchase; bulk-edit with new API endpoints; create-new-from-select dialogs.

| Branch | Last commit | Behind/ahead | Adds (clusters) | Quality | License | Risk | Verdict |
|---|---|---|---|---|---|---|---|
| `bulk-edit` | 2026-08-01 | 54 / 3 | Bulk-select toolbar + bulk edit/delete API (`StockApiController` +417, `GenericEntityApiController` +181, `bulkselect.js`) | 3 clean commits, focused | Untouched | small; touches two API controllers | **CHERRY-PICK** — the most committable unit in this fork |
| `feature/bulk-edit-entities` | 2026-06-30 | 58 / 9 | Earlier bulk-edit sweep (9 commits, WIP subjects) | WIP-labeled commits | Untouched | superseded by `bulk-edit` | **REJECT** — use the `bulk-edit` tip |
| `feature/product-origin-and-quality` | 2026-08-01 | 58 / 4 | Origin country + quality per purchase: migrations (0257), master-data pages, purchase form, price-history split | 4 commits, includes PR description docs | Untouched | new migrations + entities; schema opinion | **CHERRY-PICK** only if origin/quality tracking is a requirement |
| `claude/friendly-planck-kj8nev` | 2026-08-01 | 58 / 4 | Receipts entity + `receipt_id` on purchases + receipts web UI (list/form/upload) | 4 commits; `CLAUDE.md` committed (drop when cherry-picking) | Untouched | schema change on purchases | **CHERRY-PICK** if a receipts feature is wanted; strip the `CLAUDE.md` commit |
| `claude/equipment-receipt-association` | 2026-07-01 | 58 / 25 | + equipment↔receipt bidirectional links, receipt form stock-entry table | 23 commits | Untouched | cumulative, larger | **REJECT** as unit; take ideas if receipts land |
| `claude/equipment-search-descriptions-3juh8m` | 2026-07-01 | 58 / 20 | + equipment search over descriptions | 19 commits | Untouched | cumulative | **REJECT** as unit; single commit re-doable |
| `claude/grocy-receipts-ui-cdoywi` | 2026-06-30 | 58 / 19 | Bulk receipt-linking + first bulk-edit sweep | 18 commits | Untouched | cumulative | **REJECT** |
| `claude/grocy-receipts-feedback-xxvlwv` | 2026-07-05 | 58 / 27 | + receipt number field, receipt column in stock entries | 26 commits | Untouched | cumulative | **REJECT** |
| `claude/equipment-locations-and-groups-vtrvme` | 2026-07-07 | 58 / 89 | Equipment groups as own entity, location hierarchy phases, Playwright E2E (`tests/e2e/equipment-groups.e2e.js`) | E2E test added | Untouched | big; migration renumbering for test-deploy | **REJECT** as unit |
| `claude/location-hierarchy` | 2026-07-06 | 58 / 86 | Location hierarchy (parent locations, path display) | 66 commits | Untouched | big | **REJECT** as unit |
| `claude/location-branches-concept-3bdkzx` | 2026-07-07 | 58 / 131 | + store chain→branch hierarchy, native bulk-purchase phases 1–4 | 91 commits | Untouched | big | **REJECT** as unit |
| `receipt-ocr-aliases` | 2026-07-07 | 58 / 133 | + OCR alias learning (merged into test-deploy) | 92 commits | Untouched | big | **REJECT** as unit |
| `herkunftsland-und-guete-des-produktes` | 2026-08-01 | 58 / 145 | Origin/quality concept + create-new-dialog chain | 104 commits | Untouched | big | **REJECT** as unit |
| `create-new-dialog` | 2026-08-04 | 58 / 145 | Create-new-from-select dialogs (phases C–E) + Playwright proof | 104 commits | Untouched | big | **REJECT** as unit |
| `feature/product-origin-and-quality-test-deploy` | 2026-08-09 | 58 / 159 | Everything above + origin/quality learning per receipt text | 117 commits | Untouched | fork's effective tip | **REJECT** — whole-fork snapshot |
| `test-deploy-01-branch` | 2026-08-09 | 58 / 159 | Same tip (deploy mirror) | same | Untouched | duplicate | **REJECT** |
| `fix-save-and-add-other` | 2026-07-01 | 58 / 29 | "Save & add another" list refresh (tasks, receipts) | 24 commits | Untouched | cumulative; the two fix commits are small | **CHERRY-PICK** the two "Save & add another" commits only |
| `bulkedit` | 2026-07-05 | 58 / 50 | Bulk-edit UI overhaul (toolbar pinning, shift-click ranges) + import widget | 40 commits; commits `grocy-import.html` (+1016 standalone page) and `CLAUDE.md` | Untouched | widget + agent docs in tree | **REJECT** — UI polish chain entangled with widget/docs commits |
| `claude/half-external-import-feature-gp02gn` | 2026-07-05 | 58 / 5 | Only `grocy-import.html` (+1215) + `CLAUDE.md` (+291) | standalone artifact | Untouched | not upstream-shaped | **REJECT** — standalone widget, no server integration |
| `master` (= bare default ref) | 2026-06-25 | 58 / 0 | Nothing (stale) | — | — | — | **REJECT** |

## konradbjk/grocy (3 refs)

| Branch | Last commit | Behind/ahead | Adds (clusters) | Quality | License | Risk | Verdict |
|---|---|---|---|---|---|---|---|
| `codex/mcp-api-adapter` | 2026-11-07 | 21 / 1 | **Native in-process MCP API adapter**: `services/McpService.php` (+647), `McpOperationRegistry.php` (+122), self-test harness (`.devtools/test_mcp.php`, +885), `docs/mcp-server.md`, `AGENTS.md`, Alpine deployment notes, security hardening; adds `mcp/sdk ^0.9.0` | Single squashed commit (+3709/−61 across 31 files); PHP 8.5 constraint narrowed to `>=8.5.12 <8.6`; no CI/tests beyond the bundled harness | Untouched (MIT) | 1 giant commit needs splitting for review; `mcp/sdk` is pre-1.0; MCP exposure of the full API needs an auth/permission review before serving to assistants | **CHERRY-PICK** candidate — directly serves the MCP goal with no sidecar; review in Phase B against our API-key and permission model |
| `master` (= bare default ref) | 2026-09-16 | 21 / 0 | Nothing | — | — | only 21 behind upstream | **REJECT** as branch |

## Scope B summary

- **conghongbo**: cherry-pick the issue-referenced fix commits (#2774, #2781, #2796/#2847, #2945, tasks-filter fixes, #2721) in Phase B; reject the React-migration/experiment chain entirely.
- **tbrkkup**: cherry-pick `bulk-edit` (3 commits) and optionally the receipts entity (stripped of `CLAUDE.md`/widget commits); the remaining location-hierarchy/bulk-purchase work (≈14k insertions at the fork tip over 117 commits, single-deployment shaped) yields ideas only, not committable units.
- **konradbjk**: the MCP API adapter is the single most on-target artifact in the whole evaluation; one commit, needs review + splitting.

License sanity: no branch in this scope modifies a license file. Commit-hygiene caveat for all tbrkkup cherry-picks: skip the `CLAUDE.md`, `ROADMAP*`, `evidence/`, and `public/grocy-import.html` commits; they are deployment/agent artifacts, not product code.
