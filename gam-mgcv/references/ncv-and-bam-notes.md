# bam() with method = "NCV": notes for fitting, resampling and review

Tested with mgcv 1.9-4 on Windows (synthetic Gaussian data, n = 4000, two smooths and one `bs = "re"` term); the checks marked "re-run 2026-12-08" were repeated on mgcv 1.9-5. Items marked "reported" come from a real project and were not reproduced here.

## Contents
- What to know before using it
- Resampling or bootstrapping at fixed smoothing parameters
- Re-labelling (sign-flip, permutation) inference
- NCV failures and memory
- Cluster-robust SEs
- Checking that select = TRUE penalised a term out

## What to know before using it

- `bam(method = "NCV")` needs `discrete = TRUE`; without it mgcv warns "NCV only available with discrete=TRUE - resetting" (seen in 1.9-4; re-run 2026-12-08 on 1.9-5) and continues, so read the warning rather than the call.
- Cost grows with the number of smoothing parameters, `nei` (neighbourhood definition) and sample size. Fewer smoothing parameters (for example `id =` in `sz` terms so factor levels share one) reduces it.
- Compare models by the fitting criterion stored in the object, or by a blocked cross-validation you run yourself, not by `AIC()` of NCV fits without thinking about what was optimised. When comparing, keep `nei` and any `sample` subset identical across the models.
- `select = TRUE` with `discrete = TRUE` is documented only in general terms in `?bam`; verify the effect on the fitted object instead of assuming it (last section).

## Resampling or bootstrapping at fixed smoothing parameters

Keeping `method = "NCV"` with `sp = <fitted sp>` skips the sp search but still pays NCV overhead and returns an empty `$sp`. Measured: 0.86 s versus 0.05 s for the fREML refit (re-run 2026-12-08: 0.81 s for the NCV refit). For a bootstrap or any refit that only needs coefficients at fixed smoothing parameters, switch method:

```r
m_ncv <- bam(f, data = d, method = "NCV")
m_fix <- bam(f, data = d, method = "fREML", discrete = TRUE, sp = m_ncv$sp)
max(abs(coef(m_ncv) - coef(m_fix)))   # 0 in the test (re-run 2026-12-08); NCV only chooses sp
```

Say in the write-up that smoothing parameters were held at the original fit, so the intervals do not include sp uncertainty.

When checking a new bootstrap or refit against an earlier one for an outcome that starts at zero (a cumulative curve), do not read the maximum relative difference: it is set by the near-zero early cells (one report: max 54 percent, median 0.2 percent, largest absolute difference a few seconds on curves near 1,000 s). Report absolute differences scaled by the outcome range or the bootstrap SD, with quantiles (median, 99th percentile, max). One report, arithmetic argument, not run on data here.

## Re-labelling (sign-flip, permutation) inference

One project, a design note rather than a simulation of the size of the error (mgcv 1.9-5, all refits converged). Repeat the whole pipeline inside each re-labelling: recompute every covariate derived from the labels (for example a unit baseline averaged over sessions of one treatment label), its centring across units, and any other label-dependent summary, then refit. A covariate computed once from the true labels makes the re-labelling distribution invalid. Add a test that the covariate changes under a flip and stays centred.

With few units the permutation null is coarse: p moves in steps of 1/n_null (floor 2/n_null in one design). Report the step size, and do not read a change such as 0.20 to 0.31 after a preprocessing tweak (a thinner time grid) as a real shift when estimates and curves barely changed (one report, 8 units, 70 splits).

## NCV failures and memory

- mgcv 1.9-5's ChangeLog lists several NCV fixes. Re-run 2026-11-04 on 1.9-5: 0 of 30 small fits failed (n = 100, three smooths, `gamSim(1)`). The design differs from the report below, so a fix is plausible but unproven; still count failures.
- (1.9-4 report) On small synthetic data about a quarter of NCV fits (20 of 70, same design, different seeds) stopped with "infinite or missing values in 'x'" from `eigen(NCV2, ...)`. In a simulation study, count and report the failed fits; analysing only the successful ones can select easy data sets.
- Several parallel local workers (four, with two threads each on a 16-thread machine) gave `R_Calloc` allocation errors in about 10 percent of fits; the same seeds succeeded when retried with less contention. Budget memory per worker, retry allocation errors once, and keep the error text per seed.

Counting failures in a coverage simulation: [coverage-simulation.md](coverage-simulation.md).

## Cluster-robust SEs

`sandwich::bread()` on a `bam`/`gam` returns the penalised bread (`n * Vp / scale`) while `estfun()` is unpenalised, so `vcovCL()` is conditional on the smoothing parameters (reported, not reproduced). The hand-built clustered sandwich (verified, re-run 2026-12-08 on `Gamma(log)` `bam(discrete = TRUE)`: difference to `vcov(m, sandwich = TRUE)` was 0 with one cluster per row), its caveats and the coverage numbers are in [coverage-simulation.md](coverage-simulation.md).

## Checking that select = TRUE penalised a term out

```r
m$call$select; m$call$discrete                              # what was actually requested
sapply(m$smooth, function(s) s$null.space.dim)               # 0 means the null space has its own penalty
data.frame(term = vapply(m$smooth, `[[`, "", "label"), edf = summary(m)$s.table[, "edf"])
lapply(m$smooth, function(s) m$sp[s$first.sp:s$last.sp])     # all sps huge (for example > 1e7): fully shrunk
```

Reproduced 2026-11-06 (synthetic `bam(select = TRUE)`, three smooths, one real): the two noise terms had edf about 1e-5 and all smoothing parameters above 1e6 (up to 2.6e8), while the real term kept an sp of 0.23 on its wiggly penalty. A re-run on 2026-12-08 (n = 4000, `discrete = TRUE`, two pure-noise smooths) shrank the noise terms less fully: edf 0.30 and 0.74, smoothing parameters from 1.4e3 to 4.8e6, `summary()` p-values 0.23 and 0.049. So edf below 1 or a p-value above 0.05 does not mean the term is gone; look at every smoothing parameter before saying "shrunk to near zero", and do not report p-values for such terms. A report of exactly 0 p-values for edf-near-zero terms was not reproduced.
