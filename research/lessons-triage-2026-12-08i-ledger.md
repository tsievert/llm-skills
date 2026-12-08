# Parked-entry recheck and triage-process rework plan (2026-12-08 i)

Generic wording only (public repo). Created 2026-12-08. Reports from four read-only subagents (one per skill group) over 115 parked entries are in the git-ignored `tmp-examples/report_a.md` to `report_d.md`; they are not committed.

## Section index

1. Requirements
2. Round: parked-entry recheck
3. Round: plan for one rework of the patch-gate and rework mechanism
4. Open research items (from the recheck)
5. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Check whether long-parked entries are fixed or need research now | 2026-12-08 |
| R2 | Plan one rework of `triage-method.md` and `rework.md` that absorbs the parked triage-process entries; close fixed and stale entries; apply two cheap fixes | 2026-12-08 |

## 2. Round: parked-entry recheck

Tier: B (115 entries, churned target).

| Check | Status | Finding |
|---|---|---|
| Reproduction | partial | `parked_recheck()` flagged 83 of 115 as likely stale; the flag cannot rank a backlog this size, so each entry was read against the skill text by a subagent. Scripts were not run by the subagents |
| Upstream | not applicable | own skills |
| CRAN | not applicable | |
| Skill text read | done | per-entry evidence (file and line) in the reports |

Result: 27 fixed or stale entries closed (26 `already-present`, 1 stale `reject`), plus two cheap fixes: the kpms merged-syllable renumbering wording (`fix`; the renumbering was tested only with an empty merge list, so the merge-group part stays marked unverified) and the gam-mgcv "SKILL.md over 12 KB" entry (`reject`, premise gone: 11,987 bytes). One partly fixed entry (orchestrator resume from an existing run, low confidence, cluster run pending) stays parked.

## 3. Round: plan for one rework of the patch-gate and rework mechanism

Entries covered (by title): patch gate, deferral history and the per-run rework limit can leave no allowed edit; pattern gate leaves no allowed edit for triage-process entries; rework gate fired for every target of a small subset; patch gate flagged a one-sentence note in a 14 KB reference; rework.md inventory needs a second approval; table approval versus confirm-first inventory; no helper to remove a mistaken deferral row (minor).
Tier: B (churned target, 6 reports, rung 2 to 3).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Run today: `patch_gate()` on `triage-method.md` gives `rework-or-defer` (3 substantive edits since its logged rework), on `rework.md` and `read_lessons.R` gives `patch`. The earlier "every file flagged" behaviour is gone since the gate counts only 4+ line commits and ignores deferrals older than a logged rework (commit c1c6c12) and the batch trigger now needs one substantive edit |
| Upstream | not applicable | own scripts |
| CRAN | not applicable | |
| Skill text read | done | See inventory. The deadlock described by the entries (deferral, so rework first, but the per-run rework limit is reached) is still unaddressed in text: the limit sits in `rework.md` "Limits" and `triage-method.md` "Target scan", the deferral rule in `triage-method.md` "Patch gate", the user-choice rule in SKILL.md step 4 |

### What is already fixed (do not redo)

Per-commit churn counting and stale deferrals (c1c6c12); batch trigger (this session); one-line notes no longer count as churn. Entries about those are superseded; what remains is below.

### Underlying design problem

The gate states a verdict (`rework-or-defer`) but not the allowed actions, and the rules that decide the action are spread over four places (the patch-gate paragraph, target-scan paragraph, `rework.md` Limits, SKILL.md step 4). No place says what to do when a rework is required but the per-run limit is used up, nor whether a compact inventory in the table counts as "shown" for a small rework.

### Rule inventory: `triage-method.md` (10.7 KB)

| Section | Rules | Decision |
|---|---|---|
| Evidence thresholds | outcome table, one-user note | keep |
| Target scan | recurrence, same failure class, rework trigger incl. "at most one or two reworks per run" | keep; move the limit sentence to the new gate table |
| Large inbox | ranking, subset flow | keep |
| Patch gate | trigger definition, rework-or-defer choice, deferral logging, repeat-deferral rule, patch rows, several add-notes = one topic | move to `references/patch-gate.md` as one decision table |
| Where a change goes | replace/merge, provenance, size, ledger timing, malformed entries, EOL, boilerplate, first-hand, memory | keep |
| Fix ladder | cause table, ladder | keep |

### Rule inventory: `rework.md` (4.0 KB)

