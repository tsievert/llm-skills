---
name: keypoint-moseq
description: Fits and interprets keypoint-MoSeq (kpms), unsupervised behavioural syllables from DeepLabCut, SLEAP or other 2D/3D keypoint tracking. Covers headless resumable fitting on GPU/HPC, kappa and syllable-duration tuning, species and frame-rate checks, noise calibration and other known user problems, grid movies, apply_model to new data, results.h5, and syllable usage, bout and transition analysis in R or Python. Use when the user mentions keypoint-MoSeq, kpms, MoSeq, behavioural syllables, kappa, results.h5, jax-moseq or syllable transitions. Not for depth-camera MoSeq (moseq2), B-SOiD, VAME or SimBA. For distance, speed, zone time or freezing from DLC output use animal-behaviour-tracking-analysis; for DLC tracking itself use deeplabcut-hpc.
metadata:
  prompt_signals: '\bkpms\b|keypoint[-_]moseq|\bjax[-_]moseq\b|\bkappa\b[^.?!\n]{0,60}\bsyllable'
  file_signals: 'import keypoint_moseq|from keypoint_moseq|\bjax_moseq\b|\bkpms\.[a-z_]+\('
---

# keypoint-MoSeq (kpms)

Scope: **downstream of keypoint tracking** (DLC, SLEAP, Lightning Pose). Unsupervised syllables with keypoint-MoSeq: model inputs, fitting, checking the fit, extracting `results.h5`, and analysing syllable usage, durations and transitions. Hypothesis-driven metrics (distance, speed, immobility, ROI) belong to `animal-behaviour-tracking-analysis`, which also owns the general statistics path for any metric table. Out of scope: other classification tools (SimBA, B-SOiD, VAME; comparison in [references/use-cases-and-literature.md](references/use-cases-and-literature.md)) and the **depth-camera MoSeq** predecessor (`moseq2-*`). Many papers write "MoSeq" for either, so ask which one the user means before applying anything here.

