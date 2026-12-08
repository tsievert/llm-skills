# Merging, splitting and checking syllables after the fit

## Contents

- Merging similar syllables
- Location-aware modelling
- Splitting one syllable by velocity after fitting

How to fit and select a model: [fit-selection.md](fit-selection.md). Usage, duration and transition analysis: [downstream-analysis.md](downstream-analysis.md).

## Merging similar syllables

kpms has merge functions (Advanced topics in the docs): `kpms.generate_syllable_mapping(results, [[1,3],[4,5]])`, then `kpms.apply_syllable_mapping(results, mapping)` to get new results, and `save_hdf5` to a new file (docs name `results_merged.h5`; grid movies and trajectory plots can be regenerated into separate `_merged` folders). Keep the original folder and report the merge rule.

- **Numbering.** The docs do not say how merged IDs are numbered. Reading `keypoint_moseq/util.py` on the upstream `main` branch (2026-12-08, not the installed version): each group counts as one unit with the summed frequency, and all IDs, grouped or not, are renumbered by frequency rank, so a group does not take its first member's ID. `apply_syllable_mapping` remaps only `syllable` and copies the other fields (such as `latent_state`) unchanged. On 0.8.8 an empty merge list renumbered all syllables by decreasing frequency (see the splitting section); merging with real groups has not been run here. Check the IDs after merging, and name syllables after merging.
- **Unmapped labels.** `apply_syllable_mapping` raises `KeyError` for a label missing from the mapping. A lookup table you build yourself (for example an array indexed by old label) must do the same: check that no label exceeds its largest key, because clipping silently assigns such labels to the last entry.
- **Decide merges from real-video grid movies.** Keypoints-only movies can mislead: one project merged groups that real video did not support. Keep unsure syllables unmerged. `kpms.plot_similarity_dendrogram` shows distances between the syllables' median trajectories and can suggest candidates; it is an aid, not a verdict.
- **Sanity check.** Compare the members' usage across conditions before merging: members that move in opposite directions between groups argue against merging them.
- **Grid movies from the real video.** Frames come from `video_dir` in the config; the docs show only `generate_grid_movies(results, project_dir, model_name, coordinates=coordinates, **config())` and list no other arguments on that page. Read `help(kpms.generate_grid_movies)` for the installed version (options such as a keypoints-only switch, the minimum syllable frequency and which syllables are drawn); not run here.

## Location-aware modelling

Location-aware modelling (`location_aware=True`): experimental, not tested in the paper.

## Splitting one syllable by velocity after fitting

Use when one syllable visibly covers two behaviours (for example slow and fast locomotion) that a velocity cut separates. Source: a kpms maintainer's answer in the official kpms Slack (2026-12, pasted by the user, paraphrased here); run on 0.8.8 on synthetic data only (CPU, 2026-12-08), not on real data or with grid movies.

1. **Preferred if the model is not yet deep into analysis:** refit with `location_aware=True`, which uses velocity and angular velocity when finding syllables (experimental, untested here, see "Location-aware modelling" above).
2. **Post hoc relabelling** changes only the labels in `results.h5`. The AR parameters of the model are not changed, so use it for group analysis of usage, durations and transitions, not for analysing the dynamics of each half; for that refit.

```python
import os
import numpy as np
import keypoint_moseq as kpms

syllable = 5      # syllable to split
threshold = 100   # mean centroid speed over the instance, in px/s (calibration dependent)
split_name = model_name + "_split"

results = kpms.load_results(project_dir, model_name)
fps = kpms.load_config(project_dir)["fps"]
new_syllable = max(r["syllable"].max() for r in results.values()) + 1

for r in results.values():
    s = r["syllable"]
    velocity = np.r_[0, np.linalg.norm(np.diff(r["centroid"], axis=0), axis=1) * fps]
    onsets = np.r_[0, np.flatnonzero(np.diff(s)) + 1]
    offsets = np.r_[onsets[1:], len(s)]
    for on, off in zip(onsets, offsets):
        if s[on] == syllable and velocity[on:off].mean() > threshold:
            s[on:off] = new_syllable

os.makedirs(os.path.join(project_dir, split_name))
kpms.save_hdf5(os.path.join(project_dir, split_name, "results.h5"), results)
```

Then set `model_name = split_name`, reload `results`, and rerun the grid-movie and analysis steps; everything reading `project_dir/<model_name>/results.h5` treats the halves as two syllables.

Optional, before `save_hdf5`: `mapping = kpms.generate_syllable_mapping(results, [])` and `results = kpms.apply_syllable_mapping(results, mapping)` renumbers all syllables by frequency (`mapping[syllable]` and `mapping[new_syllable]` give the two halves' new IDs). This changes other IDs too, so names given earlier no longer match.

Checks and cautions (the first four observed on 0.8.8, synthetic data):
- `results.h5` holds `centroid`, `heading`, `latent_state`, `syllable` per recording, so the velocity uses `centroid` in the units of the input keypoints (pixels unless calibrated, so convert the threshold: px/s depends on camera setup).
- Without renumbering, only the split syllable's frames changed (7561 frames became 2022 + 5539; all other labels and the total frame count identical). With renumbering the halves got IDs by frequency (the larger half became 0).
- `compute_moseq_df` and `compute_stats_df` ran on the split folder; the syllable count rose by one.
- `os.makedirs` raises if the folder exists and `save_hdf5` asserts that the file does not exist (`exist_ok=True` allows overwriting), so rerunning the snippet fails the second time; delete the folder or pass `exist_ok=True` deliberately. Keep the original folder untouched.
- Choose the threshold from data (a histogram of mean instance speeds for that syllable; a bimodal histogram supports the split) before looking at group differences, and report it as a post hoc relabelling rule in the provenance. Check both halves in grid movies from real video.
- Instances are split whole: the mean over a bout decides, so a bout containing both speeds goes entirely to one half.