| Rule | Decision |
|---|---|
| What a rework is, own commit, entries recorded as fix | keep |
| Why a gate | keep |
| Steps 1 to 7 | keep; step 5 gets one explicit rule (below) |
| Scripts, Verify | keep |
| Limits (one or two per run) | move into the gate table, leave a pointer |

### Proposed new shape

1. New `references/patch-gate.md` (about 2.5 KB) with one decision table, rows by state: single substantive fix in a healthy file (patch); trivial note, no contradiction (patch, no deferral row even if churn is flagged, reader judges; replaces the "prompt to look" prose); first deferral (allowed with a reason); repeat deferral (rework first; deferring again is the user's explicit choice); rework required but run limit reached (place the fix in a file that is not flagged, else park with the finding recorded, else the user lifts the limit; schedule the rework as the first item of the next run, recorded as an open item); mistaken deferral row (call `rework_defer()` only for files the table marked defer; no undo function).
2. `triage-method.md` loses the Patch-gate and Limits detail, keeping a two-line pointer; it ends about 8.5 KB, below the 12 KB budget and smaller than today.
3. `rework.md` step 5: a compact inventory (rule, keep/merge/move/drop) inside the final table counts as showing it when the rework touches one script or at most two references of under 5 KB each; larger reworks show it separately and wait for approval.
4. Rung 3 option, recommended: add an `action` column to `patch_gate()` output derived from the table states (patch, rework, defer-ok, defer-user-choice, rework-limit-reached), so the verdict carries the allowed action and the decision no longer depends on reading four paragraphs.

Alternative considered: delete the per-run rework limit (rung 4). Not proposed: the limit exists to keep a run's token cost bounded, and the entries show the problem is a missing exit, not the limit itself.

### Not tested / unknown

The `action` column is not written; the supersede filter for deferrals is still untested on a real stale deferral. Whether `rework-deferred.tsv` rows (3 to 4 for `triage-method.md`, `archive-checklist.md`, `read_lessons.R`) are all superseded should be checked when the rework runs.

## 4. Open research items (from the recheck)

| # | Item | Status |
|---|---|---|
| 1 | needs-info commands on a login node: say which environment and that GPU tools need a GPU node; check `hpc-cluster-docs` and `hpc-gpu-jobs` first | open |
| 2 | DeepLabCut multi-animal bottom-up (PAF) evaluation out-of-memory: two reports; reproduce on synthetic input, search upstream issues | open |
| 3 | gam-mgcv baseline (pre-treatment) covariates in marginal GAMs | open |
| 4 | keypoint-moseq acceptance criterion tied to one fit: seed-to-seed baseline | open |
| 5 | openalex unattended scheduled digest (state file, seed mode, bounded window, result cap, credentials) | open |
| 6 | bam threads slow on cross-socket CPU IDs (`hpc-r-code`, `hpc-resource-allocation`) | open |
| 7 | job-opportunity-watch ledgers: which ledger is authoritative, duplicate or unreadable row convention, deadline NA label, ledger lookup in s5, route for hand-checked items | open |

## 5. Log

- 2026-12-08: subagent recheck of 115 parked entries; closed 28; kpms wording fix; rework plan written, not executed.
- 2026-12-08: rework executed. New `references/patch-gate.md` (decision table: patch, rework-or-defer, rework-first, limit-reached; deferral records; limit); `triage-method.md` 10.7 to 9.5 KB (Patch gate section reduced to a pointer, limit sentence moved); `rework.md` step 5 states when a compact inventory in the table counts as shown, Limits points to patch-gate.md; `patch_gate()` gained `action`, `reworks_this_run`, `rework_limit`; SKILL.md 12,020 to 12,017 bytes. Tested: `patch_gate()` on three files gives patch / rework-or-defer / rework-first, and limit-reached with `reworks_this_run = 2`. `lint_skills()` no errors or warnings, `agentskills validate` valid. Not tested: limit-reached on a real run, the supersede filter on a stale deferral. Original copies were in `tmp-examples/orig-*`.
- Pending (user decision 2026-12-08): close the six parked triage-process entries (patch gate and deferral deadlock, pattern gate for triage-process entries, rework gate on a small subset, patch gate on a one-sentence note, rework inventory second approval, table approval vs confirm-first inventory) as `fix` once a triage run has used `patch-gate.md`. Check at that run: did `action` give a usable answer, was `limit-reached` or the compact-inventory rule needed.
