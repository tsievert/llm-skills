# Lessons triage 2026-12-12 (fourth subset run: group I, keypoint-moseq memory and runs) research ledger

Generic wording only (public repo). Created 2026-12-12. Continues `lessons-triage-2026-12-12c-ledger.md`.
Subset run: no watermark move, no archiving. Group I = 9 actionable `keypoint-moseq` entries (memory, OOM, pilots, probes, Store stub).
Parked recheck: 1 parked entry, flagged `likely_stale`, not in group I; left for the group that owns it.

## Round 2026-12-12 X: location-aware and large-fit GPU memory (OOM, probes, NaN check, upstream status)

Entries covered: location-aware fit out of memory at 300 files; linear extrapolation of probe memory failed at 200 files; NaN scan after every iteration; OOM guidance request (known upstream limitation). Outcome proposed: needs-info (version retest) for the first, add-note for the other three.
Tier: B (4 entries, one project, two sessions; upstream-behaviour claims; target file flagged by the patch gate).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs an 80 GB GPU and about 24 million frames; local runs are CPU and synthetic |
| Upstream: code | done | kpms `fitting.py` `_wrapped_resample`: the `try` wraps only `resample_func`; a `RESOURCE_EXHAUSTED` there becomes the friendly MemoryError. `check_for_nans(model)` is called after the `try`/`except`, so an out-of-memory error inside it is not translated. jax-moseq `utils/debugging.py`: `check_for_nans` flattens the model, then one jitted `_count_nans` (`jnp.isnan(a).sum()`) over every inexact array; no off switch. Read from GitHub main, not the installed 0.8.8 copy |
| Upstream: release notes | done | jax-moseq 0.3.15 notes: location-aware peak memory cut (5.9 to 2.6 GB float32, 11.7 to 5.1 GB float64 on 3.7 M frames, one Quadro RTX 8000); saving grows with frames. The failing runs were kpms 0.8.8 with jax-moseq unknown, so possibly before that cut. Already in `kpms-version-changes.md` |
| Upstream: issues | done | kpms #287 (open, maintainer TODO): estimate memory per stage before it runs; kernel kills on Windows cannot be caught. kpms #296 (open, maintainer TODO): init and AR-HMM discrete-state steps build num_states x frames arrays, so memory grows with the dataset whatever `set_mixed_map_iters` is. Bodies read via the issues API |
| CRAN or Bioconductor | not applicable | JAX memory behaviour |
| OpenAlex | not applicable | no method claim |
| Skill text read | done | `hpc-and-troubleshooting.md` OOM row, sizing paragraph and the #177 bullet read; `syllable-postprocessing.md` location-aware section is two lines; `kpms-version-changes.md` rows 45-46 already carry the 0.3.14/0.3.15 location-aware changes. No text says memory need not be linear across phases or that the NaN check can raise the raw error |
| Cause behind the symptom | done | The skill gave a per-frame memory figure and no probing method, so a straight-line estimate looked licensed. Fix class: guidance on how to probe (bracket the target, probe the full phase, safety factor), not another figure |

### Sources

| Source | Status | Facts |
|---|---|---|
| github.com/dattalab/keypoint-moseq `keypoint_moseq/fitting.py` (main) | read | try scope as above |
| github.com/dattalab/jax-moseq `jax_moseq/utils/debugging.py` (main) | read | jitted NaN count |
| jax-moseq release 0.3.15 | read | memory numbers above |
| kpms issues #287, #296 | read | both open maintainer TODOs |
| the four entries | read | environment: kpms 0.8.8, float64, A100 80 GB; two entries say jax-moseq version unknown |

### Facts supported / claims with no source

Supported: the NaN check is one jitted call outside the OOM translation; upstream has no per-stage memory estimate yet (#287) and init/AR-HMM memory is not bounded by `set_mixed_map_iters` (#296). Not supported: that the NaN check, and not the sampler, caused the 36 GiB allocation (user's reading of the error text; not reproducible here). The skill can say the check can surface the error, not that it did.

### Proposal

- Location-aware OOM at 300 files (needs-info, rung 1, no edit): ask for the jax-moseq version in the fit environment and a short retest on kpms 0.8.10 with jax-moseq 0.3.15. Broader option: add a location-aware warning to the skill; not taken because 0.3.15 changed the very memory behaviour reported.
- Probes, NaN check, upstream status (add-note, rung 1): one short "memory probes" bullet in `hpc-and-troubleshooting.md` (memory need not be linear across model variants and phases; bracket the target size, for example three sizes around it; keep at least 1.5 times headroom; the NaN count after each iteration can raise a raw `RESOURCE_EXHAUSTED` without the friendly message; #287/#296 open). Merge with the #177 bullet; trim an equal amount from the same file.

## Round 2026-12-12 Y: sweep pilots (delete-after-metric, discriminating prefix, stale pair folders) and the Store stub

Entries covered: delete-everything pilot mode; checkpoints are huge; probe rows polluted the pilot summary; duplicate fit inflating a pair-folder count; python and python3 are the Store stub. Outcome proposed: fix (one sentence), reject x2, already-present.
Tier: A (single reports, text-only, no upstream claim beyond checkpoint size already in the skill).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not applicable | the entries describe the user's own sweep runner and collector, which are not in this repo; `kpms_headless_fit.py` has no sweep or delete option (grep) |
| Upstream | not applicable | no package behaviour claim; checkpoint size already stated in `fit-selection.md` (about 130 GB for about 24 M frames, float64) |
| CRAN or Bioconductor | not applicable | |
| OpenAlex | not applicable | |
| Skill text read | done | `fit-selection.md` scan-design bullet says a pilot that deletes fits needs a reference set, and the checkpoint bullet says plan storage; neither says a metric-only sweep can delete every model after recording its row, with guards. `hpc-python-code`/`hpc-job-scripts` hold no kpms sweep text |
| Cause behind the symptom | done | the skill covers deleting by criterion but not the simpler metric-only case. Stale pair folders and probe rows are defects of one project's collector, which the skill does not own. Python stub: covered by user memory (`~/.posit/assistant/AGENTS.md`), which is where an environment quirk of the user's machine belongs |

### Facts supported / claims with no source

Supported by the entries only (single project, `unsure`): deleting a model after its metric row is enough when only duration per kappa and seed is wanted; a same-seed refit reproduces labels (not verified here). Guards: prefix must mark a pilot, run finished OK, metric finite.

### Proposal

- Delete-after-metric: one sentence merged into the existing pilot sentence and checkpoint bullet of `fit-selection.md` (rung 1). Broader option: a `--delete-after-metric` flag in `kpms_headless_fit.py`; not taken because the script has no sweep layer and one report from a private runner is not enough.
- Probe-row prefix and pair-folder collector: reject (project-specific, no skill component).
- Store stub: already-present in user memory; nothing in the repo needs it.
