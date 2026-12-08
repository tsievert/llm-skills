# Beyond mgcv families: gamlss2 and inlaws

Load this when the response distribution needs covariate-dependent scale or shape that mgcv's own families do not offer (for example a negative binomial with seasonal dispersion), or a family mgcv lacks (ordered beta, zero-inflated negative binomial, Conway-Maxwell-Poisson, generalized Pareto). Check mgcv's own list first (`?family.mgcv`: `gaulss()`, `gammals()`, `gumbls()`, `gevlss()`, `shash()`, `ziplss()`, `twlss()`, ...).

## mgcv's own general families: twlss, scasm and costs (gam() only)

Triaged 2026-11-01 from reports in one project (mgcv 1.9-4); items marked "reproduced" were re-run on synthetic data, the rest are reported only.

- **`twlss()` takes three formulas**, `gam(list(mean, ~ ..., ~ ...), family = twlss(), method = "REML")`; two give "incorrect number of linear predictors". **The order in 1.9-4 is mean, power, log scale** (reproduced: logLik matched `sum(ldTweedie(y, mu, theta = eta[,2], rho = eta[,3], a = 1.01, b = 1.99))` only with column 2 as power on the logit scale and column 3 as log scale). Two sessions initially read the roles the other way round and mislabelled results, so before interpreting a location-scale fit, check each predictor's role against `logLik(m)` computed from the family's density (`ldTweedie` for twlss), and do not trust the help-page order without that check. `predict(m, type = "link")` columns follow the same order.
- **Convergence** of general families (EFS) is not in `m$converged` (NULL for some, `TRUE` in the reproduction). Read `m$outer.info$conv`, `$iter` and `$score.hist`; there is no gradient. A non-monotone score history means non-convergence even if `conv` says "full convergence", and a `maxit`-limited fit only reports convergence relative to the cap.
- **Cost.** Design-dependent. A small synthetic check (2026-11-06; twlss, `fs` in the mean with 20 levels, `k = 6`, 500 to 2,000 rows, mgcv 1.9-5) took 0.3 to 0.7 s, so an earlier report of time growing like rows^2.1 and of over an hour at `k = 10` in scale smooths (one project, many more levels) was not reproduced; treat it as a reason to time one fit, not as a law. Reported only: a random effect with hundreds of levels in the scale predictor oscillated and did not converge, while the same effect in an animal-level (160 levels) scale term did. Prefer coarser groupings in the scale. `k` can bind for scale and power smooths (edf near k-1), so check them too. Probe scale models with a lean mean model and a row ladder (see the large-data section of `SKILL.md`).
- **Held-out density** with random terms excluded can be meaningless (log densities near -1e7) when the dispersion was fitted conditional on those random terms; prefer in-sample REML/AIC plus residual-variance diagnostics there.
- **`scasm()`** (shape constraints): `gam`-style EFS only, no `bam()`. Reproduced: `bs = "sz"` terms fail with "non-numeric matrix extent". Reported in 1.9-4: `bs = "sc"` needs k of about 5 or more (k = 3 and 4 failed); re-run on 1.9-5 (2026-11-04, `xt = "m+"`, one simulated data set): k = 3 still fails ("'from' must be a finite number"), k = 4, 5, 6 fit, and `bs = "sz"` still fails. Other reports: by-factor `sc` smooths plus `fs` terms did not finish in 900 s, and there is no usable converged flag. Test tiny and guarded, and use by-factor unconstrained smooths as the fallback.

Both packages below are **not on CRAN** (checked 2026-10-28; not re-run since). Installing them needs the user's explicit permission (project rule for non-CRAN sources). Tested 2026-10-28 with R 4.6.0, mgcv 1.9.4, gratia 0.11.2.64, gamlss2 0.1-0, topmodels 0.3-0, inlaws 0.0.0.9000. Research notes: `research/gam-distributional-and-extra-families-ledger.md` in the llm-skills repo.

## gamlss2 (GAMLSS, authors Stasinopoulos, Rigby, Zeileis, Umlauf and others)

Fresh reimplementation of the `gamlss` framework: every parameter of the response distribution gets its own additive predictor, mgcv smooth terms (`s(x, bs = "cc")`, ...) work directly, and families come from `gamlss.dist`. Documentation: https://gamlss-dev.github.io/gamlss2/ . Background: Merder, Rigby, Stasinopoulos et al. (2026), Nat Rev Methods Primers 6:49 (only the abstract has been read, not the guidelines).

```r
install.packages(c("gamlss2", "gamlss.dist"),
                 repos = c("https://gamlss-dev.R-universe.dev", "https://cloud.R-project.org"))
install.packages("topmodels", repos = c("https://zeileis.R-universe.dev", "https://cloud.R-project.org"))
install.packages("gamlss")   # CRAN; gamlss2 0.1-0 failed at fit time without it

library(gamlss2)
m <- gamlss2(bikes ~ s(yday, bs = "cc", k = 20) | .,   # mu | sigma; "." reuses the mu predictor
             data = d, family = NBI, trace = FALSE)
predict(m, newdata = nd, type = "parameter")             # data frame of mu, sigma (NBI: sigma = 1/theta of mgcv nb())
predict(m, newdata = nd)                                 # distributions3 object: cdf(), quantile(), ...
```

