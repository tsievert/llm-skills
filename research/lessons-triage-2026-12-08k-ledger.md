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

## 7. Parked-recheck dispositions and next rework cluster (2026-12-08)

Recorded `park` for the 74 still-parked entries (33 partly fixed, remaining open; the 14 closed or fixed earlier today excluded) and copied the ledger back. `park` was already their status, so this updates rows only; the per-entry verdicts (fixed / partly / open) live in section 2 and in the subagent reports, which are not committed. Verdicts came from text-only reads.

### Proposal: rework of the cluster-run practices for orchestrated sweeps (deeplabcut-hpc, keypoint-moseq, hpc-job-scripts)

Tier B (churned targets, about 20 entries, mostly single reports but one theme). Entries by title:
- orchestrator: resume mode for an existing run; rerun a seed subset and move stale per-seed logs aside; several orchestrator generations coexist (which is live); config and limits file disagree (later-sourced wins); env vars read by a reused entry point override arguments; model-selection script overwrites production outputs on a subset (output-name collisions); truncated checkpoint after failed write resumes silently.
- migration and maintenance: scripted move with checksum manifest and revert (worked-well); cluster-only backup files cannot be confirmed locally; scripted merge of two script versions; shell-edit pitfalls when patching with sed; label remapping needs a bounds guard; hand-off practice for a multi-conversation port.
- DLC-only: out-of-memory at evaluation in bottom-up nets (3 entries), `auto_track` outputs, single versus multi-animal merge, detector identity, minimal `PoseConfig.build` dict, ffmpeg label steps, benchmark export choice.

Finding: the generic half of this cluster is not DLC- or kpms-specific. `hpc-job-scripts/references/chaining-and-orchestrators.md` already owns orchestrator design (11.9 KB, at the limit) and about 8 parked hpc-job-scripts and hpc-resource-allocation entries describe the same gaps (reversible scripted moves, which config file wins, env var overrides, seed-base offsets, per-array concurrency cap). Adding the generic rules to two domain skills would duplicate them (clash rule in `AGENTS.md`).

Underlying design problem: orchestrator practices are split by domain skill and appended as bullets (kpms "Migrating an existing script set" 9 steps in a 31 KB reference; DLC "Orchestrator checks" 11 bullets), while the general file is full.

Fix ladder: rung 2 (structure). Alternative considered: patch each domain file (rejected: `patch_gate()` says `rework-first` for `pitfall-details.md`, `hpc-and-troubleshooting.md`, `common-problems.md` and DLC `SKILL.md`, and the generic rules would be duplicated).

| Step | Decision |
|---|---|
| 1. Split `chaining-and-orchestrators.md` into the pattern file and a new `orchestrator-operations.md` (resume, seed subsets and stale logs, effective-config check, env var overrides, reversible scripted moves with manifest, patching scripts safely, checkpoint validity pointer to `checkpoint-requeue.md`) | rework, generic rules from about 10 entries land once |
| 2. kpms: keep domain items (EML criterion wording, merge checks, output-name collisions for model selection, label-map guard); move the orchestrator-flavoured "Migrating an existing script set" steps that are generic to step 1 and point to it | rework; frees space in the 31 KB workflow file |
| 3. DLC: keep evaluation OOM for PAF nets, `auto_track` table, minimal config; replace "Orchestrator checks" generic bullets by a pointer | rework |
| 4. Defer | `benchmark-interpretation.md` (not part of this cluster); `pytorch-config-tuning.md` |

Gate state (`patch_gate`): `rework-first` for `pitfall-details.md`, `hpc-and-troubleshooting.md`, `common-problems.md`, DLC `SKILL.md`; `rework-or-defer` for `benchmark-interpretation.md` and kpms `SKILL.md` (12.2 KB, over 12 KB); `patch` for `training-sweeps.md` and the kpms workflow file. This is the second rework of the run (job-opportunity-watch was the first), at the limit in `patch-gate.md`. Not verified: only text and gate output read; nothing run, no cluster check possible, and the claims of the entries stay single-report.

## 8. Rework inventory: chaining-and-orchestrators.md (2026-12-08, awaiting confirmation)

Target: `hpc-job-scripts/references/chaining-and-orchestrators.md`, 11.7 KB, 132 lines, no rework logged. Pointers to it: `hpc-job-scripts/SKILL.md` lines 62-64 and 123, `deeplabcut-hpc/SKILL.md` line 11 (via the skill), none from `keypoint-moseq`. Original copy for comparison: git history (`f032e09` parent chain; file unchanged today).

