# `sz` terms: judging k, interactions, and level differences

Companion to [sz-smooths.md](sz-smooths.md) (basics, traps, plotting). Items marked "verified" were run on synthetic data (mgcv 1.9-5, gratia 0.12.1 on 2026-12-08, earlier runs on gratia 0.11.2.x). Items marked "one project" come from a single analysis and were not reproduced: treat them as hypotheses.

## Contents
- 2 x 2 design with an explicit interaction term
- Judging k when `k.check()` has no k-index
- Interactions and groupings (one project)
- Differences between levels
- Derivatives and posterior samples
- gratia issues to search

## 2 x 2 design with an explicit interaction term

One report (user-corrected twice; checked on synthetic data, mgcv 1.9-5): `y ~ s(x) + s(f1, x, bs = "sz") + s(f2, x, bs = "sz") + s(x, by = ix)` with `ix` a numeric +1/-1 interaction contrast (the product of the two +/-1 codings; it must also be in `newdata`). The numeric `by` smooth is not centred, so it also carries the level shift. It spans the same space as one `sz` term over the combined 4-level cell factor (same coefficient count, predictions agreed to about 0.01, penalties differ), but makes the interaction a single term that can be shrunk or dropped as the omnibus null.

## Judging k when `k.check()` has no k-index

`k.check()` gives no k-index for the `sz` term (verified), so:

1. Tabulate edf against `k'` for every smooth (`k.check()` result, or `m$smooth` and `m$edf`) and say that no k-index exists for `sz` terms. edf of a `k = 3` term is all-or-nothing, so it is not evidence either way.
2. Refit with the global `k` and the `sz` `k` doubled. This follows the help pages: `?k.check` calls doubling a suspect `k` and refitting sensible (a substantial edf increase means something was missed), and `?choose.k` says that if nothing statistically important changes, `k` was large enough, with the change in the smoothness-selection score and in edf as the numerical measures. Add the change in fREML score and edf per term, and compare whole-curve predictions or contrasts in units of a unit-level bootstrap SD (one project saw at most 0.14 SD; the SD scale is that project's addition, no threshold is recommended).
3. Saturation check: if the global smooth's edf climbs toward the new ceiling when its `k` is raised (synthetic check: edf 6.7 of `k'` 7 rose to 9.9 at `k = 16`), `k` was limiting. Under strong residual dependence the global smooth's k-index is unreliable too (do not raise `k` to chase it).
4. Split-half stability (one project): contrasts between two disjoint halves of the units (for example animals) changed sign at a small `k` and agreed at larger `k`. Raise `k` until the halves agree and watch the fitting cost; agreement is not proof that `k` is adequate.
5. A stable contrast is not proof that `k` is adequate. For models above 5,000 rows `k.check()` tests a random subsample of 5,000 (`subsample`), and its p-values vary between replicates by design, so read k-index and edf rather than the p-value alone (`?k.check`).

## Interactions and groupings (one project)

- edf of an interaction `sz` term is not a test of the interaction. Compare drop-one-term refits (fREML score, fitted group means, contrasts) and use targeted contrasts with a bootstrap by unit.
- A fixed-smoothing-parameter bootstrap SD is a lower bound on the uncertainty. The difference between two halves has SD about twice the full-data SD, so compare `|half1 - half2| / (2 x bootstrap SD)`.
- Before collapsing factor levels, tabulate the cross of the grouping, the raw factor and the subject covariates. A coarse grouping can average away the relation of interest (for example same-type versus other-type stimuli defined by a subject covariate).
- A covariate that varies only between units (such as strain) next to a unit-level factor smooth is weakly identified; its contrasts can move across prediction grids and penalty settings (size not reproduced). Check across settings and with a unit-level bootstrap, and check edf per term: a term shrunk out has edf near 0 and very large smoothing parameters, so a "small sp" flag will not catch it.

## Differences between levels

- `gratia::difference_smooths()` **fails on an `sz` term** (`subscript out of bounds`; verified in gratia 0.11.2.10, 0.11.2-64, 0.11.2.73 and the CRAN 0.12.1, re-run 2026-12-08); its documentation describes factor-`by` smooths only.
- `gratia::conditional_differences()` (whole-model contrasts; absent in 0.11.2.10, present from 0.11.2-64 on) **works on `sz` models**; `by` and `condition` are both required: `conditional_differences(m, by = "fac", condition = "x2")` returned all pairwise contrasts (verified again on 0.12.1). On the link scale with `uncertainty = "delta"` its estimates and standard errors matched the linear-combination helper below to about 1e-15 on one simulated model. Check availability with `exists("conditional_differences", asNamespace("gratia"))`.

For `sz`, the level-a minus level-b difference equals the difference of the two deviation smooths (the main smooth cancels). This helper computes it with pointwise and simultaneous intervals (reproduces differences of `smooth_estimates()` to machine precision):

```r
sz_difference <- function(model, newdata1, newdata2, term, n_sim = 10000, level = 0.95) {
  sm <- Filter(function(s) s$label == term, model$smooth)[[1]]
  cols <- sm$first.para:sm$last.para
  D <- (predict(model, newdata1, type = "lpmatrix") -
          predict(model, newdata2, type = "lpmatrix"))[, cols, drop = FALSE]
  V <- vcov(model, unconditional = TRUE)[cols, cols]
  est <- drop(D %*% coef(model)[cols])
  se <- sqrt(rowSums((D %*% V) * D))
  sims <- mgcv::rmvn(n_sim, rep(0, length(cols)), V)
  crit <- quantile(apply(abs(sims %*% t(D)) / rep(se, each = n_sim), 1, max), level)
  cbind(newdata1, diff = est, se = se,
        lower = est - crit * se, upper = est + crit * se)   # simultaneous band
}

grid <- data_slice(m, x2 = evenly(x2, 100))
nd1 <- transform(grid, fac = factor("1", levels = levels(dat$fac)))
nd2 <- transform(grid, fac = factor("2", levels = levels(dat$fac)))
sz_difference(m, nd1, nd2, "s(fac,x2)")
```

This compares the smooth-shape part only. If other terms also differ by level (for example interactions of the factor with other smooths), include those columns (drop the `cols` restriction) to get the whole-model difference. Use `set.seed()` first for reproducible bands. For the difference in expected response, compute on the link scale and transform, or use `conditional_differences()`.

## Derivatives and posterior samples

- `gratia::derivatives(m, select = "s(fac,x2)")` returned a tibble (verified on 0.11.2.10, 0.11.2.73 and 0.12.1; default grid 200 points). Issue #362 reported failures on `s(Year, Site, bs = "sz")` (closed); re-check multi-factor terms on your version.
- `gratia::smooth_samples(m, select = "s(fac,x2)", n_draws = ..., seed = ...)` ran (verified; the old `n` argument errors with a migration message; in 0.12.1 one call printed a "Cholesky decomposition failed; using mgcv::rmvn()" warning and still returned draws).

## gratia issues to search

`sz` support issues (#202, #208, #244, #249, #356, #362) were closed when last checked (October 2026). Search for newer ones before asserting a limitation: https://github.com/gavinsimpson/gratia/issues?q=sz, or `gh search issues "sz" --repo gavinsimpson/gratia`. The gratia prediction-comparison article, the `difference_smooths()` reference page and the course README did not mention `sz` when checked; Gavin Simpson's course repos (`physalia-gam-course`, `au-viborg-gam-course`) may have worked examples.
