---
name: gam-mgcv
description: Fits and checks generalized additive models (GAMs) and generalized additive mixed models (GAMMs) in R with mgcv and related packages (gratia, gamm4, scam, DHARMa, brms). Covers choice of smooths and basis dimension k, REML, families, random-effect smooths and hierarchical GAMs, by-variables and interactions, autocorrelation, bam for large data, and diagnostics (gam.check, appraise, concurvity). Use when the user mentions GAM, GAMM, mgcv, gam(), bam(), s(), te(), ti(), smooths, splines, edf, or modelling non-linear effects. For plotting, interpreting or reporting a fitted GAM use gam-interpretation; for mixed models without smooth terms use mixed-models-glmm.
license: CC-BY-4.0
metadata:
  prompt_signals: '\bmgcv\b|\bgam\.check\b|\bbam\(|\bgratia\b'
  author: tsievert
  version: "1.0"
---

# GAMs and GAMMs with mgcv

Workflow and rules for additive models in R. Details live in `references/`; load only what the task needs. Items marked "reported" there are not reproduced: treat them as hypotheses.

## First steps

1. Check versions: `packageVersion("mgcv")`, `packageVersion("gratia")`. gratia's API changes between releases (list in [references/resources.md](references/resources.md)). If code from memory errors, read the current docs or NEWS instead of guessing.
2. Look at the data (response type, grouping, repeated measures, spatial or temporal order, sample size): these determine family, random effects and correlation handling.
3. For gratia, plotting, posterior simulation, difference smooths, derivatives or an unfamiliar modelling pattern, check Gavin Simpson's work (Resources).

## Default fitting recipe

```r
library(mgcv)
m <- gam(y ~ s(x1) + s(x2) + f,      # f: factor
         data = df, family = gaussian(), method = "REML")
```

- Always set `method = "REML"` (or `"fREML"` in `bam()`). The default GCV is more prone to undersmoothing.
- Choose the family deliberately: `poisson`, `nb()`, `binomial`, `Gamma(link = "log")`, `tw()`, `betar()`, `scat()`, `ocat()`, `ziP()`, location-scale (`gaulss()`, `gammals()`). Do not leave Gaussian by accident for counts, proportions or positive skewed data. Binomial with trials: `cbind(succ, fail)` or `weights`.
- Offsets: `offset(log(exposure))` in the formula for rates.
- Factors must be real `factor`s (not character) for `by =` and `bs = "re"`.
- Do not hand-tune `sp` or `fx = TRUE` unless there is a reason; let REML estimate smoothness.
- Consider `select = TRUE` (double-penalty shrinkage, can remove terms) when many candidate smooths exist. With `select = TRUE` a fixed `sp` inside `s()` needs one value per penalty, e.g. `s(x, sp = c(10, -1))` (`-1` = estimate). For cumulative or strongly autocorrelated outcomes, test `select` on a subset first ([references/workflow-and-long-fits.md](references/workflow-and-long-fits.md)).
- To test or extend an existing model, read formula, family and data from the saved model object or script (`formula(m)`, `family(m)`, `m$model`), never rebuild them from prose notes.
- For `bam()` fits the estimated dispersion is `m$sig2`; `m$scale` is a placeholder of 1 (reproduced; `summary(m)$scale` is right). Do not report `m$scale`.

## Basis dimension k

`k` is an upper bound on wiggliness, not the fitted complexity. Check with `gam.check(m)` or `mgcv::k.check(m)`: a low k-index with small p-value **and** edf close to `k'` suggests increasing k and refitting. A low k-index can also come from unmodelled structure, autocorrelation or the wrong family, so do not raise k blindly, and do not treat edf near `k'` as a problem when the k-index is fine. See `?choose.k`.

## Choosing smooths

