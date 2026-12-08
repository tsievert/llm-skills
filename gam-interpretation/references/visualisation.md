# Visualizing GAMs

## Contents
- Quick start
- Partial effects with partial residuals
- Custom ggplot2 plots
- Predictions on the response scale
- Interactions and surfaces
- Factor smooths and groups
- Group differences
- Models with several distribution parameters, and glmmTMB fits
- Rate of change
- Posterior draws
- Theming gratia plots (current API)
- Common pitfalls

Tested on gratia 0.12.1 (mgcv 1.9-5); "changelog" marks statements that were read but not run. Check function availability first (SKILL.md step 0); the status table and the table of simulation-count argument names are in [recent-developments.md](recent-developments.md). What the intervals mean, and the rules for comparisons and derivatives, are in [uncertainty-and-inference.md](uncertainty-and-inference.md); this file is recipes.

## Quick start

```r
library(mgcv); library(gratia); library(ggplot2)
m <- gam(y ~ s(x0) + s(x1) + s(x2) + s(x3), data = df, method = "REML")
draw(m)                       # partial effects with intervals
draw(m, residuals = TRUE)     # add partial residuals
appraise(m)                   # diagnostics, not interpretation
```

`draw(m)` returns a patchwork object. Since gratia 0.12 parametric terms are drawn alongside smooths by default (`parametric = NULL`; a model with `Type + Treatment` and two smooths returned 5 panels, 3 with `parametric = FALSE`) and their intervals include intercept uncertainty (`overall_uncertainty = FALSE` for term-only intervals). Count panels before assuming a layout, and say in the caption that parametric panels are on the link scale. For several panels use `ncol`, `select`, and `p & theme_bw()` (`&`, not `+`, so the theme reaches every panel). `draw(m, wrap = FALSE)` returns a list of plots.

## Partial effects with partial residuals

- Partial residuals show how well the term summarizes the data and where data exist. Prefer `draw(m, residuals = TRUE)` for exploratory and diagnostic figures. They can be noisy for non-Gaussian families; the point cloud shows scatter, not uncertainty.
- `draw()` includes a rug by default; add one when residuals would clutter.

## Custom ggplot2 plots

```r
sm <- smooth_estimates(m, select = "s(x2)") |>
  add_confint()
ggplot(sm, aes(x2, .estimate)) +
  geom_ribbon(aes(ymin = .lower_ci, ymax = .upper_ci), alpha = 0.2) +
  geom_line() +
  geom_rug(data = df, aes(x = x2, y = NULL), sides = "b", alpha = 0.3) +
  labs(x = "x2", y = "Partial effect (link scale)")
```

Add partial residuals with `add_partial_residuals(df, m, select = "s(x2)")`. For transformed covariates (for example `s(log(x))`) use `smooth_estimates(m, back_transform = TRUE)`: the grid is then even in the raw covariate and a `.gratia_raw_x` column is added. `draw()`, `assemble()` and `parametric_effects()` take the same argument; without it parametric plots use the covariate as evaluated in the model. If gratia cannot find the data for a transformed term, pass `envir = environment()`.

Simultaneous band: `confint(m, parm = "s(x2)", type = "simultaneous", shift = TRUE, nsim = 5000)` returns `.lower_ci`, `.upper_ci` and `.crit`; `shift = TRUE` adds the model constant so the band sits on the level of the linear predictor. `draw()` and `smooth_estimates()` also take `interval = "simultaneous"` (with `n_sim`, `seed`), so a custom plot is not needed just for the band. `simultaneous_method = "tube"` ran for `tp` and `cr` smooths and returned `.crit` (3.10 and 3.09 on one simulated model). Report the method, the number of simulations and the seed.

## Predictions on the response scale

```r
grid <- data_slice(m, x2 = evenly(x2, n = 100))      # other covariates at typical values
fv <- fitted_values(m, data = grid, interval = "simultaneous", n_sim = 2000, seed = 11)
ggplot(fv, aes(x2, .fitted)) +
  geom_ribbon(aes(ymin = .lower_ci, ymax = .upper_ci), alpha = 0.2) +
  geom_line() + labs(y = "Expected response")
```

- `fitted_values()` and `fitted_samples()` return every distribution parameter represented by a predictor by default (a `.parameter` column); add `quantity = "expectation"` for the expected response. Here the count argument is `n_sim`; `n_draws` is silently ignored.
- Say which covariates are held fixed and at what values; the intervals are for the expected response, not for new observations.
- Random effects: `exclude = "s(g)"` plus a level in `data_slice()` gives the typical group; for a new group or a group average over random effects use `marginalise = TRUE` or `random_effect_samples()`. Which one is shown must be stated: [uncertainty-and-inference.md](uncertainty-and-inference.md).
- `conditional_values()` (gratia >= 0.10.0) conditions on chosen covariates.
- Restrict to supported combinations, e.g. `data_slice(m, x = evenly(x, 50), .by = group)`; this limits each covariate's marginal range, not the joint support.
- Overlay observed data or binned means only if clearly distinguished from the fit.