keypoint-moseq changes fast (0.6.13 to 0.8.8 within weeks), with breaking API and output changes: renamed arguments are silently ignored, `compute_stats_df` changed, and float32 is the default from 0.8.6 (use 0.8.8 / jax-moseq >= 0.3.12: earlier float32 fits could find too few syllables), so older seeds do not reproduce. **Do not rely on memory for signatures or config keys.** Check the installed version (`kpms.check_installation()`), the "Version changes that matter" table in [references/keypoint-moseq-workflow.md](references/keypoint-moseq-workflow.md), and the stable docs (https://keypoint-moseq.readthedocs.io/en/stable/) before writing code, and before saying that a function does not exist. What was read and run: [references/tested-and-not-tested.md](references/tested-and-not-tested.md).

## Where this skill runs

The assistant runs only on the user's local machine, never on the cluster (same rules as `deeplabcut-hpc`). It writes and reviews scripts, runs the lightweight downstream analysis locally, and gives the user exact commands for the cluster, asking for the output pasted back. Do not attempt `sbatch`, `nvidia-smi` or `jax.devices()` cluster-side checks. Whenever information is needed that only the cluster can give (kpms/JAX/CUDA versions, GPU memory, logs), stop and ask for the specific command output.

## Workflow (copy and track)

1. **Check upstream tracking quality** (DLC): likelihoods, NaN proportions per recording and keypoint, identity swaps for multi-animal. kpms tolerates noise but not large NaN fractions or failed recordings; drop recordings whose tracking failed.
2. **Decide the model inputs**: 5-10 informative keypoints (no tail for rodents), anterior/posterior keypoints for heading, the real fps, which recordings are pooled. Run the "Species and frame-rate checks" below. See [references/keypoint-moseq-workflow.md](references/keypoint-moseq-workflow.md).
3. **Fit on a GPU node** with `scripts/kpms_headless_fit.py` and `assets/kpms_fit.sbatch` (lint with `hpc-job-scripts/scripts/check_sbatch.sh`). Load `hpc-cluster-docs` first. Details: [references/hpc-and-troubleshooting.md](references/hpc-and-troubleshooting.md).
4. **Check the fit**: median syllable duration versus target (kappa), number of syllables, stability across about 20 seeds per the docs (EML, confusion matrix, tie-break rule fixed in advance), and **watch grid movies or trajectory plots** before interpreting, merging or naming any syllable.
5. **Extract** `results.h5` and summarise with `scripts/kpms_summarise_results.py` (Python, no JAX) or `scripts/kpms_results.R` (R, hdf5r).
6. **Merge or name syllables (optional)**: kpms has merge functions (`generate_syllable_mapping`, `apply_syllable_mapping`); recipe, renumbering caveat and ordering in the "Advanced options" section of the workflow reference. Merge from real-video grid movies, then name. To split one syllable that covers two velocity-separable behaviours, see "Splitting one syllable by velocity after fitting" (labels only, AR parameters unchanged; refit with `location_aware=True` for dynamics).
7. **Analyse**: usage, durations and transitions in [references/downstream-analysis.md](references/downstream-analysis.md); which models and tests for syllable data in [references/syllable-statistics.md](references/syllable-statistics.md). The general path from a metric table to models is in `animal-behaviour-tracking-analysis`; the GLMM workflow itself is `mixed-models-glmm`.
8. **Record provenance**: kpms/jax/jax-moseq versions, float32 or float64 (default float32 from 0.8.6), seed, kappa(s), iterations, latent_dim, model name, DLC model and shuffle, bodyparts used, fps, any merge rule. In Methods text, state separately how kappa was chosen (scan or grid, target duration, subset) and how the final seed was chosen, and check each against the run notes.

When something fails or looks odd (calibration widget, NaNs, odd durations, `apply_model`, grid movies, trimming): [references/common-problems.md](references/common-problems.md) first, then the search-upstream steps at the end of `hpc-and-troubleshooting.md`.

## Species and frame-rate checks

kpms is documented for mice, rats and fruit flies only; no confirmed use on other species was found. For any other species, or a frame rate far from 30 fps, work through the seven checks (keypoints, target duration in frames, real `fps`, downsampling, body size, stationary periods, tracking quality per group) in [references/species-and-frame-rate.md](references/species-and-frame-rate.md) before fitting, and say that this skill has not tested it.

## What runs where

| Step | Where |
|---|---|
| DLC tracking | GPU node (`deeplabcut-hpc`) |
| `kpms_headless_fit.py` (fit, extract) | GPU node (Linux; CPU works for tiny tests only) |
| Interactive steps (noise calibration, group-setting widget) | Workstation notebook (JupyterLab with `%matplotlib widget`), optional |
| Grid movies / overlays | Wherever the videos and ffmpeg are; can be heavy |
| `kpms_summarise_results.py`, R analysis, figures | Local machine or login node (no GPU needed) |

## Rules that prevent common failures

1. **Never create `project_dir` before `setup_project`**: it refuses an existing folder (the script handles this; do not `mkdir` it).
2. **One JAX process per GPU.** JAX preallocates 75% of GPU memory (FAQ), so a second process on the same GPU runs out of memory. Job arrays: one task, one GPU, one model.
3. **Prepare once, then fan out.** For restarts or model selection run the script with `--prepare-only` first, then submit the array; concurrent tasks otherwise race on `config.yml`, QA files and `pca.p`.
4. **Reindex syllables before `extract_results`**: reindexing changes only the checkpoint. The script does this in the right order; if you do it by hand, re-extract results and redo any plots afterwards.
5. **Kappa is the main knob and is not transferable between the AR-HMM and full model**: the full model needs a lower kappa for the same durations. Tune on median syllable duration, not on syllable count, with several seeds per kappa (a single-seed scan can mislead), and re-fit after changing it. Details: the kappa section of the workflow reference.
6. **Do not interpret syllable numbers across separately fitted models.** Numbering is arbitrary per model (frequency-ordered after reindexing, which is not the same as matching).
7. **Check bodypart order across files before pooling** (`load_keypoints` assigns by position and silently mislabels). Details: `common-problems.md`.
8. **Recording names come from file names**: map them to a metadata table and check for unmatched or duplicated keys; `apply_model` with an existing name overwrites that recording's results (upstream #218). Details: `common-problems.md`.
9. **No display on compute nodes**: `MPLBACKEND=Agg`; interactive widgets do not work headless. The script skips calibration; for NaNs see `common-problems.md`.
10. **Jitter is a last resort, not a free fix for NaNs.** Check the data first. Details: `common-problems.md` (Jitter and NaNs).
11. **Pseudoreplication.** Frames and bouts are not independent. The unit is the recording, and recordings nest in animals. Model with animal random effects or aggregate to the animal.
12. **Many syllables means many tests.** Restrict to syllables above a stated usage threshold chosen before looking at group differences, and adjust (BH or similar). Syllable usage is compositional (shares sum to 1), so one syllable going up pushes others down.

## Files

- References (`references/`): `keypoint-moseq-workflow.md` (API, version changes, config, kappa, merging, data requirements), `hpc-and-troubleshooting.md`, `common-problems.md`, `downstream-analysis.md`, `syllable-statistics.md`, `use-cases-and-literature.md`, `species-and-frame-rate.md`, `tested-and-not-tested.md`; each is linked where it is needed above.
- `scripts/kpms_headless_fit.py` (resumable headless fit, `--help`), `scripts/kpms_summarise_results.py` and `scripts/kpms_results.R` (results.h5 to bouts/usage/transitions), `assets/kpms_fit.sbatch` (Slurm template).

## Watch for bug candidates

Keep an eye out for errors, unexpected behaviour or deviations from the documentation (a documented argument ignored, output that differs from the docs, silent wrong results, NaNs or degenerate fits without a data explanation). When you see one, say so, check it against the live docs and the upstream tracker (`dattalab/keypoint-moseq`, no issue template; read its CONTRIBUTING.md), and offer to draft the issue with versions, a minimal reproduction and the traceback; do not file it yourself. Procedure: the `upstream-bug-report` skill.

## Not verified

Tested on CPU with synthetic DLC-format data only; GPU, Slurm, real data, `apply_model`, grid movies, the calibration widget and other species are untested ([references/tested-and-not-tested.md](references/tested-and-not-tested.md)). If something fails on the cluster, trust the live docs and `help()` for the installed version over this file and tell the user which part was wrong.

## Related skills

- `animal-behaviour-tracking-analysis`: basic metrics from DLC output (distance, speed, immobility, ROI), the cross-check for syllable results, and the general path from metric tables to statistics.
- `deeplabcut-hpc`: producing the DLC tracking that goes into kpms.
- `mixed-models-glmm`: the generic GLMM fitting/diagnostics/reporting workflow that the syllable models hand off to.
- `gam-mgcv`: time-resolved or peri-stimulus syllable usage as a GAM.
- `hpc-python-code`: Python code that runs the fits inside cluster jobs.
- `manuscript-figures-ggplot`: journal-ready figures from the summaries and model results.
- `upstream-bug-report`: checking a suspected kpms bug against upstream issues and drafting a redacted report.
- `python-reproducible-pipeline`: wrapping tracking, fits and statistics into one re-runnable, pinned workflow (Snakemake + uv).
- `openalex`: follow-up literature searches on kpms use cases.

## Explain the reasoning (teaching rule)

Teach, don't replace the user's thinking: say briefly (a sentence or two) why things were or were not done, name the trade-off and which decision is the user's, and point to a reference for depth.

## Capture lessons (self-improvement rule)

Load the `skill-lessons` skill and append a generic, anonymised entry (no project data, IDs or paths) as soon as something unanticipated happens: an error or warning, advice or code that failed, a user correction, a version or API mismatch, missing guidance, or a recommendation that held up (`worked-well`). Also write one `use-case` entry per session. When unsure, record it with `generality: unsure`. Entries are hypotheses for `skill-feedback-triage`.