| Situation | Term |
|---|---|
| Default univariate | `s(x)` (thin plate, `bs = "tp"`) |
| Cyclic variable (day of year, hour) | `s(x, bs = "cc")`, set `knots = list(x = c(lo, hi))` |
| Same-unit 2D (space) | `s(lon, lat)` isotropic, or `bs = "ds"`/`"gp"`/`"sos"` (sphere) |
| Different units / scales | `te(x, z)` or `ti(x, z)` |
| Main effects plus pure interaction | `s(x) + s(z) + ti(x, z)` |
| Smooth per factor level | `s(x, by = f)` plus `f` as parametric term |
| Random intercept | `s(g, bs = "re")` |
| Random slope | `s(g, x, bs = "re")` |
| Global smooth plus level deviations (sum to zero) | `s(x) + s(g, x, bs = "sz")`, see sz section |
| Group-specific smooths, shared wiggliness | `s(x, g, bs = "fs")` |
| Extrapolation matters | consider `bs = "bs"` (B-spline); see Simpson's extrapolation post |
| Monotone / convex shape | `scam` or `mgcv::scasm()` |

Details, families and pitfalls: [references/smooths-and-families.md](references/smooths-and-families.md).

## Sum-to-zero factor smooths (`bs = "sz"`)

`s(fac, x, bs = "sz")` fits level-specific deviations from a main smooth: `s(x) + s(fac, x, bs = "sz")`. It is new, sparsely documented and unevenly supported, so load [references/sz-smooths.md](references/sz-smooths.md) whenever a model uses it. Essentials:

- `fac` must be a real factor, goes before the covariate, and is not added as a parametric term.
- `k.check()` returns no k-index for the term: do not claim `k` was verified from it.
- The plotted term is a deviation from the main smooth; build level curves and contrasts from whole-model predictions.
- `gratia::difference_smooths()` errors on `sz` terms; `conditional_differences()` works. The `k` audit, 2 x 2 recipe, linear-combination helper and gratia issue search: [references/sz-k-and-contrasts.md](references/sz-k-and-contrasts.md).

## Beyond mgcv families: gamlss2 and inlaws

When no mgcv family (including `gaulss()`, `gammals()`, `gevlss()`, `ziplss()`) gives a parameter its own predictor, two non-CRAN packages exist, both needing the user's permission to install: `gamlss2` (`y ~ s(x) | s(x)`) and `inlaws` (experimental, largely untested). Syntax, gotchas, comparison: [references/gamlss-and-extra-families.md](references/gamlss-and-extra-families.md).

## Mixed models and hierarchical GAMs

Prefer random effects and factor smooths inside `gam()`/`bam()` with REML. Use `gamm4` (lme4 backend), `gamm()` (nlme; corAR1 and other correlation structures), `glmmTMB` or `brms` for correlated random slopes, specialised families or a full Bayesian fit. Before including both unit and session random terms, tabulate repeats and level co-occurrence per unit ([references/workflow-and-long-fits.md](references/workflow-and-long-fits.md)). HGAM model types (G, GS, GI, S, I) and the ordered-factor `by` pattern: [references/hgam-and-random-effects.md](references/hgam-and-random-effects.md).

## Dependence in the data

Plain `gam()` assumes independent residuals; with time series, spatial or repeated-measures data, autocorrelation makes intervals and p-values too optimistic and can distort wiggliness. Inspect with `acf()`, then use random effects, a smooth of time/space, `bam(rho = , AR.start = )` or `gamm(correlation = corAR1(...))`. Never claim significance without addressing known dependence.

## Diagnostics

- `gam.check(m)` / `gratia::appraise(m)`: QQ, residuals vs linear predictor, histogram, observed vs fitted (`appraise()` also covers glmmTMB, lme4 and `gamm4` fits; version-specific options: Resources).
- Quantile residuals for discrete families: `gratia::quantile_residuals()`, `gratia::rootogram()` (counts), `gratia::dharma_residuals()` or `DHARMa`. Passing residual checks does not validate the interpretation.
- Concurvity: `mgcv::concurvity(m, full = FALSE)` or `gratia::model_concurvity()`; high concurvity makes individual smooths unreliable, so say so.
- Compare models with `AIC()` and `anova(m1, m2, test = "F")` as approximate tools. REML scores are not comparable across different fixed terms; refit with `method = "ML"` or compare predictive performance.
- With dependent data (repeated animals), in-sample AIC can favour a term that does not help predict new units: use leave-whole-groups-out CV. After an mgcv or gratia upgrade, re-run a saved anchor script and record `packageVersion()` ([references/model-comparison.md](references/model-comparison.md)).
- `summary(m)` p-values for smooths are approximate and conditional on the smoothing parameters; report effect shapes with intervals rather than relying only on p-values.

