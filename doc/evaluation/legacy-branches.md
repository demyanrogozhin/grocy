# Legacy community branches — evaluation (Scope A)

Evaluated 2026-12-13 against `upstream/master` = grocy/grocy @ `7104a984` (tip 2026-12-12, release 4.7.1 dated 2026-09-04). Data gathered from the pre-fetched refs in this repository; divergence numbers are `git rev-list --left-right --count upstream/master...<ref>` (behind / ahead), diffstat is against the merge-base. No merges or cherry-picks were performed in this phase.

Rows below cover every ref on the three remotes. The bare `refs/remotes/<remote>` entries left by the original fetch setup duplicate each remote's default tip and are not listed as rows.

Legend for verdicts: **CHERRY-PICK** (take specific commits onto upstream master), **ADOPT-BRANCH** (run the fork as-is), **REJECT**.

## chrisi0801/grocy-modern (6 refs)

One line of cumulative work; the five `claude/*` branches are prefixes of the same chain (shared base, growing ahead counts), so they are one feature stack, not five options. `master` itself is a stale pre-fork snapshot (0 ahead, 54 behind) and holds none of the fork's work.

| Branch | Last commit | Behind/ahead | Adds (clusters) | Quality | License | Risk | Verdict |
|---|---|---|---|---|---|---|---|
| `claude/forms` (= tip of `claude/grocy-modern-design-redesign-pyvd3g`) | 2026-10-18 | 24 / 40 | Full stack: household budget (`BudgetService.php`, +1226 lines), AI barcode lookup (`BarcodeLookupService.php`, +1031, adds `anthropic-ai/sdk` dep), multi-household profiles, mobile-first theme (`grocy_theme.css` +2156), unit-conversion stock counting, Docker CI | Adds `docker-image.yml` CI only; no tests; large hand-written JS/CSS in upstream's vanilla style; composer bump of escpos-php | Untouched (MIT) | 24 commits behind; every feature lands in the same snapshot; barcode AI requires a paid Anthropic API key | **REJECT** — personal UX/stack divergence, no tests, and the budget/profile features are snapshot-sized, not commit-sized |
| `claude/barcode` | 2026-10-18 | 24 / 37 | Same chain minus the final forms/redesign commits | same | Untouched | same | **REJECT** — same stack, earlier point |
| `claude/profile` | 2026-10-17 | 24 / 34 | Chain up through profiles | same | Untouched | same | **REJECT** — prefix of the same chain |
| `claude/haushaltsbudget` | 2026-10-05 | 24 / 33 | Chain up through the budget feature | same | Untouched | same | **REJECT** — prefix of the same chain |
| `claude/grocy-modern-design-redesign-pyvd3g` | 2026-10-18 | 24 / 40 | Identical tip to `claude/forms` (same last commit, same diffstat) | same | Untouched | duplicate of forms | **REJECT** — duplicate tip |
| `master` | 2026-07-21 | 54 / 0 | Nothing (stale upstream snapshot) | — | — | — | **REJECT** — no fork content |

If the budget or multi-household profiles ever become requirements, the only viable path is a fresh re-implementation; the 20k-line snapshot diff is not cherry-pickable in units.

## oliversum-ch/grocy (6 refs)

A receipt-import (OCR) fork: parses German/Swiss supermarket receipts (Aldi CH, Lidl CH/DE, Migros) via PaddleOCR, with PHP services, a browser OCR pipeline, fixtures and unit tests, plus small fixes. The `codex/grocy-4.7.0*` branches are earlier points of the same chain; `master` and the bare default ref are the current tip and have merged upstream 4.7.1.

| Branch | Last commit | Behind/ahead | Adds (clusters) | Quality | License | Risk | Verdict |
|---|---|---|---|---|---|---|---|
| `master` (= default ref) | 2026-11-23 | 24 / 45 | Receipt import (parser + service + viewjs + CSS), PaddleOCR integration, logout fix, Migros/Lidl/Aldi parsing rules | **Best in class of the legacy set**: adds `tests/` PHP unit tests + fixtures, `patch-release.yml` CI, disciplined commit subjects; keeps merging upstream (4.7.1 merged on `codex/grocy-4.7.1` lineage) | Untouched (MIT) | 24 behind upstream master; receipts feature adds migrations and a browser-OCR stack (new deps) | **CHERRY-PICK** candidates (Phase B, in order): (1) `Fix logout without an access token` (2026-09-01, small), (2) the receipt-import parser/service/test chain if receipt import is a requirement — review migration and yarn.lock changes |
| `codex/grocy-4.7.1` | 2026-09-07 | 24 / 42 | Tip minus the Oct/Nov receipt parsing rules | same | Untouched | stale prefix of master | **REJECT** as a branch; take commits from master instead |
| `codex/grocy-4.7.0-logout-fix` | 2026-09-01 | 37 / 41 | Chain + logout fix | same | Untouched | 37 behind (pre-4.7.1 merge) | **REJECT** as a branch; the logout fix is the cherry-pick unit |
| `codex/grocy-4.7.0` | 2026-08-31 | 37 / 40 | Chain without logout fix | same | Untouched | stale prefix | **REJECT** |
| `codex/receipt-import` | 2026-08-14 | 89 / 38 | Receipt import without later parsing rules | same | Untouched | 89 behind — old base | **REJECT** |
| `codex/add-location-dropdown-to-equipment` | 2025-12-29 | 108 / 1 | Single commit: location dropdown in equipment views | No tests; tiny | Untouched | very old base (108 behind) | **REJECT** — upstream equipment has moved on; re-implement if wanted |

## tjhowse/grocy (4 refs)

| Branch | Last commit | Behind/ahead | Adds (clusters) | Quality | License | Risk | Verdict |
|---|---|---|---|---|---|---|---|
| `2739_Preserve_purchase_modal_shoppinglist_workflow` | 2025-05-24 | 125 / 1 | One commit (7 insertions): send `CloseLastModal` from stock overview/entries handlers instead of the purchase modal | No tests; trivial diff | Untouched | base is 125 commits behind (2025) | **REJECT** as a branch. Optional: if the modal-close regression (grocy issue #2739 context) still reproduces on 4.7.1, re-do the 7-line change upstream-style rather than cherry-picking onto a stale base |
| `master` (= bare default ref) | 2025-04-02 | 125 / 0 | Nothing (stale upstream) | — | — | — | **REJECT** |
| `release` | 2021-07-16 | 929 / 0 | Nothing (squashed 2021 snapshot) | — | — | — | **REJECT** |

## Scope A summary

- Nothing in the legacy set justifies adopting a branch.
- One fork, **oliversum-ch**, shows upstream-compatible engineering (tests, fixtures, CI, regular upstream merges) and yields the only concrete cherry-pick units in this scope: the logout fix and, if wanted, the receipt-import OCR chain.
- chrisi0801 and tjhowse hold no committable units; their ideas (budget, profiles, AI barcode) would need fresh implementations.

License sanity: no branch in this scope modifies any license file; all remain under grocy's MIT inheritance.
