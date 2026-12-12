# Choosing kappa and selecting a fit

## Contents

- Kappa (stickiness) and syllable duration
- Checking the fit
- Comparing a candidate with the production fit
- Status reports first

How to run the fit is in [keypoint-moseq-workflow.md](keypoint-moseq-workflow.md); cluster jobs for seed and kappa arrays in [hpc-and-troubleshooting.md](hpc-and-troubleshooting.md).

## Kappa (stickiness) and syllable duration

- Kappa controls how long syllables last. Higher gives longer, fewer transitions. Tune it by the **median syllable duration**: docs give about 400 ms (12 frames at 30 fps) as a target for rodents. Adjust by factors of 10 or more and refit.
- AR-HMM stage needs a higher kappa than the full model for similar durations. Docs example: 1e6 for the AR stage and 1e4 for the full model (starting values, not recommendations for your data).
- The target is a duration in frames, so it depends on fps and species: `duration_s x fps` (about 400 ms is the rodent rule of thumb: 12 frames at 30 fps, 10 at 25, 8 at 20). Published studies chose kappa by matching 400 ms or a median of 10 frames and by checking grid movies; their values span 1e-6 to 1e10 (see `use-cases-and-literature.md`), and the docs scan stops at 1e7, which a maintainer called typically high enough but not always at 100-200 fps. Never reuse a kappa from another setup.
- Fit until duration stabilises: about 25-50 iterations for AR-only; 10-50 for the full model on CPU, about 100 on a GPU (kpms 0.8.10 FAQ; 0.8.9 said under 10 for AR-only, which reads durations off too early: too long in the AR stage, too short in the full model, and more seed-to-seed spread). Then run 200-500 iterations (defaults in the script: 50 AR + 500 full).
- Automatic scan from the docs: `kappas = np.logspace(3, 7, 5)`; per kappa fit AR (50 iters) at kappa and the full model (200 iters) at kappa/10, then `kpms.plot_kappa_scan(kappas, project_dir, prefix)`. Run as an array, one kappa per task (adapt the fit script: it already takes `--kappa-ar` and `--kappa-full`, set the latter to a tenth of the former and name models by kappa).
- **Scan design.** With several GPUs, prefer a parallel grid (5-8 kappas with at least 3 seeds per kappa: a single-seed scan is one draw, so make no claim about a trend or a lower-kappa outcome from it) over sequential bisection. Run it on the production iteration schedule (or check afterwards that the production median matches) and budget scan time as candidates x full-fit time. The cost driver of a later seed scan is the share of seeds whose median duration lands in the target window, which stays roughly constant across kappa when seed spread does not shrink: estimate it per candidate kappa from about 10 seeds before committing to a large scan. If a pilot deletes fits by a criterion (duration band), decide first which structural comparisons are wanted and keep a small reference set or the syllable labels, because deleted fits cannot be compared later.
- **Reading the results.** The median duration is an integer number of frames (treat 1-2 frame differences as noise) and can stay flat over decades of kappa and then rise, so a plateau judged from few seeds is weak evidence of a ceiling: a small probe at a larger kappa is cheap. Seed-to-seed spread at one kappa has exceeded the kappa effect, so replicate seeds and check the median duration of the final multi-seed fits before calling a relation monotone or flat. Equal median duration does not imply equal syllable structure: compare the full duration distributions and grid movies, especially after raising kappa far beyond published values (a very sticky prior can merge behaviour). Before an all-pairs agreement analysis, drop identical-label pairs (a pilot and a production fit with the same kappa and seed can be one model).
- Checkpoints keep a snapshot at every save interval; `load_checkpoint(..., iteration=n)` loads one, so duration versus iteration shows whether enough iterations ran without refitting. Checkpoints are large (about 130 GB for ~24M frames in float64): plan storage per fit. When a sweep only needs the median duration per kappa and seed, delete each model right after its metric row is written, guarded by a pilot-only name prefix, a finished run and a finite metric, and state the checkpoint size when sharing code.

## Checking the fit

1. Median duration and the count of syllables above `min_frequency` (0.005 default in plots).
2. Fitting progress PDF (`fitting_progress.pdf` in the model folder).
3. Grid movies / trajectory plots per syllable (`generate_grid_movies`, `generate_trajectory_plots`); needs the videos. This is the only way to judge whether a syllable is meaningful.
4. Multiple seeds: fit about 20 restarts for a final model per docs (`init_model(..., seed=jax.random.PRNGKey(i))`), then `kpms.expected_marginal_likelihoods(project_dir, model_names)` (returns scores and standard errors; verified to run on 0.6.6; deterministic, but each score is relative to the set of models passed in, so scores and standard errors change when seeds are added and only compare within one run: rescore all candidate seeds together, never mix scores across runs, and fix any "within 1 SE" tie-break rule knowing the SEs shrink as the number of models grows), choose the best, and compare syllable assignments between runs with `plot_confusion_matrix(results_1, results_2)`. If different seeds give very different syllables, report that instead of presenting one run as the truth. Compare EML gaps in units of the reported standard errors: when several seeds lie within about one SE of the best (seen with median durations of 18 to 29 frames at one kappa), EML cannot separate them and kappa does not fix seed-dependent duration modes. The docs and paper give no tie-break; state one before looking at the scores (for example, among fits within 1 SE of the best, take the one nearest the target duration), log the candidate set with the chosen model, and report it as a researcher choice. Add seeds rather than picking by eye.

## Comparing a candidate with the production fit

State an acceptance criterion in terms of the spread of a pool of fits, not of one fit. A criterion fixed in advance (for example a short-run fraction no worse than the production fit) gave a different verdict depending on which single survivor was chosen, because the fraction varied between seeds by about as much as the gap. So also compare the candidates with each other (an all-pairs agreement baseline over comparable fits, identical-label pairs dropped) and ask whether the candidate-versus-production gap exceeds the spread inside the pool. Report the pool, the criterion and the verdict together.

## Status reports first

Before asking the user for more verification blocks, ask for the pipeline's own status JSON files (combine and enrich steps): they already record the recording count, the syllable count and the metadata matches. Add checks only for what they do not cover.
