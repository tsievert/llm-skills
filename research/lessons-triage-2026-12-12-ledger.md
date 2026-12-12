# Lessons triage 2026-12-12 (groups D, C, A of a 71-entry inbox)

Generic wording only (public repo). Large-inbox run: the user picked three groups; the other groups stay untouched in the inbox.

## Section index

1. Requirements
2. Rounds (one section per issue, A to N)
3. Open research items
4. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Large inbox: rank, let the user pick groups, research only those | 2026-12-12 |
| R2 | Groups chosen: HPC script bugs (D), kpms sweep hygiene (C), kpms downstream statistics (A) | 2026-12-12 |

## 2. Rounds

Target scan (2026-12-12): keypoint-moseq 88 edits in window, busiest `keypoint-moseq-workflow.md` (18); hpc-job-scripts 58, busiest SKILL.md (27); no `possible_repeats`; no parked entries, so nothing due (gate 5). `usage_churn_table()` top five: skill-feedback-triage, hpc-resource-allocation, animal-behaviour-tracking-analysis, hpc-python-code, hpc-r-code. Patch gate: `arrays-and-scratch.md`, `hpc-and-troubleshooting.md` (earlier deferral), `tested-and-not-tested.md` (earlier deferral), `downstream-analysis.md`, `keypoint-moseq-workflow.md`, `species-and-frame-rate.md`, `kpms_headless_fit.py` flagged `rework-or-defer` mostly because the run edits 4 or more files of the keypoint-moseq skill.

## Round 2026-12-12 A: array range and submit line

Entries covered: array range did not match the task grid; resubmitted an array-only script without --array; array concurrency cap above the free GPU count. Outcome proposed: fix (text in reference + lint).
Tier: B (two reports of the same failure class, churned target).

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Read `check_sbatch.sh`: it has no check linking `SLURM_ARRAY_TASK_ID` use to an `--array` directive; asserted by grep, lint extension to be tested on a temp script |
| Upstream (NEWS, docs, issues) | not applicable | Slurm behaviour known from the entries; no package claim |
| CRAN or Bioconductor | not applicable | shell/Slurm |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text read | done | `hpc-job-scripts/SKILL.md`, `arrays-and-scratch.md` and `assets/python-array.sh` read whole; the array template documents `--array` only as a directive, nothing about deriving N from the grid or checking the header after submit |

Cause: the skill gives the throttle syntax but not the rule that array size is derived from the task grid, and a rewritten submit command can drop the directive. Fix ladder: rung 3 for the missing directive (lint: script reads `SLURM_ARRAY_TASK_ID` but has no `#SBATCH --array`), rung 1 for range derivation and waves (reference text). Broader option: a submit helper script that prints `--array=0-(N-1)`; not chosen (needs a script per project, the lint plus a text rule covers the evidence).

## Round 2026-12-12 B: smoke test and GPU memory sizing

Entries covered: submit a one-task smoke test before an array whose model path has never run on the GPU; memory sizing for a variant model fits at a data size, then a smaller size worked; allocation size reported in an OOM message is not the data-scaling quantity. Outcome proposed: fix (smoke test), add-note (memory probe), already-present (allocation size).
Tier: B (several reports in one session, churned target).

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs a GPU and the user's data |
| Upstream (NEWS, docs, issues) | not applicable | first-hand cluster observation only: "unverified, source: reporting session" |
| CRAN or Bioconductor | not applicable | |
| OpenAlex (method claims) | not applicable | |
| Skill text read | done | `hpc-job-scripts/SKILL.md` step 5 says short time limit and small input but nothing about a one-task smoke before an array; `capacity-benchmark.md` already says an allocation error reports one failed allocation, not the total need (covers the allocation-size entry), and says to use the memory-driving quantity, not file count; it does not say that a probe must pass every phase at the target size |

Cause: the workflow step covers first runs of a single job, not a new code path inside an array. Rung 1 (merge into step 5). The memory-probe sentence is a cheap note in `capacity-benchmark.md` (first-hand, so a reference, not SKILL.md).

## Round 2026-12-12 C: sizing a looping job

Entries covered: time limit sized from a small job was far too short for a larger all-pairs job. Outcome proposed: add-note.
Tier: A (one report, cheap note).

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | `hpc-resource-allocation/SKILL.md` step 4 says extrapolate from two sizes; per-item timing and a separate collector step are not mentioned; `quota-and-disk.md` covers per-task timing across array waves |

Cause: skill silent on looping jobs whose per-item cost changes with the items. Rung 1, in `quota-and-disk.md` next to the wave timing text.

## Round 2026-12-12 D: zero-GPU job on a GPU partition

