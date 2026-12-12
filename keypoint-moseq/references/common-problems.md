# Common keypoint-MoSeq problems from the upstream issue tracker

## Contents

- [How this was gathered](#how-this-was-gathered)
- [Calibration troubleshooting](#calibration-troubleshooting)
- [Other recurring problems](#other-recurring-problems)
- [Checks the maintainers asked users to run](#checks-the-maintainers-asked-users-to-run)

## How this was gathered

Read on 2026-10-29 from github.com/dattalab/keypoint-moseq (228 issues, 201 closed; Discussions are disabled; help also goes through Slack and email, which could not be searched). About 20 threads were read for maintainer answers; none of the problems below was reproduced by this skill. Issue numbers are leads: check whether the installed version is newer than the thread. Details and sources: `research/keypoint-moseq-ledger.md` in the llm-skills repo (rounds 5-7).

Counts of issues by title keyword (rough, overlapping): GPU/JAX/CUDA/install 54, loading data 39, stats and plotting 38, grid and trajectory movies 33, syllables/duration/kappa 30, NaNs and fitting 26, calibration 16, apply_model 13.

## Calibration troubleshooting

Noise calibration (`noise_calibration`) is an interactive widget (clicks on video frames). It does not run headless; the fit script skips it.

| Symptom | Cause found in the thread | Fix | Issue |
|---|---|---|---|
| No "X" after clicking, yellow circle fixed, Prev/Next do nothing | `%matplotlib widget` (ipympl) not run before `noise_calibration` in a self-written notebook | Run `%matplotlib widget` first (the tutorial notebook has it) | #229 |
| Keypoints and "x" only in the first frame, or no widget and no error | Old kpms (0.4.2), widget run from a different environment than the one JupyterLab was started in, stale packages after an update | kpms >= 0.4.3; launch JupyterLab inside the kpms environment; update and reload JupyterLab; reinstalling with conda helped two users, pip did not; low memory suspected by a maintainer; unrelated holoviews plots not showing was the same extension problem | #122 |
| Loads 30-50% of frames, then errors with a frame index larger than any recording (example 270590) after downsampling | Stale `error_annotations.csv` in the project folder from an earlier non-downsampled calibration | Delete `error_annotations.csv` (annotations must be redone) after changing downsampling or the data | #153 |
| Frames load slowly, only the skeleton and not the image appears when stepping | Known widget backend problem; a new backend was planned (release not confirmed) | Wait, step one frame at a time; unresolved in the thread | #153, #122 |
| Occluded keypoint: skip or guess? | Maintainer answer | Place the marker where you estimate the keypoint to be | #229 |
| After 5x downsampling (200 to 40 fps): `IndexError` in overlays or grid movies, tiny trajectory plots, almost no syllables | Not shown to be downsampling. The maintainer fitted the data in several configurations (latent_dim 2 and 4, with and without the failed recordings, location-aware or not, with and without downsampling) and always got reasonable plots. The user found the odd plots only with `jitter = 1e-1` on NaN-heavy data (`1e-2` was fine), and a stale JupyterLab kernel state also held wrong coordinates | Restart the kernel; lower jitter; remove failed recordings; compare `len(coordinates[key])` with video frame counts; exported inferred coordinates should have no huge or negative values. Thread never confirmed solved and is still open | #153 |

Error calibration only affects results through `error_estimator` `slope` and `intercept` in the config; a differing pair between runs can change outcomes. Headless alternative: calibrate once on a workstation and copy `slope` and `intercept` into `config.yml`.

## Other recurring problems

| Problem | Maintainer answer or finding | Issue |
|---|---|---|
| NaNs during fitting (also WSL2 with GPU) | No general fix. Clean the keypoints and remove recordings with many tracking errors. Long sleeping or stationary periods are hard for the autoregressive model: build a still/moving mask from smoothed centroid speed and a minimum duration, and model the active periods. Raising `jitter` is a last resort (see rule 10 in `SKILL.md`). On a smoke test with a tiny latent dimension and a few iterations, a NaN can follow the seed: try another seed before blaming a port or config (0.8.x stops early with a warning instead of raising, so check that the fitted model is finite) | #153, #237 |
| Odd syllable duration distribution (very many very short syllables although the median matches) | Drop unreliable keypoints (tail), pre-filter the keypoints (median filter or a short Gaussian) before modelling; the median alone does not show the shape | #186 |
| `apply_model` syllables differ from `extract_results` for the same data | The full model estimates syllables and pose jointly, so results vary run to run. The `ar_only` model is more stable and gives near-identical syllables from fit and apply. Not reproduced by maintainers | #143 |
| New data gives more syllables | Apply new data in batches in a loop. csv and h5 contain all syllables, but grid movies and trajectory plots show only syllables above `min_frequency` | #176 |
| `apply_model` erased earlier results | Results are keyed by recording name; a new recording with the same name overwrites the old one. Check that `coordinates.keys()` differ between old and new data | #218 |
| Leave out parts of a video (shelter, start and end) | Trim `coordinates` and `confidences` after loading and pass `video_frame_indexes` to calibration, grid movies, `overlay_keypoints_on_video` (and `check_videos` from 0.8.0); added in 0.4.10. Misaligned indexes, coordinates and video are the usual cause of wrong overlays | #169, #188 |
| White dot far from the animal in grid movies | Centroid speed prior. From 0.6.3 the notebook has an `estimate_sigmasq_loc` cell that sets it from the data; older versions hard-coded it. Upgrade and refit | #262 |
| Large datasets, multi-GPU out of memory | Turn off parallel message passing, raise `mixed_map_iters` (maximum about n_recordings / n_gpus, 32 used before), or fit a subset and apply the model to the rest | #236 |
| `MemoryError("Ran out of GPU memory during model initialization ...")` on a very large fit | kpms >= 0.8 raises GPU out-of-memory as a plain `MemoryError`, so a classifier that treats `MemoryError` as host RAM exhaustion mislabels it; tell them apart by the message. The message gives one failed allocation and the pool size, not the total need (a lower bound only); fits of tens of millions of frames can fail at init on 80 GB. Automatic settings pick `mixed_map_iters` from a memory estimate that can still fail at the largest sizes. Capacity ladders: `hpc-resource-allocation` references/capacity-benchmark.md | first-hand, 1 project |
| `init_model` fails after a JAX release | jax 0.6 broke it in 2025; fixed by a new jax-moseq. Install problems recur with new JAX releases, so check the jax-moseq version first | #227 |
| SLEAP csv import with 3 bodyparts | A maintainer fixed a user's loader bug (`os.path.basename` without its argument) and said 3 bodyparts is "really pushing it" for single-animal syllables | #170 |
| Group-comparison statistics unclear | The plot flags syllables with a Kruskal-Wallis test per syllable and FDR across syllables and groups (added to the upstream FAQ); stats were not returned by older releases | #226, #260 |
| Different kappa for high frame rate | The documented scan upper bound 1e7 is usually enough; higher values can be needed at high frame rates | #153 |
| Location-aware model gives different durations at the same kappa | One user needed a much larger kappa for the same median duration (1e6 standard against 1e10 location-aware); a maintainer said the right kappa depends on the dataset and to judge by median duration. The mode is experimental and many users prefer it | #267 |
| A syllable has no grid movie, or its movie shows fallback instances | FAQ: no movie below `min_frequency` (0.005) or with fewer usable instances than `rows` x `cols`; usable means passing `before_onset_sec`, `after_onset_sec`, `min_instance_duration_sec`. Lower those or use a smaller grid. The movie shows a window around onset: raise `before_onset_sec` to see the movement before it. A custom instance QC can reject most instances of fast behaviours or just reflect tracking noise: compare the reject fraction across all syllables before inferring that it is behaviour-selective | FAQ, 1 project |
| Log full of "Failed to write temporary autotune cache file" (the jobs keep running) | The JAX compilation cache directory is not writable or over quota; only compile and autotune time is lost. FAQ: the cache is `~/.cache/keypoint_moseq/jax` on Linux, deleting it is safe, and `JAX_COMPILATION_CACHE_DIR` set before Python starts moves it (for example to project storage). `grep error` matches the source-file name in the trace line, so read the lines around the match | FAQ, 1 project |
| `apply_model(..., verbose=False, **config())` raises `TypeError: multiple values for keyword argument 'verbose'` | The config contains `verbose`; drop it (and `bodyparts`, `use_bodyparts`) from the kwargs, or omit `verbose=` | local test, kpms 0.8.7 |
| Trajectory plots or dendrogram error asking for keypoints of every recording | Plotting functions need coordinates for every recording in `results`; subset `results` to the same recordings when testing | local test, kpms 0.8.7 |
| `generate_trajectory_plots(density_sample=True)` says no syllables have enough instances | Density sampling needs many instances per syllable (default `n_neighbors` 50); use `density_sample=False` for smoke tests | local test, kpms 0.8.7 |
| `setup_project(deeplabcut_config=...)` raises `KeyError: 'project_path'` | A synthetic DLC config for tests needs `project_path` | local test, kpms 0.8.7 |

## Checks the maintainers asked users to run

1. Compare frame counts for every recording:

```python
from vidio.read import OpenCVReader
keys = sorted(coordinates.keys())
videos = kpms.find_matching_videos(keys, video_dir)
for key, video in zip(keys, videos):
    print(len(coordinates[key]), len(OpenCVReader(video)), key)
```

2. After downsampling, reload the coordinates from scratch (double downsampling is a possibility) and print the shapes before and after.
3. `kpms.overlay_keypoints_on_video(..., video_frame_indexes=video_frame_indexes)` to see whether keypoints and video line up.
4. Export the inferred coordinates (docs: advanced topics, exporting pose estimates) and look for negative or huge values.
5. Delete `error_annotations.csv` after changing the data or its frame rate, and restart the kernel when plots look wrong.

Not checked: whether 0.8.3 changed the calibration widget, and whether #153 still occurs on 0.8.3. Ask the user for their kpms, jax-moseq, JupyterLab, panel and bokeh versions before diagnosing widget problems.

## Jitter and NaNs

**Jitter is a last resort, not a free fix for NaNs.** Check the data first (still periods, animal entering or leaving the frame, objects pulling keypoints off the animal); jitter can hide NaNs without fixing the cause. The FAQ (read 2026-11-20) allows raising it from 1e-3 to at most 1e-2, and says it acts only in the serial Kalman sampler (CPU, or `parallel_message_passing=False`), so it does nothing in the GPU default. Raise it one step at a time and look at trajectory plots (upstream #153: 1e-1 gave odd coordinates). Float32 is the 0.8.6 default and not a documented NaN cause. Since 0.8.10 the docs state that `jitter` only affects the serial Kalman sampler (CPU default); a CPU fit at default jitter can differ slightly from a GPU fit, and `jitter=0` on CPU matches the GPU sampler.

## Bodypart order and recording names

**Check bodypart order across files before pooling.** `load_keypoints` takes the bodyparts from the first file and assigns the others by position, silently mislabelling a file with a different column order (tested on 0.8.3). `scripts/kpms_headless_fit.py` compares the csv/h5 headers first and exits listing the differing files (`--skip-header-check` to override); if you load files another way, check the headers yourself.
**Recording names come from file names.** DLC names usually include a long `DLC_...` network suffix and multi-animal files become `<file>_<individual>`. Strip and map names to a metadata table explicitly and check for unmatched or duplicated keys. Results are keyed by recording name, so `apply_model` on new data with a name that already exists overwrites that recording's results (upstream #218): check `coordinates.keys()` of old and new data differ.