## Interpretation and prediction

Plotting, partial effects, simultaneous intervals, group comparisons, derivatives, posterior simulation and result wording belong to `gam-interpretation` (it checks the gratia version first, so gratia function advice lives only there). Fitting-side basics:

- Smooths are centred: partial-effect plots show effects relative to the intercept, not the response scale.
- Whole-response predictions: `predict(m, newdata, type = "link", se.fit = TRUE)`, then back-transform with `family(m)$linkinv`, which gives valid intervals on the response scale.
- Exclude random effects from predictions with `exclude = "s(g)"` (and supply a dummy level); hold other covariates at typical values.
- Excluding random effects gives a typical-unit curve, not the group mean (under a log link they can differ several-fold). Ask early which the user wants and avoid bare "population-level"; explanation, wording and group-mean contrast recipes are in `gam-interpretation`.
- Do not extrapolate outside the data.

## Large data

`bam(..., method = "fREML", discrete = TRUE, nthreads = n)` for tens of thousands of rows or more. Use `gam()` for smaller data; `bam()` smoothing selection differs slightly. Under `discrete = TRUE`, `select = TRUE` and some families behave differently; check `?bam`. `method = "NCV"` notes and a clustered-sandwich recipe: [references/ncv-and-bam-notes.md](references/ncv-and-bam-notes.md). On clusters, set `nthreads` from the job allocation (`hpc-r-code`).

Before queueing several expensive fits, time one on a short row ladder and extrapolate (`fs` and large `sz` terms are slow in `gam()`; location-scale families are `gam()` only): [references/workflow-and-long-fits.md](references/workflow-and-long-fits.md).

## Reporting

For simulation checks of band or SE coverage (replicate counts, Monte Carlo SE, seeds, failed fits): [references/coverage-simulation.md](references/coverage-simulation.md).

State family and link, smoother types and k, estimation method, diagnostics checked (and remaining concerns), edf per smooth, and partial-effect plots with intervals. Be proportionate: a wiggly smooth with wide intervals is not evidence of a real feature, and unresolved issues (low k-index, concurvity, dependence) are reported, not hidden. For bootstrap simultaneous (max-t) bands state B and the critical-value rank, with B of at least 1,000 for a final value ([references/model-comparison.md](references/model-comparison.md)).

## Resources

Curated list, gratia version differences and Gavin Simpson's work: [references/resources.md](references/resources.md). First stops: https://gavinsimpson.github.io/gratia/ (docs and changelog), https://fromthebottomoftheheap.net/ (blog), and the mgcv help pages `?gam`, `?choose.k`, `?gam.check`, `?mgcv.FAQ`.

## Watch for bug candidates

Behaviour that deviates from the documentation (an argument silently ignored, an error on a documented model type, output contradicting the help page, a result changing with an unrelated setting): rule out misspecification, low `k`, concurvity and version differences first. If it still looks like a bug, say so and follow `upstream-bug-report` (minimal reproduction with `gamSim()` data; never file it yourself).

## Related skills

- `upstream-bug-report`: checking a suspected package bug against upstream issues and drafting a redacted report.
- `mixed-models-glmm`: linear or generalized mixed models without smooth terms (random intercepts and slopes, zero inflation, repeatability).
- `gam-interpretation`: plotting and cautiously interpreting a fitted GAM.
- `hpc-r-code`: running large `bam()` or many GAM fits on a cluster.

## Explain the reasoning (teaching rule)

Teach, don't replace the user's thinking: say briefly (a sentence or two) why things were or were not done, name the trade-off and which decision is the user's, and point to a reference for depth.

## Capture lessons (self-improvement rule)

Load the `skill-lessons` skill and append a generic, anonymised entry (no project data, IDs or paths) as soon as something unanticipated happens: an error or warning, advice or code that failed, a user correction, a version or API mismatch, missing guidance, or a recommendation that held up (`worked-well`). Also write one `use-case` entry per session. When unsure, record it with `generality: unsure`. Entries are hypotheses for `skill-feedback-triage`.