- Formula: right-hand sides separated by `|` map to family parameters in displayed order. `y ~ x` gives `mu` a predictor and the rest intercepts; `y ~ x | z`; `y ~ x | .`.
- `predict()`: pass `newdata =` by name. `predict(m, nd)` fails with `invalid subscript type 'list'`.
- Diagnostics: normalized randomized quantile residuals (`set.seed()` first for discrete responses), `plot(m, which = "resid")`, and from topmodels `rootogram()`, `pithist()`, `qqrplot()`, `wormplot()`, `procast()`, `proscore()` (smaller is better; compare within a score). Loading gratia after topmodels masks `rootogram`; call `topmodels::rootogram()`.
- The authors' own cautions, worth repeating when reporting: these diagnostics are in-sample and do not show out-of-sample or subgroup calibration; central response quantile bands describe response variation, not uncertainty of the mean; do not exponentiate a fitted log-mean to get the mean (quantiles do transform); training scores favour flexible models, so score held-out data (time-ordered for forecasting).
- Bayesian version: `bamlss2()` and `mcmc()`; credible intervals from `predict()` are pointwise and not prediction intervals; check trace and autocorrelation plots.
- `AIC()`/`BIC()` work, but mgcv and gamlss2 count effective degrees of freedom differently, so compare roughly across packages and prefer held-out scores.
- Random effects (`s(g, bs = "re")` or the nlme-based `re(~ 1 | g)` / `re(~ xc | g)`), their extraction, prediction at new levels, correlated slopes and AIC caveats: [gamlss2-random-effects.md](gamlss2-random-effects.md). Key traps: a new factor level errors (unlike mgcv), and `s(g, bs = "re")` terms give independent intercept and slope.
- Other specials in 0.1-0: `lo()`, `tree()`, `ct()`, `cf()`, `n()`, `lin()`/`ridge()`, `gnet()`, `la()`; custom ones via `special_fit()`/`special_predict()` methods (`?special_terms`). Family extensions: `truncate_family()`, `censor_family()`, `round_family()`, `inflate_family()`, `hurdle_family()`; custom families need `family`, `names`, `links`, `pdf()` in a `gamlss2.family` list; `family(distributions3_dist, links = ...)` bridges a distributions3 distribution.
- Not tested: other families, gratia plotting of gamlss2 fits (gratia does not support them), `bamlss2()`, the extension and special-term constructors above beyond what is quoted from the documentation.

## inlaws (experimental extra families for mgcv)

https://github.com/gam-mafia/inlaws (unrelated to R-INLA). Install needs permission: `remotes::install_github("gam-mafia/inlaws", upgrade = "never")`. The README calls it highly experimental and largely untested. It names no authors; MIGRATION.md says the families were extracted from `mgcvUtils` (MIT source, David L Miller), and local paths suggest Gavin Simpson did the migration (inferred, not confirmed). Treat it as a gap-filler to validate, never a default.

```r
library(mgcv); library(inlaws)
m <- gam(list(bikes ~ s(yday, bs = "cc", k = 20),   # mean
              ~ s(yday, bs = "cc", k = 20)),         # theta (size)
         data = d, family = nbls(), method = "REML", knots = list(yday = c(0, 365)))
predict(m, nd, type = "response")                    # unnamed matrix: column 1 = mu, column 2 = theta
```

- Families include `nbls()`, `zinb()`/`zanb()`, `cmp()`/`cmpls()`, `gpoisson()`, `pig()`, `betals()`, `ordbeta()`, `zoibetals()`, `scatlss()`, `gpd()`, `dirichlet()`, `cumulative_link()`; see the README table and each family's help.
- `bam()` works only for `cgamma`, `clognormal`, `cmp`, `gpoisson`, `pig`, `log_logistic`, `cumulative_link`. `bam()` with `nbls()` errors ("general families not supported by bam").
- General families (location-scale, zero-inflated) are `gam()` REML only: ML is silently converted to REML and NCV can silently revert to REML with a warning, so check `fit$method`. No inlaws family works with `gamm()`.
- Needs mgcv >= 1.9-3 (1.9-4 for discrete NCV). Use `scale = 1` for absolute likelihood comparison with the four extended families.
- gratia 0.12 (changelog, not tested here) adds quantile residuals and distribution functions for more mgcv families (`shash()`, `twlss()`, `gaulss()`, `gevlss()`, `gumbls()`, `gammals()`, `ziplss()`, `mvn()`, ordinal and grouped families, censored `cnorm()`/`cpois()`/`clog()`), a `gratia_diagnostics` hook that lets a family (including inlaws families) supply its own diagnostics, and `draw()`/`assemble()`/diagnostic support for univariate `GJRM::gamlss()` fits. gamlss2 fits remain unsupported. Quantile residuals for these families are randomised; look at several draws, not one.
- `gratia::appraise()` and `gratia::quantile_residuals()` ran on an `nbls` fit (functions run; residual quality not judged). `zoibetals()` deviance residuals are undefined; use response, Pearson or quantile residuals. Censored families need `censoring_process()` for simulated reference lines.

## Worked comparison (HarzTraffic motorcycle counts, n = 1057, 21% zeros, overdispersed)

`s(yday, bs = "cc", k = 20)` for the mean.

| Model | AIC | BIC |
|---|---|---|
| mgcv `nb()` (constant theta) | 10498.7 | 10588.5 |
| inlaws `nbls()` (smooth theta) | 10155.9 | 10273.5 |
| gamlss2 `NBI`, constant sigma | 10501.4 | 10583.2 |
| gamlss2 `NBI`, smooth sigma | 10155.8 | 10262.6 |

Both location-scale fits agree closely (dispersion curves correlate at 1.00, mean curves differ by a median of 0.7% and at most 19.5% where the mean is below 1). A single chronological hold-out gave log scores of -1713.0 (`nb()`), -1645.5 (`nbls()`) and -1644.8 (gamlss2). One dataset and one split, so this shows the packages run and agree, not that they are generally reliable.

## Which to use

mgcv's own families first (best documented, `bam()`, gratia support). `inlaws` when the family exists only there and you can validate it (against brms, glmmTMB or gamlss2). `gamlss2` when several distribution parameters need predictors, or when you want its scoring and calibration tools. Say which package was used and its version in the report.