Entries covered: zero-GPU job on a GPU partition pends with QOSMinGRES. Outcome proposed: fix (merge into the existing QOS sentence).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | `hpc-job-scripts/SKILL.md` already says to check QOS minimums before reusing directives and names `QOSMinMemory`; the GRES case is the same rule |

## Round 2026-12-12 E: progress bars and success evidence in logs

Entries covered: tqdm progress bars make Slurm log tails unreadable. Outcome proposed: fix (rung 3 in the kpms script, one reference sentence).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | `hpc-python-code` says disable tqdm or use a large mininterval; `kpms_headless_fit.py` sets no tqdm variable and writes `run_summary.json` only at the end |

Cause: the general rule exists but the shipped script does not apply it. Rung 3: `os.environ.setdefault("TQDM_MININTERVAL", "60")` in the script. Reference text: status file plus `sacct` are the success evidence, `tail` of a progress-bar log misleads.

## Round 2026-12-12 F: edit tool CRLF on pipeline files

Entries covered: edit tool converted LF scripts to CRLF. Outcome proposed: already-present.
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | `hpc-python-code/SKILL.md` ("run `file script` after every edit-tool use") and `windows-line-endings.md` line 23 state this; no earlier disposition for this topic (no recurrence of a closed entry) |

## Round 2026-12-12 G: pasted command block glued lines

Entries covered: pasting a command block twice onto one prompt glued the next line onto the sbatch line. Outcome proposed: reject.
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | user memory already requires every cluster command in its own complete code block; the failure was harmless (sbatch could not open a file, nothing submitted) |

## Round 2026-12-12 H: kpms versions and leftover folders

Entries covered: dependency updated by the user mid-sweep; three library versions across fits of one project; runs in one sweep can mix kpms and jax-moseq versions; leftover folder from a failed run blocks a rerun after a version update. Outcome proposed: fix (rung 3 script + reference).
Tier: B (three reports, a rework-first target).

| Check | Status | Finding |
|---|---|---|
| Reproduction | partial | script reads show only the kpms version is logged; the headless script has no "refusing to resume" text, so the leftover-folder message comes from the reporting project's own runner; not reproduced here |
| Upstream (NEWS, docs, issues) | not applicable | no upstream claim beyond what the entry states (first-hand, unverified: source reporting session); jax-moseq release notes not needed for this change (no version-specific behaviour is added) |
| CRAN or Bioconductor | not applicable | |
| OpenAlex (method claims) | not applicable | |
| Skill text read | done | `SKILL.md` step 8 and `downstream-analysis.md` already say to record the three versions; the shipped script logs kpms only, so the rule depends on the assistant remembering. `hpc-and-troubleshooting.md` read: 15 KB, six entries pointing at it |

Cause: the provenance rule is text only. Rung 3: the script logs and stores kpms, jax and jax-moseq versions in the header and `run_summary.json`. The reference gets one sentence each on queued array tasks picking up environment changes and on moving leftover folders aside after a version update (generic wording, as a restructure inside the proposed rework).

## Round 2026-12-12 I: counting frames per stage

Entries covered: no guidance on counting frames used in a fit; kappa scan and seed fits can use different video subsets. Outcome proposed: add-note + script logs file and frame counts.
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | the script logs `n_frames` in the summary (`mask.sum()`), not the number of files; nothing in the references on per-stage file lists |

## Round 2026-12-12 J: latent_dim in the config

Entries covered: latent_dim lives under ar_hypparams in the config. Outcome proposed: add-note (one line).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Upstream (NEWS, docs, issues) | done | source of `keypoint_moseq/io.py` (raw GitHub, main) read 2026-12-12: `update_config` merges kwargs into `generate_config`, where `latent_dim` is a key of the `ar_hypparams` group, and `load_config` returns the nested dict, so the value is `config["ar_hypparams"]["latent_dim"]` |
| Skill text read | done | `keypoint-moseq-workflow.md` shows `update_config(..., latent_dim=4)` but not how to read it back; the shipped script keeps the value in a local variable |

## Round 2026-12-12 K: model averaging and soft labels

Entries covered: docs "Model averaging" averages over posterior samples of one model; "model averaging" means per-frame marginal probabilities; guidance for soft labels in downstream statistics. Outcome proposed: fix (short subsection).
Tier: B (three entries, two sessions, one project).

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs a fitted model; claim is from docs |
| Upstream (NEWS, docs, issues) | done | https://keypoint-moseq.readthedocs.io/en/latest/advanced.html read 2026-12-12: "Model averaging" is `estimate_syllable_marginals` on one loaded checkpoint (burn-in, number of samples, steps per sample); alternative to the default of sampling one label sequence; no cross-seed combination in that section; no statement about transitions or durations |
| CRAN or Bioconductor | not applicable | |
| OpenAlex (method claims) | not applicable | no scientific method claim is added; usage-from-soft-labels arithmetic stays out as unsourced |
| Skill text read | done | grep and reading `fit-selection.md`, `downstream-analysis.md`: no text on marginals or the term "model averaging" |