Underlying design problem: one file mixes the chaining pattern (what to submit and how to gate it) with a growing list of operating practices (config, testing, shell, logs), and the domain skills grew their own copies of the operating practices.

New shape: keep `chaining-and-orchestrators.md` as the pattern (about 7 KB); new `orchestrator-operations.md` (about 7-8 KB) for operating and maintaining an orchestrated run, with a contents list and one heading per theme: effective configuration, resuming and rerunning, testing, shell and quoting, files and logs, moving and patching scripts.

### Inventory (rule, origin, decision)

| # | Rule (lines) | Origin | Decision |
|---|---|---|---|
| 1 | Pattern: one `sbatch` per stage, `afterok` chain, exits at once (12-26) | design | keep |
| 2 | Exit 0 despite failure; `sbatch` itself fails to submit (28-47, `--kill-on-invalid-dep` scope) | Slurm tracker issues | keep |
| 3 | Related weaknesses list: substring log classification, CRLF rewrite default, one-pattern regex, marker-file check (49-53) | review of a real orchestrator | keep, trim to one line each |
| 4 | Gate job; exit codes and `tee`; empty `squeue`; `--dry-run` skips side effects (57-60) | use | keep |
| 5 | Two-stage test: fake sbatch, `--test-only`, one real step (62) | use | keep |
| 6 | Submission-loop template and `submit()` (77-105) | tested stub | keep |
| 7 | `afterok` on whole array; `afterany` plus skip; resubmit failed indices; resume from a step with start index (107-121) | design | keep |
| 8 | Back up in the same block as the edit (61) | use | move: files and moving |
| 9 | Step markers hash only the variables the step reads (63) | use | move: resuming |
| 10 | `EXTRA_SBATCH_ARGS` passthrough (64) | use | keep (pattern) |
| 11 | Tests pin their inputs (65); shell pitfalls of the fake-sbatch test (66); `eval` hides failure (67); quote paths in `eval` expectations (69) | use | move and merge into one "shell and testing" list |
| 12 | Values read by the orchestrator must reach the jobs (68) | use | move: merge into "effective configuration" with entries on which file wins, env var overrides, and a wrapper that reads a setting only from config |
| 13 | Multi-line text through `sed` from Windows (70) | use | move; point to `windows-line-endings.md`, add sed-patch rule (re-read and dry-run after a scripted patch) |
| 14 | Read a step before globbing its outputs (71); one leading token per file type (72) | use | move: files and logs |
| 15 | Interactive blocks are self-contained (73); copy first and compare sizes (75) | use | move: shell and testing |
| 16 | Unique batch ids (74) | use | move: resuming |
| 17 | Keep the script to the next run; used-ID list (125) | use | move: moving and patching scripts |
| 18 | Values with commas in `--export` (126) | use | move: shell and testing |
| 19 | Judging whether a script is still used (127) | use | move: moving and patching scripts; add "identify the live orchestrator by the settings echoed in the latest job logs, state the assumption" |
| 20 | Testing note (129-131) | tested | keep, one line |

### New rules from the parked entries (generic, one report each unless noted)

| # | New rule | Entries by title |
|---|---|---|
| N1 | Effective configuration: when two files define a key, read the sourcing order or print effective values in the dry run before editing; list environment variables the entry point reads that can override arguments; grep a wrapper for how a setting is passed before advising an option | config and limits disagree; overlapping keys; env var overrides command-line; assumed CLI option |
| N2 | Rerun or extend a seeded array: change seed base and count, echo the seed range at submit (dry run), delete partial model folders (a cut-off checkpoint could resume), move old per-seed status and logs aside, check how the selection step counts models | rerun a seed subset; extend a seed ensemble; array start seed mismatch; resume mode for an existing run |
| N3 | Reusing a step on a second set: list its fixed output names and check for collisions with the production run first, use a suffix or separate folder | selection script overwrites outputs |
| N4 | Reversible scripted moves for untracked script folders: zip backup, manifest (old path, new path, sha256), revert script | two worked-well entries |
| N5 | A smoke chain uses one throwaway root for all steps | smoke test needs nested project dirs |
| N6 | Backup checks before an overwriting step are cluster-side and go first in the command blocks | local search cannot confirm cluster-only backups |
| N7 | Log hygiene: `ls` the log folder or grep recursively; prefer machine-written status JSON over log scraping | grep in the wrong directory |
| N8 | Reading an installed package's source: give the config-derived conda prefix route first | find from system root failed |