## Interactions and surfaces

- `draw()` shows 2D smooths as contour or raster surfaces (default `n_2d = 50`); more numeric dimensions become conditioning slices, factors become facets. `n_3d` and `n_4d` limit the number of slices (and, per gratia, restrict factor levels to the first levels in fitted order).
- Use the diverging partial-effect palette centred at zero.
- Mask regions far from data with `too_far`-style masks; the `dist` argument of `draw()` hides poorly supported areas after scaling axes to the unit square. Support is pooled across facets, so a visible region can lie outside one group's data.
- `surface = "tile"` draws vector rectangles (useful for PDF export); `surface = "3d"` needs the optional `ggcube` and `sf` packages (both; the error names one at a time) and `ci_3d = TRUE` adds interval surfaces. Tile and 3D ran; the 3D images were not inspected, so check them before use. Rotating a 3D surface is a poor way to compare heights; prefer contours or slices for reporting.
- Two numeric covariates in one `conditional_values()` condition, for example `condition = list(c("x0", "x1"))`, give a prediction surface (50 x 50 grid); `conditional_differences()` gives difference surfaces the same way.
- Cyclic smooths: `cyclic = "polar"` ran on a `cc` smooth and a factor-by one (the viewed plot put 0 at the top with the rug outside the ring). Radial distance is the partial effect, which can be negative, so the ring's size is not an effect size, and an arbitrary cycle boundary can mislead. Keep a Cartesian version beside it; `polar_args` adjusts display.
- For `te()`/`ti()`, plot main effects and the interaction separately; the interaction alone is not the response.
- Spatial smooths: choose by geometry (MRF for areal data, soap film for bounded domains, `sos` for global data); penalty plots show basis coefficients, not areas. MRF intervals assume independent errors; inspect residual spatial patterns.

## Factor smooths and groups

