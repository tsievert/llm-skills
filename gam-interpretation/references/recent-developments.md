# Recent developments and how to stay current

Revised 2026-12-08. gratia 0.12.1 (CRAN, 2026-11-23) was the latest release; the changelog top section was read in full and the tests below were run on 0.12.1 with mgcv 1.9-5, R 4.6.0 and ggplot2 4.0.x, on synthetic data and the `CO2` data. Always test the installed version.

## Contents
- Re-check protocol
- Simulation-count argument names (one table)
- Feature status table (tested on 0.12.1)
- What changed in 0.12.1 and breaking changes
- Installing gratia
- Other tools worth knowing
- Where to look for new work

## Re-check protocol

1. Versions: `packageVersion("gratia")`, `packageVersion("mgcv")`; compare with CRAN and https://gavinsimpson.github.io/gratia/. R prints dev versions like `0.12.1-3` as `0.12.1.3`. gratia 0.12.1 needs R >= 4.4.0, mgcv >= 1.9-4, ggplot2 >= 4.0.3 and patchwork >= 1.3.2.
2. Test which functions exist: `sapply(c("conditional_differences", "conditional_values", "response_derivatives", "ale", "compare_smooths", "random_effect_samples", "fixed_effects", "gratia_theme_set"), \(f) f %in% getNamespaceExports("gratia"))`.
3. Read the changelog top section (`utils::news(package = "gratia")` offline, or https://gavinsimpson.github.io/gratia/news/index.html) for breaking changes since the user's version, and the relevant articles (especially the sampling migration guide, https://gavinsimpson.github.io/gratia/articles/sampling-migration.html).
4. If the installed version is older, use the older-version-safe pattern (for example `predict(type = "lpmatrix")` contrasts) and tell the user what a newer gratia offers. Do not upgrade packages without asking.
5. When code errors or seems to ignore a setting, read `?fn` for the installed version and check the effect on the output (for example band width), not that the call ran.

The development version after 0.12.1 (unreleased, read on the news page 2026-12-08) extends `simultaneous_method = "tube"` to `bs = "bs"`, `"cc"` and `"cp"` smooths in `smooth_estimates()`, `derivatives()` and `difference_smooths()`, and adds `contour_labels = TRUE` to `draw()`. Only the first part of the news page was read.

## Simulation-count argument names (one table)

Names are not uniform. Tested on 0.12.1.

| Function | Count argument | Wrong name |
|---|---|---|
| `smooth_samples()`, `fitted_samples()`, `derivative_samples()`, `posterior_samples()`, `add_*()` helpers | `n_draws` (and `n_grid`); `derivative_samples()` takes `model`, helpers take `data`; sampling arguments must be named | `n`, `n_sim`, `n_vals`, `freq`, `newdata`, `ncores` error with a migration message |
| `response_derivatives()`, `conditional_differences()` | `n_sim` | `n_draws` errors ("matched by multiple actual arguments") |
| `fitted_values(interval = "simultaneous")` | `n_sim` (changed the band: mean width 2.64 at 50 draws, 2.71 at 5,000) | `n_draws` is **silently ignored** (identical result) |
| `draw()`/`smooth_estimates()`/`difference_smooths()` bands | `n_sim` | not tested |
| `confint(type = "simultaneous")` | `nsim` | `n_draws` returned a result; whether it takes effect was not checked, do not rely on it |

## Feature status table (tested on 0.12.1)

"Run" means the call executed in a fresh R session; output was checked only where a result is named.

| Feature | Result |
|---|---|
| `conditional_values()` | works; two numeric covariates in one condition give a 50 x 50 grid |
| `conditional_differences()` (`by` and `condition` both required) | verified on factor-by and `sz` models |
| `ale()`, `draw()` | works (41-row result for a one-covariate call) |
| `fitted_samples()` | returns a `.parameter` column; `quantity = "expectation"` accepted (identical for a Gaussian identity-link model); on `gaulss()` default returns `mean` and `sd` |
| `derivative_samples(n_draws =)` | runs; default grid 200 |
| `variance_comp(type = "terms")` | `.proportion*` columns with intervals and a `total` row (simulated Gaussian GAM; proportions summed to 1). Builds before 0.11.2.73 returned the penalty table for this call |
| `difference_smooths()` on factor-by (`CO2`, unequal `conc` grids) | runs (100 rows); `interval = "simultaneous"` and `order = 1` also run; failed in 0.11.2.73 |
| `difference_smooths()` on `bs = "sz"` | **still errors** (`subscript out of bounds`) |
| `derivatives()`, `smooth_samples()`, `draw()` on `sz` | work (`smooth_samples` printed a Cholesky fallback warning to `mgcv::rmvn()` once) |
| `simultaneous_method = "tube"` in `derivatives()`, `smooth_estimates()` | runs for `tp` and `cr` smooths of one covariate and returns `.crit`; the changelog restricts it to supported one-dimensional cubic splines; the `tp` result was not checked against the documentation's supported list |
| `compare_smooths()` | runs (2 rows x 5 columns); not plotted |
| `random_effect_samples()`; `marginalise = TRUE` in `fitted_values()`, `fitted_samples()` | run on a `s(Plant, bs = "re")` model; numbers not checked against a manual integral |
| `fixef()` | **removed**; `fixed_effects()` returns the named coefficient vector |
| `dharma_residuals()` | returns a plain numeric vector |
| theme API (`geom.gratia.smooth = element_geom(...)`) | works; `smooth_col` still warns (deprecated as of 0.11.3) |
| `grouped_by` | deprecated; warns and points to `grouped` |
| `parametric_effects(transform =)` | deprecated; use `back_transform = !transform` |
| `evaluate_smooth()` | exported but errors ("defunct", use `smooth_estimates()`) |
| `draw()` default panels | smooths plus parametric terms (5 panels vs 3 with `parametric = FALSE` for a `Type + Treatment` model with two smooths) |
| `draw(cyclic = "polar")` | runs on a `cc` smooth (viewed) and a factor-by cyclic smooth |
| `draw(surface = "tile")`; `surface = "3d"` with `ci_3d = TRUE` | tile runs; 3D needs **both** `ggcube` and `sf` (errors name them one at a time); ran for two surfaces, images not viewed |
| `draw_label_control()` | runs; effect on labels not inspected |
| `fitted_moments()`, `conditional_moments()`, `family_parameters()` | run; long format (`.parameter` = mean, variance, cv). Checked against analytic values for Poisson, Gamma (log link) and `gaulss()` (variance equals (1/tau)^2) |
| `shape_intervals()` | needs `estimate`, `lower`, `upper`, `data` (complete grid) and a named `constraints` list; on hand-made bands monotone and convex outputs satisfied the shape and the band width did not grow. Not callable on a `smooth_estimates()` tibble alone |
| `interval_method = "shape"` on an `scasm()` fit in `draw()`/`smooth_estimates()`/`confint()` | runs, each with the warning that pointwise calibration is not guaranteed |
| glmmTMB: `draw()`, `assemble()`, `smooth_estimates()`, `appraise()` | run (smooth, random-intercept QQ and factor panels; Poisson and zero-inflation smooths also drew). `fixed_effects()` errors for glmmTMB: use `glmmTMB::fixef()` |
| `shape_confidence_set()`, `surrogate_residuals()`, `residuals_covariate_plot()` | exported; not run |
| sdmTMB, SCAM, `loo`/`bayesplot` methods, GJRM, mirai workers | not run |

## What changed in 0.12.1 and breaking changes

Version 0.12.0 was never released; 0.12.1 contains its changes. Full list: the changelog. What changes code or output:

- `draw()`/`assemble()` draw parametric terms by default with intercept uncertainty in their intervals; with `back_transform = FALSE` parametric plots use covariates as evaluated in the model (`log(x)` against `log(x)`). `draw.basis()` draws contour lines by default (`contour = FALSE` restores).
- `grouped` and `show_ci` replace `grouped_by`; colour, alpha and linewidth arguments are deprecated in favour of ggplot2 theme components (`gratia_theme_get()/set()/update()`, `gratia_palette()`).
- `fitted_samples()` and `fitted_values()` return all distribution parameters represented by predictors; request `quantity = "expectation"` for expected responses. Gaussian location-scale models now return the standard deviation, not its reciprocal.
- Derivative sampling grid defaults to 200 points (`n_grid = 100` for the old resolution); surface grids default to 50 x 50 (`n_2d`); the derivative step is chosen automatically (`eps = NULL`).
- `posterior_samples()` uses separate random-number streams for coefficients and responses, so seeded response draws differ from older releases.
- Native `mgcv::scasm()` smooths default to `overall_uncertainty = FALSE`.
- `fixef()` removed; use `gratia::fixed_effects()` (or `nlme::fixef()`, `lme4::fixef()`, `glmmTMB::fixef()` for those fits).
- New: `conditional_differences()`, `compare_smooths()`, `random_effect_samples()` and `marginalise`, `fitted_moments()`, `ale()`, `variance_comp(type = "terms")` for `gam()`, `bam()`, `gamm()`, `gamm4()`, simultaneous bands for single smooths and `fitted_values()`, tube bands, `cyclic = "polar"`, `surface = "tile"/"3d"`, `back_transform`, scalable `appraise()` from 10,000 observations, quantile and surrogate residuals, posterior predictive checks, multi-chain MH with `sampling_diagnostics()`, glmmTMB, sdmTMB, gamm4, GJRM and SCAM support.
- Dependencies raised (above); `tweedie` is now optional; `mirai::daemons()` workers speed up derivatives, smooth sampling and ALE; glmmTMB support needs glmmTMB 1.1.15.2 or later; mgcv B-spline tensor products (`bs = "bt"`, mgcv >= 1.9-5) are supported.

## Installing gratia

- 0.12.1 is on CRAN; a plain `install.packages("gratia")` is enough. Installs from GitHub or other non-CRAN sources need the user's explicit permission (project rule). Update R, mgcv, ggplot2 and patchwork first if needed.
- A running session keeps the old namespace loaded; restart R (or `unloadNamespace("gratia")`) after installing. To test the installed build rather than the loaded one, run the check in a fresh process (for example `callr::rscript()`). Ask before installing packages.
- If a development build fails to load, fall back to CRAN.

## Other tools worth knowing

- `marginaleffects` (1.0.0 installed; `predictions()`, `avg_predictions()`, `comparisons()`, `slopes()`, `plot_*()` exported): works with mgcv GAMs and `bam`, with delta-method or simulation intervals and `exclude` passed to `predict.gam`. Averaging over the sample (average marginal effects) answers a different question from predictions at fixed covariate values; state which. See https://marginaleffects.com/bonus/gam.html. Behaviour not run here.
- `ggeffects`, `modelbased`: alternative prediction interfaces; check how they treat random effects (population-level vs typical group). `mgcViz`: interactive visualization of mgcv fits.
- `DHARMa` and gratia's `dharma_residuals()` (no DHARMa dependency) for simulation-based residuals.
- gratia articles (pkgdown "Articles"): model diagnostics; prediction comparisons and rates of change; read smooth effects, interactions and surfaces; variance components; data slices; custom plotting and Customising gratia plots; posterior simulation and the sampling migration guide; transformed covariates; spatial smooths; shape-constrained intervals; SCAM, glmmTMB and sdmTMB support.
- Coverage theory: Marra and Wood (2012, Scand J Stat 39:53-74); Wood (2013, Biometrika) on p-values for smooth components; Nychka (1988) for the original argument.

## Where to look for new work

- gratia changelog and issues: https://github.com/gavinsimpson/gratia; blog: https://fromthebottomoftheheap.net/; mgcv NEWS (`news(package = "mgcv")`).
- For scholarly literature on GAM interpretation, use the `openalex` skill rather than general web search.