### Stays in the domain skills

- keypoint-moseq: label-lookup bounds guard, EML acceptance criterion, merge checks, checkpoint validity in `kpms_headless_fit.py` (point to `checkpoint-requeue.md`), "Migrating an existing script set" steps 1, 8 and 9 become pointers to N4 and rule 19, steps 2 to 7 stay (version-specific).
- deeplabcut-hpc: evaluation OOM for PAF nets, `auto_track`, minimal config, detector identity; "Orchestrator checks" bullets that are generic (own output path, shell defaults, resubmit after failure) get a pointer.
- Not in this rework: the manifest-driven sampler pattern for arrays (`hpc-python-code`, one report), the multi-conversation hand-off note (already in user memory and `staged-assistant-workflow`).

### Size plan and checks

`chaining-and-orchestrators.md` 11.7 KB to about 7 KB; new file about 8 KB; `hpc-job-scripts/SKILL.md` stays at 10.9 KB plus one pointer line (about 11.1 KB, under 12 KB); kpms `SKILL.md` and the workflow reference are not enlarged. After the change: `lint_skills()`, `agentskills validate`, `check_skill_links()`, `check_skill_clashes()` (new reference, no new skill), every keep/merge/move row findable by grep, rework-log row in a follow-up commit. Not tested: nothing here is run on a cluster; the new rules are single reports and are written as practices, not verified facts.

## 9. Rework built: orchestrator operations (2026-12-08)

