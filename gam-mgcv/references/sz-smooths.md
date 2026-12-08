# Sum-to-zero factor smooths (`bs = "sz"`)

Newer mgcv basis (Simon Wood, with input from Matteo Fasiolo), still thinly documented. Sources: mgcv help pages `?factor.smooth` and `?smooth.construct.sz.smooth.spec`, gratia issue history, and code runs. Items marked "verified" were observed on synthetic data with mgcv 1.9-5 and gratia 0.12.1 (re-run 2026-12-08; earlier runs used 0.11.2.x); anything else is from the docs. Re-check edge cases against the installed versions. `k` checks, interaction designs, level differences and derivatives: [sz-k-and-contrasts.md](sz-k-and-contrasts.md).

## Contents
- What it does
- Syntax
- Smoothing parameters and `id`
- Rules and traps
- sz vs by, ordered-by, fs
- Checking and plotting
- Large data and other fitters
- Worked example

## What it does

`s(fac, x, bs = "sz")` makes one smooth of `x` per factor level, constrained so that the level smooths represent deviations from a main-effect smooth: for each spline coefficient the sum across levels is zero. This makes the model

$$g(\mu_i) = f(x_i) + f_{k(i)}(x_i)$$

identifiable, with `f` the global (reference) smooth and `f_k` the level-specific deviation. The help pages call this often more natural than the ordered-factor `by` construction.

Multiple factors are allowed; a smooth is produced for each combination of levels, excluding main effects and lower-order interactions. The smooth covariate can be 1D (documented plotting in mgcv is 1D only), and the basis is chosen with `xt = list(bs = "cr")` (default `"tp"`).

## Syntax

```r
# one factor: global smooth + level deviations
y ~ s(x) + s(fac, x, bs = "sz")

# one shared smoothing parameter for all level deviations
y ~ s(x) + s(fac, x, bs = "sz", id = 1)

# different underlying basis
y ~ s(x, bs = "cr") + s(fac, x, bs = "sz", xt = list(bs = "cr"), k = 8)

# two factors: main-effect deviations plus their interaction
y ~ s(x) + s(f1, x, bs = "sz") + s(f2, x, bs = "sz") + s(f1, f2, x, bs = "sz", id = 1)
```

