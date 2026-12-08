# Parked-entry recheck (2026-12-08 k)

Generic wording only (public repo). Four read-only subagents (one per skill group) checked all 88 parked entries against current skill text; reports are in the conversation, dumps in the git-ignored `tmp-examples/parked_*.md`. No scripts were run by the subagents.

## Section index

1. Requirements
2. Round: recheck of all parked entries
3. Open research items
4. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Recheck all parked entries | 2026-12-08 |

## 2. Round: recheck of all parked entries

Tier: B (88 entries, churned target).

| Check | Status | Finding |
|---|---|---|
| Skill text read | done (subagents) | 7 fixed, 33 partly fixed, 48 open, 0 stale |
| Reproduction | not done | text-only check |

Fixed (candidates for `already-present`), by group: hpc-job-scripts grep-limits row; hpc-resource-allocation `du` timeout row; hpc-python-code installed-version row; triage rows on rework-inventory approval (three entries) and limit-reached placement.

## 3. Open research items

- Partly fixed rows need a decision per remaining gap (not closed).
- Largest open clusters: job-opportunity-watch s4/s5/ledger gaps (about 8), keypoint-moseq/deeplabcut-hpc cluster-run practices (about 20), openalex scheduled digests (2).

## 4. Log

- 2026-12-08: recheck done, no dispositions recorded yet.

## 5. Dispositions and rework proposal (2026-12-08)

Recorded `already-present` for the 7 fixed entries (hpc-job-scripts 2, hpc-python-code 1, triage 4 minus none; 36, 121, 229, 478, 494, 536, 550) in the ledger, copied back to the home folder. Everything else stays parked.

### Proposal: rework of the job-opportunity-watch ledger route (s4/s5)

Entries (by title): items outside the s2 queue have no s4 path; rows from `jw_opp_upsert` are not in the cross-week parquet ledger or the report; two ledgers diverge; no documented way to write duplicate and unreadable rows; deadline placeholder for items without a deadline; a lead found in s5 may already be in the ledger; failed source links need a manual-check route; masking warnings from sibling helpers. Tier B (churned target: four files flagged `rework-or-defer` by `patch_gate()`, no rework logged; 6+ reports).

Reproduction: read only (no run). `jw_stage_close("s4")` upserts `opportunities.parquet` from the s4 classified rows (`jw_pipeline.R` jw_ledger_upsert); `jw_opp_upsert()` (`jw_state.R`) writes `state/opportunities.tsv`, a pre-pipeline file that `jw_report.R` never reads; `jw_gate_s4` fails any s4 row whose id is not a non-expired s3 candidate (`s4_coverage`); the s4 decision enum has `rejected_title` and `classified` only.

Underlying design problem: the pipeline refactor added a parquet ledger fed only by the s4 queue, but the older tsv ledger and its helper stayed documented, so an assistant holding a lead from outside the queue has two wrong routes (tsv upsert, invisible) and no right one.

Fix ladder: rung 3 (code and structure), because three text fixes in this area already failed to remove the gap (documented as a limit in s5 text).

| Rule or object | Why it exists | Decision |
|---|---|---|
| s4 coverage gate: rows must match pending candidates | catches typos and missed items | keep; allow rows flagged `extra` (new logical column or `decision = "extra"`), validated like classified rows |
| `jw_opp_upsert()` and `state/opportunities.tsv` | pre-pipeline ledger | merge: make `jw_opp_upsert()` write the parquet ledger (or stop with a pointer), one-time import of existing tsv rows, drop from docs |
| `jw_ledger_upsert()` | fills ledger on s4 close | keep; add duplicate-id check against ledger before an extra row is added |
| s5 "limit" paragraph | documents the missing route | replace by the new route |
| `decision` enum (`rejected_title`, `classified`) | contract | add `duplicate` and `unreadable` (need `note`, no class) or document a notes convention |
| NA deadline | placeholders were used | document NA as the value; report already prints n/a (done in code) |
| new `jw_ledger_find(employer, title)` | lookup before calling a lead new | add, mention in s5 and s4 text |
| failed-link list in report | shows problems | extend to call `jw_find_replacement()`; mark repeat JS-only sources "manual check" |
| masking warnings note | benign | one line in `state-and-files.md` |

Files: `scripts/pipeline/jw_contracts.R` (9.5 KB), `jw_pipeline.R` (22 KB), `jw_report.R`, `tests/test_pipeline.R`; references `stage-s4-classify.md`, `stage-s5-discover.md`, `state-and-files.md`, `classification.md`. All SKILL.md sizes unchanged (9.4 KB). Other candidates from `usage_churn_files`: `portal-quirks.md` (14.6 KB, over 12 KB) and `pipeline.md` (13.3 KB) are defer unless touched; this rework would not edit them.

Not verified: the extra-row route has not been built or tested; the report/`jw_report.R` change (failed links) needs a real run.

## 6. Rework built (2026-12-08)

ledger route: `jw_s4_extra()`, `jw_ledger_find()`, `jw_ledger_import_tsv()`; decision enum gains extra, duplicate, unreadable (notes required); gate exempts extra; legacy `jw_opp_upsert`/`jw_opp_expire`/tsv removed. Tests 117 green in test_pipeline.R (was 90; all four files 256 expectations). Entries 321, 326, 327, 330, 331, 336, 341 recorded as fix; 343 (failed-link report) not addressed, stays parked. Not verified: a real data folder (the tsv import and the report summary were tested on synthetic data only); `jw_opp_expire` removed without replacement (ledger statuses change through s4 amend).