Supported by the docs: what the function computes, that it is one model, that the pipeline default is one sampled sequence. Not sourced (kept out): that transitions cannot be built from marginals, and expected-usage analyses from soft labels (the entry's own reasoning, flagged unverified by the reporter).

## Round 2026-12-12 L: downsampling note

Entries covered: temporal downsampling and frame-index alignment with other tracking metrics. Outcome proposed: add-note (merge into item 4).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Upstream (NEWS, docs, issues) | done | same docs page: `downsample_timepoints(coordinates, rate)` returns `video_frame_indexes`, which the video-reading steps (`check_videos`, `noise_calibration`, `generate_grid_movies`, `overlay_keypoints_on_video`) take; the page never mentions fps, so "set fps to the effective rate" is the entry's inference, not sourced |
| Skill text read | done | `species-and-frame-rate.md` item 4 mentions downsampling and the unresolved thread, not `video_frame_indexes` |

## Round 2026-12-12 M: small kpms notes

Entries covered: kpms_bouts() requires fps, usage comment omits it; syllable counts not comparable across runs of different length; compute_stats_df frequency dtype differs. Outcome proposed: already-present (fps), add-note (counts, merged into the smoke-test line), reject (dtype).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | `kpms_results.R` line 5 and `downstream-analysis.md` line 22 already show `kpms_bouts(frames, fps = 30)` (since 2026-10-29); no float32 statement about stats columns exists in the skill, so there is nothing to correct |

## Round 2026-12-12 N: kappa x seed sweep recipe and stimulus/spatial designs

Entries covered: no skill-provided kappa x seed sweep on small example data; no guidance on odour/stimulus-context designs or spatial confounding. Outcome proposed: park.
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | `fit-selection.md` and `hpc-and-troubleshooting.md` describe kappa and seed arrays but ship no sweep script (new bulk); `syllable-statistics.md` has a peri-stimulus section; the spatial-confounding claim rests on a literature remark in the entry, not read, and needs an OpenAlex check before it can be written |

## 3. Open research items

| # | Item | Status |
|---|---|---|
| 1 | OpenAlex check of the spatial confounding claim (round N) | done 2026-12-12, round O |
| 2 | jax-moseq release notes: not read this run (no version-specific change proposed); standing rule applies at the next kpms update lookup | noted |

## 4. Log

- 2026-12-12: inbox of 71 actionable entries ranked; groups D, C, A researched; table to be shown before any edit.
- 2026-12-12: table approved (all outcomes, rework of hpc-and-troubleshooting.md incl.); edits applied and linted; 27 dispositions recorded; 5 deferrals recorded; the other 44 entries untouched.

## Round 2026-12-12 O: spatial confounding of syllable usage in stimulus designs (follow-up to round N, OpenAlex)

Entries covered: no guidance on odour/stimulus-context designs or spatial confounding of syllable usage. Outcome: add-note (unparked).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| OpenAlex (method claims) | done | works citing the kpms paper (W4400580347), filter on stimulus/odour terms plus spatial terms: 5 hits, one relevant; filter on syllable/motif plus proximity/spatial/location terms: 2 hits, one relevant. Abstracts read (full texts not read) |
| Skill text read | done | `syllable-statistics.md` has the peri-stimulus design bullet but no mention of location as a covariate |

Sources: W4415982955 (Front. Behav. Neurosci. 2025, social context restructures behavioural syntax; MoSeq; syllable changes associated with spatial proximity to another mouse rather than active contact): read, abstract only. W7225076357 (2026 preprint, predator chemosignals, 3D tracking): states that expression rate, spatial position and temporal sequencing of behavioural states distinguish odour conditions; does not test confounding; read, abstract only. W4399984489, W7161833961, W4388856836, W7213466839: not relevant to the claim (skipped).

Supported: one social-context study links syllable changes to proximity rather than contact. Not supported: that the same holds for odour cues, or that conditioning on location is the right model (no source tests it). Proposal: a cautious "reason to check" paragraph in `syllable-statistics.md`, labelled as one abstract-level source; the entry's other asks (usage versus speed decomposition, omnibus within a bootstrap) stay out (no source, single report).