- Put the factor(s) first, then the continuous covariate, as in the docs. `s(x, fac, bs = "sz")` also fits (near-identical smoothing parameters) and gratia accepts any order and several factors (issue #208), but stick to the documented order.
- Always include the global `s(x)`. Without it the level smooths contain no shared component and the sum-to-zero constraint forces a sum of deviations, not level curves.
- The `s(x)` main smooth needs a basis and `k` compatible with the deviation term; set `k` on both deliberately.
- A 2 x 2 design with an explicit interaction contrast: see the 2 x 2 recipe in `sz-k-and-contrasts.md`.

## Smoothing parameters and `id`

- Default: **one smoothing parameter per level smooth** (verified: a 3-level factor gave `s(fac,x2)1`, `s(fac,x2)2`, `s(fac,x2)3` in `m$sp`). As with a `by` smooth, each level gets its own wiggliness, so levels with little data can be poorly estimated and a level can be shrunk to nearly linear or flat independently.
- `id = 1` (any shared id) forces a single smoothing parameter across levels (verified: one entry `s(fac,x2)`). Prefer it when levels have comparable data and similar expected wiggliness, when there are many levels, or for hierarchical-style shrinkage of deviations. This is the `sz` analogue of `bs = "fs"`.
- Use the same `id` on several `sz` terms only if you want them to share one parameter; it is a modelling choice, not a default.

## Rules and traps

1. **Factor must be a `factor`, not character.** Verified: a character grouping variable fails with `'names' attribute [2] must be the same length as the vector [1]`, which does not mention factors. Convert with `factor()` first.
2. **Do not add the factor as a parametric main effect.** Per the help, the level smooths are not individually centred and already contain the factor main effects. Adding `fac` or its interactions makes the model rank deficient (the extra dummy terms are aliased). Group intercept differences are therefore part of the `sz` term, and `draw()` of the term shows deviations that include level means.
3. **Do not use `s(x, by = fac)` and an `sz` term for the same covariate and factor.**
4. **`k.check()`/`gam.check()` give no k-index for the sz term** (verified: `NA` for k-index and p-value; `k'` and edf are reported). Do not report a clean k-index for the term; judge `k` as in `sz-k-and-contrasts.md`.
5. **New levels in `predict()`:** an unseen factor level gives `NA` with a warning (verified: "factor levels ... not in original fit"). Unlike `bs = "re"`/`fs` with `exclude`, levels cannot be extrapolated.
6. **Interpretation:** the plotted `sz` term is the deviation from the main smooth, not a level-specific curve. The level curve is the intercept plus `s(x)` plus the level's deviation (plus other terms).
7. Sparse levels: a level with few observations across the range of `x` still gets a smooth, and with a separate smoothing parameter it can overfit. Use `id`, lower `k`, or `select = TRUE` / `xt = list(bs = "ts")` shrinkage (untested; check the fit).
8. With several factors, interpret main-effect deviations first, then interaction deviations. Check concurvity.
9. `gam.check()` residual panels work; the non-Gaussian caveats from the main skill still apply.
10. **Level order may change the fit (hypothesis, partly reproduced).** One project saw contrast curves move by up to about one null SD when only the factor level order changed (row order and `discrete = TRUE` did not matter). Re-runs on synthetic data (5 levels, 25 times x 12 reps, mgcv 1.9-5) gave a shift of 0.44 and 1.29 (outcome SD 0.5) in a first run on 2026-11-11, but two re-runs on 2026-12-08 gave none with `select = FALSE` (differences about 1e-14, `gam()` and `bam()`) and only about 0.02 (outcome SD 1.2) with `select = TRUE`. The cause is not established and the help page is silent. Fix and report a canonical level order, and refit with one other order as a cheap sensitivity check before interpreting level contrasts.

## sz vs by, ordered-by, fs

| Approach | Main smooth | Level terms | Smoothing parameters | Notes |
|---|---|---|---|---|
| `s(x, by = fac)` + `fac` | none | each level's full curve (centred) | one per level, or `id` | no shared component; needs parametric `fac` |
| `ofac + s(x) + s(x, by = ofac)` | reference level's curve | differences to reference level | per difference smooth | results depend on the reference level; reference has no deviation term |
| `s(x) + s(fac, x, bs = "sz")` | average across levels | deviations from average, sum to zero | per level, or `id` | no reference level to choose, but fitted curves may still depend on level order (trap 10) |
| `s(x) + s(x, fac, bs = "fs")` | shared | fully random curves, one smoothing parameter | one | the main effect is not forced to carry as much as possible (doc statement); `fs` is efficient with `gamm` |
| `t2(x, fac, bs = c("tp", "re"), full = TRUE)` | | | | mgcv docs say this is exactly equivalent to `fs`, but slower |

- Use `sz` when comparing all levels symmetrically and when the factor is fixed or has a moderate number of levels. Use `fs` for many levels treated as random draws, when one smoothing parameter is wanted by design (also `gamm`).
- With few levels, `sz` and an ordered-`by` model fit very similarly (a simulated check gave AICs within a few units, 2117 vs 2113). The choice is about interpretation.
- `sz` with `id` is closest to "global smooth plus group deviations that share wiggliness" (HGAM model GS in `hgam-and-random-effects.md`, which also lists `bs = "sz"` as an option for the group-level term).

## Checking and plotting

- `gratia::draw(m)` works for `sz` terms; level deviations overlay in one panel with a colour per level by default (`grouped = c("sz", "fs")`). Beyond about three levels the panel gets crowded (gratia issue #244); gratia 0.12 can separate `sz` curves with `grouped = FALSE` (changelog, not run here), and `show_ci` controls the ribbons. Facet by hand from `smooth_estimates()`:

```r
sm <- smooth_estimates(m, select = "s(fac,x2)") |> add_confint()
ggplot(sm, aes(x2, .estimate, ymin = .lower_ci, ymax = .upper_ci)) +
  geom_ribbon(alpha = 0.2) + geom_line() + facet_wrap(~ fac)
```

- `plot(m, pages = 1)` also works; `scheme = 1` gives black and white (1D smooths only).
- `appraise(m)` and `gam.check(m)` work for the model as a whole.
- Concurvity: `concurvity(m, full = FALSE)`; the main `s(x)` and the deviations can share structure when levels are similar.
- Level curves: use whole-model predictions, not the term alone (`data_slice()` plus `fitted_values()`, or `predict(..., se.fit = TRUE)` back-transformed on the link scale), holding other covariates at typical values and excluding random effects as needed. Pairwise level differences: `sz-k-and-contrasts.md`.

## Large data and other fitters

- `bam(..., method = "fREML", discrete = TRUE)` handles `sz` (the mgcv help example uses 25 levels). Verified: a 3-level fit had a deviance equal to the `gam()` fit to 5 digits.
- `gamm()`/`gamm4()`: not tested. The mgcv docs recommend `bs = "fs"` for `gamm` efficiency (nested estimation in `lme`).
- `glmmTMB` and `brms`: not tested with `sz`; assume unsupported until checked in the package docs.

## Worked example

```r
library(mgcv); library(gratia)
dat <- gamSim(4, n = 500, verbose = FALSE)         # factor `fac` with 3 levels, covariates x0, x2
m <- gam(y ~ s(x2) + s(fac, x2, bs = "sz") + s(x0), data = dat, method = "REML")
m$sp                                               # one smoothing parameter per level
m_id <- update(m, . ~ s(x2) + s(fac, x2, bs = "sz", id = 1) + s(x0))
AIC(m, m_id)                                       # shared vs separate wiggliness
draw(m); appraise(m)
k.check(m)                                         # NA k-index for the sz term
```

State in reports: the basis (`sz`), whether `id` was used, `k` for both `s(x)` and the deviation term, that deviation smooths sum to zero across levels, the level order used, and that level comparisons are of whole curves.