- `grouped` names which of `"factor-by"`, `"sz"`, `"fs"` curves are overlaid (default `c("sz", "fs")`); `show_ci` chooses which show ribbons (default `c("factor-by", "sz")`). `grouped_by` is deprecated and warns. `grouped = FALSE` separates every factor-related curve.
- With many levels overlaid curves become unreadable (gratia issue #244). If still crowded, facet by level with `smooth_estimates()` output; `draw_label_control()` wraps long legend and axis labels.
- For `sz` terms the plotted curves are deviations from the main smooth; level curves need whole-model predictions (see `gam-mgcv/references/sz-smooths.md`).
- Random-effect smooths: `re_levels` selects which levels to draw; it does not refit or remove the term from predictions.

## Group differences

Rules (contrast, not band overlap; whole response vs shape) are in [uncertainty-and-inference.md](uncertainty-and-inference.md).

- Whole-response contrasts: `conditional_differences()`. It needs both `by` (the factor) and `condition` (the covariate); `draw()` on the result shows differences with a zero line, faceted by comparison. It also works on `sz` models.

```r
cd <- conditional_differences(m, by = "Treatment", condition = c("conc", "Type"),
  exclude = "s(Plant)", scale = "response", uncertainty = "delta",
  interval = "simultaneous", simultaneous_scope = "contrast",
  n_vals = 60, n_sim = 2000, seed = 2026)
draw(cd)
```

- Accumulated local effects: `a <- ale(m, focal = "x1"); draw(a)`, with `interval = "simultaneous"` and `scale = "response"` available. ALE combines all terms involving the covariate and averages over the reference data, a different quantity from a partial effect or conditional prediction, so label it "ALE".
- Shape only: `difference_smooths(m, select = "s(x)", interval = "simultaneous")` for factor-by smooths; it still errors on `sz`. It ran on the `CO2` factor-by model whose levels have different `conc` grids. `order = 1` returns differences of derivatives (ran; interpretation not checked).
- The same smooth in two models: `compare_smooths(m1, m2, select = "s(x)")` and `draw(..., show = "difference", pair = ...)` (0.12; drawing not run). The band includes model-selection effects and is not a test.
- Rejoining covariates after `response_derivatives()`: with `uncertainty = "simulation"` a covariate that enters only through `sz` smooths is dropped from the output, while `delta` keeps it, so a `left_join()` on `.row` gives `.x`/`.y` columns under one method and none under the other. Restore only the missing columns from the input data by `.row` (for example `nd[x$.row, setdiff(names(nd), names(x)), drop = FALSE]`). Reported, not re-run.

## Models with several distribution parameters, and glmmTMB fits

- `fitted_moments()` and `conditional_moments()` (0.12) return response mean, variance and coefficient of variation (also SD, skewness, kurtosis where they exist) in long format with delta-method intervals. Use them when the question is about the response distribution, not a single smooth. `nuisance = "fixed"` conditions on fitted dispersion and global parameters, which understates uncertainty.
- `fitted_samples()` for `gaulss()` returns `mean` and `sd`; `quantity = "expectation"` gives one expectation series.
- glmmTMB fits: `draw()` returned smooth panels, a Gaussian QQ panel per random intercept and a pointrange for factor terms; `assemble()` returns a named list; Poisson and zero-inflation smooths also drew. `ranef_lines = TRUE` replaces the QQ panel of a `(1 + x | g)` pair by lines (ran; not inspected). Intervals use the TMB joint covariance (`?'glmmTMB-methods'`). `gratia::fixed_effects()` does not work for glmmTMB: use `glmmTMB::fixef()`.

## Rate of change

```r
d <- derivatives(m, select = "s(x2)", data = grid)       # smooth derivative (link scale)
rd <- response_derivatives(m, focal = "x2", data = grid, type = "central",
                           n_sim = 2000, seed = 5)        # response-scale derivative
draw(d)
```

State the scale and that intervals are pointwise unless noted (see the derivative rules in `uncertainty-and-inference.md`). Since 0.12 the finite-difference step is automatic and `derivative_samples()` uses a 200-point grid by default (`n_grid = 100` for the old resolution), so results can differ slightly from older runs. `response_derivatives()` takes `uncertainty = "delta"` or simulation (`n_sim`). Plot with a zero line; do not colour regions "significant increase/decrease" without the pointwise caveat.

## Posterior draws

`smooth_samples()` and `draw()` on the result show plausible curves; a spaghetti plot conveys shape uncertainty better than a band alone. Use `fitted_samples(quantity = "expectation")` for expected responses and `posterior_samples()` for prediction intervals. Compute derived quantities (peak, threshold, area) per draw. Fix a `seed`, report the number of draws and check stability with more. Since 0.12 `posterior_samples()` uses separate random-number streams for coefficient and response draws, so seeded results from older versions will not reproduce. `smooth_samples()` on a poorly conditioned `sz` model printed a one-time "Cholesky decomposition failed; using mgcv::rmvn()" warning (draws were returned). `as_mcmc_draws()` and `sampling_diagnostics()` serve multi-chain MH draws (changelog, not run).

## Theming gratia plots (current API)

gratia 0.12 deprecates the colour, alpha and linewidth arguments of `draw()` (`smooth_col`, `ci_col`, `ci_alpha`, ...) in favour of ggplot2 theme settings; explicit old arguments still work as fixed overrides (see the "Customising gratia plots" article and `?gratia_theme_get`). It needs ggplot2 >= 4.0.3 and patchwork >= 1.3.2; `element_geom()` comes from ggplot2:

```r
p <- draw(m)
p & theme(
  geom.gratia.smooth = element_geom(colour = "navy", linewidth = 0.8),
  geom.gratia.interval = element_geom(fill = "navy"),
  gratia.alpha.interval = 0.15
)
old <- gratia_theme_set(theme(gratia.alpha.interval = 0.1))   # package-wide; restore with gratia_theme_set(old)
```

Palettes: `gratia_palette("tol_banded_16")` with `theme(palette.colour.discrete = ..., palette.fill.discrete = ...)`. Verified on 0.12.1: the `&` + `theme()` call and `gratia_theme_set()` work (the first `gratia_theme_set()` call returned `NULL`, meaning no previous theme was set) and `smooth_col` warns ("deprecated as of gratia 0.11.3"). On an older gratia these `theme()` elements may not exist; check `?gratia_theme_get`.

## Common pitfalls

Reading a centred smooth as the expected response, plotting without data support, or using pointwise bands for whole-curve claims are covered by the interpretation rules in SKILL.md. Plot-specific ones:

- Plotting predictions across the full covariate range for every group when some groups have narrower ranges.
- Back-transforming a link-scale curve and presenting it as an "effect" without stating the baseline.
- Colour scales not centred at zero for partial-effect surfaces.
- Identical y-axis ranges hiding or exaggerating effect sizes; state the scale.
- Using `+ theme_x()` on a `draw()` patchwork (applies to the last panel only); use `&`.
- Re-running an old script after upgrading to 0.12 without checking panel count, parametric-term intervals and deprecated arguments; layout and intervals change without an error.
- Trusting that an argument took effect because the call ran: some functions silently ignore a renamed argument (table in `recent-developments.md`).