Inventory in section 8 confirmed by the user. Research: Slurm `sbatch` page (https://slurm.schedmd.com/sbatch.html, first 90,000 of 145,710 characters read): `--export` says only that variable names are comma-separated and points to `--export-file` for special characters (the old claim "splits on commas for values" is plausible but not stated there; wording softened to "can be truncated", `--export-file` added with a check-on-cluster caveat); `--kill-on-invalid-dep` and `--array` `%` and `:` syntax match the existing text; `--test-only` was not on the part read, so that claim keeps its earlier source. No other web research: the new rules are operating practices from single reports.

Result: new `hpc-job-scripts/references/orchestrator-operations.md` (9.5 KB; effective configuration, resuming and rerunning, testing and shell, files and logs, moving and patching scripts); `chaining-and-orchestrators.md` 11.7 to 8.1 KB (pattern only, pointer section); `hpc-job-scripts/SKILL.md` 10.9 to 11.1 KB (one pointer); `keypoint-moseq-workflow.md` (migrating steps 1 and 9) and `deeplabcut-hpc/references/training-sweeps.md` point to the new file. All 22 rule rows of the inventory were checked findable by grep in one of the two files. Inventory row 13's sed rule lives in the new file and points to `windows-line-endings.md` (no edit there). Entries recorded `fix`: 37, 38, 48, 74, 99, 108, 115, 116, 119, 125, 132, 148, 159, 165, 166, 214, 257, 315, 319. Stay parked (domain or other target): 172, 224, 66, and the DLC-only and kpms-only entries. kpms workflow reference grew 31.4 to 32.3 KB (over any size budget; not touched further, a separate rework candidate with the 12.5 KB kpms `SKILL.md`).

Checks: `lint_skills()` three skills (info rows only, all pre-existing), `agentskills validate hpc-job-scripts` valid, `check_skill_links()` clean. Not checked: `check_skill_clashes()` (no skill description changed), anything on a real cluster, `--test-only` docs.

## 10. Proposal: rework of keypoint-moseq SKILL.md and workflow reference (2026-12-08, not built)

Tier B (31.5 KB reference with 16 commits, SKILL.md 12.2 KB over the 12 KB budget, 7 parked entries). Reproduction: read only. `patch_gate()` says `patch` for both files (one edit each since the last 4+ line commits, no rework logged), so the gate does not force a rework; the case rests on size (a reference six times its sibling files) and on the parked entries having no good home. Limit: this would be the third rework of this run (job-opportunity-watch ledger, orchestrator operations), over the "at most one or two" limit in `patch-gate.md`; building it needs the user to lift the limit or to run it next session.

Research: kpms stable docs "Advanced topics" page re-read today (https://keypoint-moseq.readthedocs.io/en/stable/advanced.html): `generate_syllable_mapping(results, [[1,3],[4,5]])` and `apply_syllable_mapping` exist, merged results saved to a new `results_merged.h5`; numbering of merged IDs is not stated; the page does not distinguish real-video from keypoints-only grid movies. This contradicts entry 144's "no merge function" (the entry's premise is stale: it says "a lookup table applied downstream", which fits if the user's pipeline is the one at issue); the skill text already says there is a merge function.

### Section sizes of `keypoint-moseq-workflow.md` (bytes)

Version changes 8,548; Pipeline 4,962 (includes about 2,600 of per-version test findings); Kappa 3,388; Splitting by velocity 3,592; Migrating 2,263; Advanced options 2,140; Checking the fit 1,714; Preparing data 1,125; Data requirements 924; Config keys 902; Applying 642; Output structure 556; contents 1,510.

### Underlying design problem

One reference carries four jobs (version history, how to run the pipeline, how to judge and select fits, how to post-process syllables), so each new finding (merge checks, lookup guard, acceptance criterion) is appended where the sections happen to be, and SKILL.md carries rules that duplicate the reference. Fix ladder: rung 2 (structure).

### Proposed shape

| New file | Content (from) | Size |
|---|---|---|
| `kpms-version-changes.md` | Version table and its update-grep note (Version changes) | 8.6 KB |
| `keypoint-moseq-workflow.md` (core) | Pipeline, output structure, config keys, preparing data, applying a model, data requirements, Migrating (kept short, generic steps already point to `orchestrator-operations.md`) | about 10 KB |
| `fit-selection.md` | Kappa section, Checking the fit, multi-seed EML selection and tie-break; new: acceptance criterion stated against the pool spread and an all-pairs agreement baseline (#173) | about 6.5 KB |
| `syllable-postprocessing.md` | Advanced options merge bullet, Splitting by velocity; new: merge sanity check (compare member usage across conditions, review real-video grid movies, keep unsure syllables unmerged) (#152), bounds guard when remapping labels through a lookup table (#172), with-video grid movie recipe pointing to the docs (#144, recipe details unverified) | about 8 KB |

New text per entry:
- #39: one decision note in `downstream-analysis.md` ("which export for R": the summarise CSVs or `kpms_results.R` for bout/usage tables, `save_results_as_csv` per recording, join metadata on the recording name).
- #143: one sentence in `fit-selection.md` or `hpc-and-troubleshooting.md`: ask first for the combine and enrich status JSONs, which already record recording count, syllable count and metadata matches, before asking for more checks.
- #144: premise partly stale (merge function exists); the with-video recipe is added only as a pointer to the docs call pattern, flagged untested.
- #66 stays parked (hand-off practice, not kpms).

SKILL.md (12.2 KB to about 11 KB): workflow step 4 and 6 shortened to pointers to the two new files; Files list updated; "What runs where" table and the long "Not verified" paragraph trimmed (details already in `tested-and-not-tested.md`). Rules 1 to 12 stay. Other files touched: link updates in `SKILL.md` line 26 ("Advanced options" section name), `hpc-and-troubleshooting.md` line 97 (workflow reference), `downstream-analysis.md` (decision note). `hpc-and-troubleshooting.md` (15 KB, earlier deferrals) is NOT in scope; it could be split in a later rework.

Checks planned: rule inventory table per section before editing, every rule findable by grep afterwards, `lint_skills`, `agentskills validate`, `check_skill_links`, the AST-free grep for old section names across the repo, rework-log row. Not verified so far: nothing run; merged-ID numbering and with-video recipe remain source-read claims.

## 11. kpms rework: limit lifted, research and inventory (2026-12-08, awaiting confirmation)

User decision 2026-12-08: the per-run rework limit is lifted for this rework (third of the run); build it, inventory first.

### Research

| Source | Status | Finding |
|---|---|---|
| kpms source `keypoint_moseq/util.py` on `main` (https://raw.githubusercontent.com/dattalab/keypoint-moseq/main/keypoint_moseq/util.py) | read via fetch summary, not the installed 0.8.8 | `generate_syllable_mapping(results, syllable_grouping, runlength=True)` and `apply_syllable_mapping(results, mapping)`. Merged groups are treated as one unit with summed frequency; ALL ids (grouped and ungrouped) are renumbered by frequency rank, not relabelled to the first member. `apply_syllable_mapping` remaps only `syllable`, copies every other field unchanged and raises `KeyError` for a syllable missing from the mapping. Settles the skill's "numbering with real merge groups unverified" claim as source-read on `main` (still not run with real groups on 0.8.8) |
| kpms docs "Modeling" page (first 90,000 of 116,845 characters) | read | Only call shown: `generate_grid_movies(results, project_dir, model_name, coordinates=coordinates, **config())`; frames come from `video_dir`; parameters are not listed; 2D only; "Merging similar syllables" is listed under Advanced topics and `plot_similarity_dendrogram` shows distances between syllable median trajectories (the page does not say it guides merges). With-video recipe (entry 144): the docs do not document a keypoints-only switch on this page; recipe stays a pointer to the docs and `help(kpms.generate_grid_movies)` on the installed version |
| kpms docs "Advanced topics" page | read earlier today | merge functions exist; numbering not stated (now answered by source above) |
| Entry 172 | reasoned | kpms' own mapping raises `KeyError` for an unknown label, so the clipping hazard is specific to a user-built array lookup (`np.take` with clipping); the guard advice applies to user lookups only |

### Inventory: `keypoint-moseq-workflow.md` (31.5 KB) and `SKILL.md` (12.2 KB)

New files: `kpms-version-changes.md`, `fit-selection.md`, `syllable-postprocessing.md`; the core keeps `keypoint-moseq-workflow.md`; test records go to the existing `tested-and-not-tested.md`.

| # | Section: rule | Decision |
|---|---|---|
| 1 | Version changes: 26-row table, tested-on notes (0.8.4, 0.8.6), "grep for the old version string" maintenance note | move whole to `kpms-version-changes.md` |
| 2 | Pipeline: code block 1-6 | keep (core) |
| 3 | Pipeline findings: name as resume key; `extract_results` overwrite behaviour; placeholder skeleton; resume from `checkpoint.h5` and persisted kappa | keep (core) |
| 4 | Pipeline findings: 0.8.3 re-run notes (`int()` fix, Styler repr), loader test, "not run on 0.8.3" list | move to `tested-and-not-tested.md` (test record, no rule) |
| 5 | Pipeline findings: bodypart order gotcha and the script's header check | keep one line plus pointer to `common-problems.md` (duplicates SKILL.md rule 7 and that file) |
| 6 | Output structure | keep (core) |
| 7 | Config keys table and the kappa-not-a-config-key note | keep (core) |
| 8 | Kappa: target about 400 ms, AR versus full kappa, target in frames, fit until stable, automatic scan (rows 1-5) | move to `fit-selection.md` |
| 9 | Kappa: scan design, reading the results (seed spread, plateau, equal median is not equal structure), checkpoint snapshots and storage | move to `fit-selection.md` |
| 10 | Preparing data (still periods, odd duration distribution, trimming, jitter) | keep (core); fold the Advanced-options downsampling and trimming bullets in here (duplicate) |
| 11 | Checking the fit 1-3 (median duration, progress PDF, grid movies) | move to `fit-selection.md` |
| 12 | Checking the fit 4 (about 20 seeds, EML, SE gaps, tie-break rule fixed in advance, confusion matrix) | move to `fit-selection.md`; NEW: acceptance criterion against the pool spread with an all-pairs agreement baseline (entry 173) |
| 13 | Applying a fitted model | keep (core) |
| 14 | Migrating steps 2, 3, 5, 6, 7 (renamed arguments grep, memory knobs, port by intent, AST diff, `num_iters` end index) | keep (core, version-specific) |
| 15 | Migrating steps 1, 9 (live entry point, unreferenced scripts) | keep as pointers to `orchestrator-operations.md` |
| 16 | Migrating steps 4, 8 (hard-coded caps, tar of the previous run) | keep (core) |
| 17 | Advanced: merge bullet and its numbering caveat | move to `syllable-postprocessing.md`; update numbering from the source finding (all ids renumbered by frequency, groups share an id, other fields copied unchanged, `KeyError` for an unmapped label; source-read on `main`, not run on 0.8.8 with real groups) |
| 18 | Advanced: `location_aware`, memory knobs | `location_aware` line moves to `syllable-postprocessing.md` (the split refers to it); memory bullet replaced by a pointer to the "Known problems" table in `hpc-and-troubleshooting.md` (same knobs stated there) |
| 19 | Splitting one syllable by velocity (snippet and checks) | move whole to `syllable-postprocessing.md` |
| 20 | Data requirements (FAQ) | keep (core) |
| 21 | NEW (entries 152, 172) | merge sanity check (member usage across conditions, real-video grid movies before merging, keep unsure syllables unmerged, `plot_similarity_dendrogram` as an aid, not a verdict); lookup guard: kpms' mapping raises `KeyError`, a user array lookup must check for labels above its largest key; grid movies from real video: pointer to the docs call and `help()` (entry 144, untested) |
| 22 | NEW (entries 39, 143) | "which export for R" note in `downstream-analysis.md`; ask first for the combine and enrich status JSONs in `fit-selection.md` |
| S1 | SKILL.md workflow steps 4 and 6 | shorten to pointers to `fit-selection.md` and `syllable-postprocessing.md` |
| S2 | SKILL.md "What runs where" table | keep rows, shorten (target 0.4 KB saved) or move to `hpc-and-troubleshooting.md` |
| S3 | SKILL.md "Not verified" paragraph | trim to two sentences (detail already in `tested-and-not-tested.md`) |
| S4 | SKILL.md rules 1-12, species checks, bug-candidates paragraph, related skills, standing sections | keep |
| S5 | SKILL.md Files list | update for four references |

Link updates: `SKILL.md` line 26 ("Advanced options" section), line 63, `hpc-and-troubleshooting.md` line 97, `SKILL.md` line 13 ("Version changes" table) and any other mention found by grep for the old section names.

Size plan: core about 10-11 KB, `kpms-version-changes.md` about 9 KB, `fit-selection.md` about 6.5 KB, `syllable-postprocessing.md` about 8 KB; `SKILL.md` to about 11 KB. Not verified: nothing run; merge numbering from source on `main`, not the installed version; the with-video recipe is a pointer only.

## 12. Rework built: keypoint-moseq reference split (2026-12-08)

Inventory (section 11) confirmed by the user. New files: `kpms-version-changes.md` (8.5 KB), `fit-selection.md` (6.4 KB), `syllable-postprocessing.md` (6.4 KB). The core `keypoint-moseq-workflow.md` went from 31.5 to 13.7 KB (above the planned 10-11 KB because the memory bullet stayed: its `set_mixed_map_gpus` notes exist nowhere else, so replacing it with a pointer to `hpc-and-troubleshooting.md` would have dropped a rule; deviation from inventory row 18). The 0.8.3 test notes (inventory row 4) were moved verbatim to `tested-and-not-tested.md`; the bodypart-order gotcha is one line plus a pointer. `SKILL.md` 12.2 to 12.0 KB (11,987 bytes): steps 4 and 6, rule 5 and the Files list point to the new files; the "What runs where" table became a paragraph; the species-check parenthetical, one provenance clause and the bug-candidates wording were shortened. New text: merge numbering from source (`main`, not run on 0.8.8), unmapped-label guard, real-video merge check and dendrogram aid, `help()` pointer for grid movies (entries 152, 172, 144); acceptance criterion against the pool spread (173); "which export for R" in `downstream-analysis.md` (39); status JSON first (143).

Checks: every non-empty line of the original workflow file was compared verbatim with the union of the reference files: 7 lines absent, all intended (contents entry, the bodypart gotcha rewritten, downsampling and trimming bullets folded, merge paragraph rewritten, location-aware line made a heading, split item 1 re-pointed). `lint_skills()`: one pre-existing info row (`downstream-analysis.md` has no `## Contents` heading); `agentskills validate` valid; `check_skill_links()` clean; link updates grepped repo-wide. Not checked: `check_skill_clashes()` (no description changed); nothing run on kpms; merge numbering and the grid-movie pointer are source or docs reads.

Dispositions: `fix` for 39, 143, 144, 152, 172, 173; 66 stays parked (hand-off practice). After this, 12 inbox files with no open entry moved to `processed/`; 49 parked entries and this session's own lesson file stay in the inbox.

## 13. Proposal: rework of kpms hpc-and-troubleshooting.md and common-problems.md (2026-12-08, not built)

Tier B (flagged files with deferrals). No parked entry lands here: the only parked kpms entry left (66, hand-off practice) is not about these files. The case rests on size, deferral history and duplication, so it is the user's call whether it is worth doing now.

Gate state (`patch_gate`, read today): `hpc-and-troubleshooting.md` 15.1 KB, 4 edits, one deferral (2026-11-25, "one small addition to a healthy file"), action `rework-first`; `common-problems.md` 12.2 KB, 2 edits, one deferral (2026-12-02, "flat table of upstream problems"), action `patch`. Neither has a logged rework. This would be the fourth rework of the run (limit already lifted by the user earlier). Both files were last touched in 13 commits since 2026-11-01 (mostly triage rows).

Reproduction: read both files in full. Findings:
1. **A rendering defect.** `common-problems.md` line 51 contains four table rows glued onto one line (`... | local test, kpms 0.8.7 || Trajectory plots ...`), so three rows (`verbose` TypeError, trajectory plots needing every recording, `density_sample`, `project_path` KeyError) do not render as rows. `lint_skills()` has a `lost-newlines` check for headings and list items glued to prose, but it does not catch table rows joined with `||`.
2. **Duplicated topics across four places.** Jitter and NaNs: `hpc-and-troubleshooting.md` Known problems row, `common-problems.md` NaN row and its "Jitter and NaNs" section, the workflow reference "Preparing the data", `SKILL.md` rule 10. GPU out of memory and multi-GPU: Known problems rows, a `common-problems.md` MemoryError row and a #236 row, the workflow "Advanced options" memory bullet. `apply_model` giving more syllables (#176): one row in each file. Noise calibration: Known problems row and a `common-problems.md` section. Trimming: `common-problems.md` row and workflow "Preparing the data". Bodypart order: `common-problems.md` section, a workflow bullet, `SKILL.md` rule 7.
3. **Mixed jobs in `hpc-and-troubleshooting.md`.** Install and version findings (about 4.5 KB, includes Windows test findings and login-node JAX messages), job layout and sizing, a symptom table, a performance-versus-memory discussion, a "help close the gap" request to the user, and the upstream search procedure.

Underlying design problem: symptom-to-fix knowledge lives in two tables in two files plus three more places, and each triage round appended a row where it happened to fit, so duplicates drift (for example the NaN advice differs in detail between the two tables) and the table lost its row structure.

Fix ladder: rung 2 (structure) plus rung 3 (a lint check so the glued-row defect cannot recur unseen). Alternative considered: patch the glued row and the duplicates in place (rejected: the duplicates span four files and the next triage round would re-create them; fix is cheap only for the glued row).

### Proposed shape

| File | Content | Size |
|---|---|---|
| `install-and-environment.md` (new) | Install, version and Windows findings, login-node JAX messages, GPU child-process note, headless-run behaviour on 0.8.7 | about 5 KB |
| `hpc-and-troubleshooting.md` | Job layout, sizing, time limit, performance versus memory, "ask the user to report back", search upstream; links to the two problem files | about 7 KB |
| `fitting-problems.md` (new) | One table for fitting failures: NaNs and jitter, out of memory, multi-GPU, JAX or CUDA install, `MemoryError` wording, compile cache warnings; each topic stated once, other places point here | about 7 KB |
| `common-problems.md` | Calibration, loading and recording names, `apply_model`, trimming and downsampling, grid and trajectory movies, statistics, the maintainers' checks; the glued rows restored | about 9 KB |

`SKILL.md`: rule 10 and step 3 pointers adjusted, Files list gains two names (target stays under 12 KB: now 11,987 bytes, so any addition needs an equal cut); `kpms-version-changes.md` and the workflow reference lose their duplicates (jitter in "Preparing the data" becomes a pointer; the memory bullet in "Advanced options" stays only if its `set_mixed_map_gpus` notes move to `fitting-problems.md`).

Lint (rung 3): extend `lost-newlines` in `github-skill-maintenance/scripts/lint_skills.R` to flag a table row containing `||` followed by text, with a unit check on the current defect before and after the fix.

Research needed at build time: re-read the upstream FAQ (jitter, out-of-memory, multi-GPU) before merging the duplicate rows, and check whether issues cited as open (#177, #153) have changed state; nothing was fetched for this proposal. Not verified: no kpms run; the proposed sizes are estimates.
