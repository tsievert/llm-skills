# keypoint-MoSeq workflow reference

## Contents

- [Version changes that matter (0.6.6 to 0.8.10)](#version-changes-that-matter-066-to-0810)
- [Pipeline (interactive Python API, as in the tutorial)](#pipeline-interactive-python-api-as-in-the-tutorial)
- [Output structure](#output-structure)
- [Config keys that matter](#config-keys-that-matter)
- [Kappa (stickiness) and syllable duration](#kappa-stickiness-and-syllable-duration)
- [Preparing the data: still periods, filtering, trimming](#preparing-the-data-still-periods-filtering-trimming)
- [Checking the fit](#checking-the-fit)
- [Applying a fitted model to new recordings](#applying-a-fitted-model-to-new-recordings)
- [Advanced options (from the docs, none run here)](#advanced-options-from-the-docs-none-run-here)
- [Data requirements (FAQ)](#data-requirements-faq)

Other references: [kpms-version-changes.md](kpms-version-changes.md) (release table), [fit-selection.md](fit-selection.md) (kappa, seeds, acceptance), [syllable-postprocessing.md](syllable-postprocessing.md) (merging, splitting).

Source: kpms stable docs (modeling tutorial for notebook version "0.8", FAQs, advanced topics, analysis) re-read 2026-10-29 against 0.8.3, plus runs on 0.6.6, 0.8.0 and (2026-10-29, scripts, CPU) 0.8.3. Re-check against the installed version. Since 0.8.0 the tutorial passes `metadata=metadata` to `init_model` and `**config()` (so `fps`) to `fit_model`, validates videos with `check_videos`, and starts with `kpms.check_installation(notebook_version="0.8")`. `scripts/kpms_headless_fit.py` passes `metadata=` and `fps=` (needs >= 0.8.0). Research record: `research/keypoint-moseq-ledger.md` in the llm-skills repo.

## Version changes that matter (0.6.6 to 0.8.10)

The table of release changes (renamed arguments, changed defaults, jax-moseq requirements, float32 from 0.8.6) is in [kpms-version-changes.md](kpms-version-changes.md). Read it before writing code for any installed version.

## Pipeline (interactive Python API, as in the tutorial)

```python
import keypoint_moseq as kpms
project_dir = "proj"
config = lambda: kpms.load_config(project_dir)

# 1. Load DLC output (csv or h5; folder is searched recursively)
coordinates, confidences, bodyparts = kpms.load_keypoints("dlc_out/", "deeplabcut")
kpms.check_nan_proportions(coordinates, bodyparts, breakdown=True)
kpms.check_installation()   # prints versions and JAX devices (0.8.0+)

# 2. Project + config (setup_project fails if project_dir exists)
kpms.setup_project(project_dir, deeplabcut_config="dlc/config.yaml")   # or bodyparts=..., skeleton=...
kpms.update_config(project_dir, use_bodyparts=[...], anterior_bodyparts=["nose"],
                   posterior_bodyparts=["spine4"], fps=30, video_dir="videos/")
kpms.check_videos(coordinates, print_table=True, **config())   # optional, needs the videos (0.8.0+)

# 3. Preprocess
coordinates, confidences = kpms.outlier_removal(coordinates, confidences, project_dir,
                                                overwrite=False, **config())
data, metadata = kpms.format_data(coordinates, confidences, **config())
# kpms.noise_calibration(...) is interactive (widget); optional

# 4. PCA, latent_dim, sigmasq_loc
pca = kpms.fit_pca(**data, **config()); kpms.save_pca(pca, project_dir)
kpms.update_config(project_dir, latent_dim=4)   # stored under ar_hypparams: read it back as config()["ar_hypparams"]["latent_dim"]
kpms.update_config(project_dir, sigmasq_loc=kpms.estimate_sigmasq_loc(data["Y"], data["mask"], filter_size=config()["fps"]))

# 5. AR-HMM then full model
model = kpms.init_model(data, metadata=metadata, pca=pca, **config())
model = kpms.update_hypparams(model, kappa=1e6)
model, model_name = kpms.fit_model(model, data, metadata, project_dir, ar_only=True, num_iters=50, **config())
model, data, metadata, it = kpms.load_checkpoint(project_dir, model_name, iteration=50)
model = kpms.update_hypparams(model, kappa=1e4)
model = kpms.fit_model(model, data, metadata, project_dir, model_name, ar_only=False,
                       start_iter=it, num_iters=it + 500, **config())[0]

# 6. Reindex (checkpoint only), then extract
kpms.reindex_syllables_in_checkpoint(project_dir, model_name)
model, data, metadata, it = kpms.load_checkpoint(project_dir, model_name)
results = kpms.extract_results(model, metadata, project_dir, model_name)
kpms.save_results_as_csv(results, project_dir, model_name)
```

`scripts/kpms_headless_fit.py` implements this headless and resumable. Findings from running it on 0.6.6 (the 0.8.3 re-run is noted per bullet and below):

- `fit_model(..., model_name)` accepts a name on the first call, so a chosen name works as the resume key; without it kpms auto-names the folder with a timestamp.
- `extract_results` adds to an existing `results.h5`. In 0.6.6 the `overwrite` argument did not exist; in 0.8.3 it does and recordings already in the file raise without it. The script deletes the derived file first, which works on both and also drops recordings no longer in the data.
- **Bodyparts are taken from the first file and assigned by position.** A file whose columns are in a different order loads without a warning, with its keypoints in the wrong slots (found on 0.8.3, synthetic data). `scripts/kpms_headless_fit.py` checks every csv/h5 header and exits on a mismatch; for other loaders check the headers yourself (`common-problems.md`, rule 7 in `SKILL.md`).
- A custom `setup_project(bodyparts=...)` writes a placeholder skeleton (`BODYPART1`...) that triggers warnings; pass a real `skeleton` (the script builds a chain) or use the DLC config.
- Resuming works from `checkpoint.h5` (latest iteration); the full-model kappa persists in the checkpoint (checked: 1e4 after a resume).

## Output structure

`{project_dir}/{model_name}/results.h5`: one group per recording with datasets `syllable` (frames,), `latent_state` (frames, latent_dim), `centroid` (frames, 2 for 2D), `heading` (frames,). Names containing `/` (from `path_in_name=True`) become nested groups. The per-recording CSV export (`save_results_as_csv`) has columns `syllable, centroid x, centroid y, heading, latent_state 0..k`. Verified on 0.6.6 and again on 0.8.3 (layout unchanged): R and h5py readers equal these. `compute_moseq_df` output also carries an `fps` column.

## Config keys that matter

| Key | Meaning / advice |
|---|---|
| `use_bodyparts` | Subset and order of keypoints in the model. 5-10, informative, whole body; omit rodent tails |
| `anterior_bodyparts`, `posterior_bodyparts` | Define heading; choose robust, rarely occluded points |
| `fps` | Must be the real frame rate. Syllable durations and kappa targets depend on it |
| `latent_dim` | Default heuristic in the tutorial: dims explaining 90% of PCA variance, or 10, whichever is lower. The script applies this unless `--latent-dim` is given. Memory grows with it |
| `outlier_scale_factor` | Tutorial uses 6.0 for outlier removal |
| `sigmasq_loc` | Set from `estimate_sigmasq_loc` (tutorial heuristic) |
| `video_dir` | Only needed for movies and overlays |

The kappa value is not a config key you edit by hand: it is read at `init_model` and changed with `update_hypparams(model, kappa=...)`.

## Kappa (stickiness) and syllable duration

Kappa is the main knob: tune it on the median syllable duration (about 400 ms for rodents, in frames at the real fps), with several seeds per kappa. Targets, the AR-HMM versus full-model values, the scan and how to read it: [fit-selection.md](fit-selection.md).

## Preparing the data: still periods, filtering, trimming

Collected from upstream issues (#237, #186, #169, #188; not reproduced here, see `common-problems.md`):

- **Long still periods** (sleep, inactivity) are hard for the autoregressive model and can end in NaNs. Build a mask from smoothed centroid speed and a minimum duration, and model the active periods (slice coordinates and confidences, keep the frame index offsets).
- **Odd duration distribution** (many very short syllables although the median is right): drop unreliable keypoints and pre-filter the keypoints (median filter or a short Gaussian) before modelling.
- **Trimming** (animal absent, shelter, start and end of a video): trim `coordinates` and `confidences` after loading and pass `video_frame_indexes` to calibration, grid movies, `overlay_keypoints_on_video` and (0.8.0+) `check_videos`.
- **Jitter**: leave at the default (1e-3). The FAQ says it only acts in the serial Kalman sampler (the default on CPU or with `parallel_message_passing=False`), so on a GPU fit with the default parallel sampler raising it does nothing. Rule 10 in `SKILL.md`.

## Checking the fit

Median duration, progress PDF, grid movies and multi-seed selection (EML, tie-break rule, acceptance criterion): [fit-selection.md](fit-selection.md).

## Applying a fitted model to new recordings

Load the checkpoint, load and outlier-filter new keypoints, `format_data`, then `kpms.apply_model(model, data, metadata, project_dir, model_name, **config())`. Use `overwrite=True` when re-applying to recordings from the original training set (docs recommend applying to both new and original data to control for assignment differences). Pass `num_iters` explicitly with `ar_only=True`; since 0.8.2 the default is one iteration. Refit instead of applying when the new data differ in setup (camera, body size, keypoint set). Syllables absent in some recordings are expected and give zero counts.

## Migrating an existing script set

1. Ask which entry point (orchestrator or sbatch chain) is the live one, and derive the file set from what it references; do not assume a module or personal clone on `PYTHONPATH` is current. How to identify the live generation and to reorganise or patch a script folder reversibly: `hpc-job-scripts/references/orchestrator-operations.md`.
2. Grep the scripts for argument and function names in the version-change table above (renamed arguments are silently ignored).
3. List manual memory knobs that newer versions replace (for example automatic segmenting in 0.8.x).
4. Hard-coded caps (file counts, frames) hide why they were chosen: ask the user for logs or JSON summaries of the last runs to recover the real ceiling, and record the GPU model with it.
5. Port each step by its intent, with the new-version defaults (float32, automatic message passing and segmenting, no mixed-map); keep old memory knobs only as opt-in experiment flags. An explicit `parallel_message_passing=False` disables the 0.8.6 segmenting benefit. Document each legacy step's intent before porting.
6. Find silent renames mechanically: diff function signatures (AST) of the old sdist and the new wheel. Functions with `**kwargs` swallow renamed arguments without error; those without raise `TypeError`. `min_duration` also changed units (frames to seconds). Keep an AST test that old argument names do not appear in ported scripts.
7. `fit_model(num_iters=N)` is the END iteration index, not an additional count: 300 with `start_iter=50` means 250 more. `fit_pca` caps frames by default (`PCA_fitting_num_frames=1000000`), so a very-large-memory PCA request may be obsolete; check with `seff` after the first run.
8. Ask for a tar of the previous run without bulk data (config, mask metadata, JSON logs): it answers most design questions before asking the user. Check a ported seeded file-selection step by replaying it and comparing the selected list with the previous run.
9. A script the orchestrator does not reference may be a missing pipeline step (for example QC or metadata enrichment) rather than legacy: ask about each one that consumes final results (grep limits: `orchestrator-operations.md`, "Judging whether a script is still used").

## Advanced options (from the docs, none run here)

- Temporal downsampling: `downsample_timepoints(coordinates, rate)`, then pass `video_frame_indexes` to calibration and movie functions (trimming: see "Preparing the data").
- Merging, splitting and location-aware modelling: [syllable-postprocessing.md](syllable-postprocessing.md).
- Memory: 0.8.6 fits in float32 and picks the segment count from a pre-fit memory check, so try a plain fit first. Manual fallbacks (older advice, not re-measured on 0.8.6): `parallel_message_passing=False` (about 4-6 times less memory, slower; the FAQ now lists `parallel_message_passing=True` only as a NaN remedy, on by default on GPU), `set_mixed_map_iters(n)`; `set_mixed_map_gpus(n)` is still in the FAQ for multi-GPU on Linux (from source reading, tested only on 2 fake CPU devices via `XLA_FLAGS=--xla_force_host_platform_device_count=2`, not on a GPU: it stores a global and the mapped step uses `pmap` per device when n is above 1; check `jax.device_count()` first and read peak memory per device, since device 0 alone under-reports; the gain in the memory ceiling is untested); or fit on a subset and `apply_model` to the rest.

## Data requirements (FAQ)

- A few hours of video (several hundred thousand frames) is the rule of thumb; more data gives more syllables (HDP prior), so rare behaviours need more data.
- Multiple animals of similar size: one model, one key per individual (`<file>_<individual>` for multi-animal DLC, `<file>_track0` for SLEAP; `exclude_individuals` defaults to `['single']`; set `shared_videos=True` in `check_videos`). Different sizes (adults and pups): separate models.
- NaNs: `check_nan_proportions`; consider re-running tracking with a lower detection threshold. Test for tracking quality: can you tell what the animal does from the keypoints alone.
- 3D (anipose) is loadable; grid movies need `keypoints_only=True` or a single camera.
- License: academic use free (Harvard licence); commercial use needs permission. Citation: Weinreb et al. 2024, Nature Methods (https://www.nature.com/articles/s41592-024-02318-2).
