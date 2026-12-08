# Uncertainty, inference and what each output means

## Contents
- What the intervals are
- Pointwise, across-the-function and simultaneous
- Conditional vs unconditional
- Link vs response scale
- Partial effects vs predictions
- Random effects, new groups and held-fixed covariates
- Group comparisons
- Derivatives and rates of change
- Posterior simulation: which function answers which question
- p-values, edf, and variance components
- Concurvity and identifiability
- Residual checks that feed interpretation
- Dependence
- Sensitivity checks

Sources: gratia articles (smooth effects, prediction comparisons, posterior simulation, model checking, variance components, data slices), Marra and Wood (2012, Scand J Stat 39:53-74), Wood (2013 p-values), the mgcv help pages. Statements on gratia behaviour were read from the documentation and changelog and the calls named were run on 0.12.1; verify against the installed version. Argument names for simulation counts are in the table in [recent-developments.md](recent-developments.md).

## What the intervals are

mgcv's default intervals for smooths and predictions come from the Bayesian view of penalized splines: a Gaussian approximation to the posterior of the coefficients, with covariance `vcov(m)`. They are called confidence or credible intervals interchangeably.

- Marra and Wood (2012) found close to nominal across-the-function frequentist coverage, except when the true function is close to a straight line or plane. The argument assumes the term is not so heavily oversmoothed that bias dominates.
- Across-the-function coverage means about 95% on average over the covariate range; coverage at a particular x can be higher or lower.
- They are approximate and depend on the model being adequate (family, basis, dependence).

## Pointwise, across-the-function and simultaneous

| Interval | Meaning | Use for |
|---|---|---|
| Pointwise (default) | Approximate interval at each x separately | Reading the estimate at one x |
| Across-the-function (the property of the default Bayesian interval) | Average coverage over the range | Why default intervals are usable at all |
| Simultaneous | Band calibrated so the whole curve (on the evaluated grid) lies inside with the nominal probability | Statements about the shape of the curve or "where does X differ from zero" |

- Simultaneous coverage in gratia is approximate posterior coverage on the evaluated grid; it does not guarantee coverage between grid points or beyond the grid. The scope of "simultaneous" (one contrast or all returned contrasts) matters (`simultaneous_scope` in `conditional_differences()`).
- Where to ask for it: `interval = "simultaneous"` in `fitted_values()`, `difference_smooths()`, `draw()` and `smooth_estimates()`; `confint(m, parm = "s(x)", type = "simultaneous")`. Check that the limits are stable across `seed` and the number of simulations, and that conclusions near an interval limit survive more draws.
- `simultaneous_method = "tube"` gives a continuous-interval Gaussian band for supported one-dimensional cubic splines. The changelog calls it a conservative threshold-crossing bound: it covers the curve between grid points but may be wider than needed. It is conditional on the smoothing parameters and its coverage claim is about the fitted smooth's posterior, not the true function. Name the method in the caption.
- Shape-constrained fits (`mgcv::scasm()`): `shape_intervals()` re-shapes interval endpoints (monotone rearrangement, convex or concave envelope). The changelog states this preserves whole-grid containment but not nominal coverage or the marginal coverage of the pointwise limits, and Gaussian draws from constrained fits need not satisfy the fitted shape. A badly calibrated input band gives a badly calibrated reshaped band. Do not call the result a "significant" monotone effect.

## Conditional vs unconditional

By default intervals are conditional on the estimated smoothing parameters. `unconditional = TRUE` (in `predict.gam` and gratia functions) adds a correction for smoothing-parameter uncertainty when available (REML/ML) and typically widens intervals slightly. Prefer it for reported intervals when feasible and state which was used. `frequentist = TRUE` switches to the covariance of the penalized estimator (sampling variability) instead of the posterior covariance; do not mix the two in one report without saying so.

## Link vs response scale

- Smooth plots show contributions on the link scale (log, logit, etc.), not effects on the response.
- Compute intervals on the link scale and transform the limits; do not add or subtract standard errors on the response scale.
- Response-scale differences are nonlinear functions of coefficients. The delta method is an approximation; simulation can describe asymmetric uncertainty (`conditional_differences(uncertainty = "delta" | "simulation")`).
- Back-transform for the family at hand: under a log link, exponentiating a link-scale prediction gives the conditional mean for a Gamma or Poisson model, but for a Gaussian model fitted to `log(y)` it is closer to a conditional median of `y`.
- Ratios and differences are different questions: "twice as many" (link-scale difference in a log model) vs "five more per unit" (response-scale difference).

## Partial effects vs predictions

- A partial effect (one `s()` term) is centred (sums to zero over the data) and excludes the intercept and other terms. For interactions, random effects and nonlinear links it need not show the expected response; compose terms before making claims about expected values.
- In gratia 0.12, parametric-effect intervals by default include intercept uncertainty and its covariance with the term (`overall_uncertainty = FALSE` gives term-only intervals; estimates are unchanged). Intervals from older versions are not directly comparable.
- Subtracting interval endpoints from separate partial-effect plots is not a valid comparison.

## Random effects, new groups and held-fixed covariates

- **Typical group.** Setting a random effect to zero (`exclude = "s(g)"` with a dummy level) predicts a typical (zero-deviation) group. With a nonlinear link this is not the population-average response. Say "typical group". Under a log link with skewed or zero-inflated outcomes the typical-group curve can sit several-fold below the group mean: overlay raw group means and ask which summary the user wants before interpreting contrasts. Recipes for the group mean: [group-means-and-random-effects.md](group-means-and-random-effects.md).
- **New group.** gratia 0.12 has `random_effect_samples()` (draws new random intercepts, slopes and factor-smooth curves from their estimated Gaussian distribution) and `marginalise = TRUE` in fitted-value and response-simulation functions (integrates over that distribution: Gaussian quadrature or Monte Carlo, closed form for identity, log and probit links; fits using `min.sp` are rejected). Smoothing parameters and dispersion stay fixed, so uncertainty from those is understated, and the integral uses the fitted random-effect variance, which is poorly determined with few groups. Both ran on a `bs = "re"` model; the numbers were not checked against a manual integral.
- Prediction bands for expected values exclude observation noise; prediction intervals for new observations need `posterior_samples()` or simulation including response noise.
- Choose held-fixed values deliberately; the mean/mode defaults of `data_slice()` are conventions and matter for interacting terms. For derived or interaction factors set them explicitly. `data_slice(.by = )` restricts each covariate's marginal range per group, not the joint support across several continuous covariates.
- `fitted_values()` warns when prediction rows contain factor-level combinations absent from the fitting data; treat that as a prompt to check the design.

## Group comparisons

Two distinct questions:

1. Do the whole expected responses differ? Contrast whole-model predictions (including parametric group effects): `conditional_differences()`, or a linear-combination contrast from the `lpmatrix` with the joint coefficient covariance (see `sz_difference()` in `gam-mgcv/references/sz-k-and-contrasts.md`).
2. Do the centred smooth shapes differ? `difference_smooths()` omits parametric effects by default (`group_means = TRUE` adds them). A clear difference in expected response need not mean a clear difference in smooth shape, and vice versa. Since 0.12 it gives simultaneous intervals per pair of levels and differences of derivatives (`order`, `focal`), with intervals that keep the covariance between the two smooths. For the same smooth in two models, `compare_smooths()` compares fits, not groups.

Rules:
- Overlap or non-overlap of two bands is not a test; their errors are correlated. Compare through a contrast that carries the covariance.
- Check the direction (level order determines subtraction).
- With more than two groups, decide whether the claim is about each pair or any pair, and calibrate accordingly (`simultaneous_scope = "contrast"` vs `"all"`).
- For `bs = "sz"` or `fs` smooths see `gam-mgcv`.
- With few groups or sparse data per group intervals may be wide; say so.

## Derivatives and rates of change

- `derivatives()` (smooth contributions, link scale), `response_derivatives()` (complete fitted response, response scale), `partial_derivatives()` (multivariate smooths), `derivative_samples()` (posterior draws).
- Intervals are pointwise unless stated; "SiZer"-style indicators (`add_sizer()`) inherit that limitation. A region where the interval excludes zero is where the data suggest a non-zero slope, not a proven region of increase.
- The default step `eps = NULL` (automatic since 0.12) is a heuristic that lowers rounding error in second derivatives. Near boundaries or with unusual scales supply a step and check stability.
- The derivative of a smooth on the link scale is not the derivative of the expected response. With transformed covariates the derivative with respect to `log(x)` differs from that with respect to `x` by the chain rule.
- Splines can show local decreases or plateaus the data do not support; an interval that includes zero means an unresolved direction, not zero slope.

## Posterior simulation: which function answers which question

| Function | Answers | Includes |
|---|---|---|
| `smooth_samples()` | uncertainty in one smooth | coefficient uncertainty for that smooth |
| `fitted_samples(quantity = "expectation")` | uncertainty in the expected response (without `quantity` it returns the distribution parameters, a `.parameter` column) | coefficient uncertainty |
| `predicted_samples()` / `simulate()` | what new responses could look like at fitted coefficients | response noise only |
| `posterior_samples()` | prediction intervals including both | coefficient uncertainty plus noise |
| `derivative_samples()` | uncertainty in derivatives of the expectation | coefficient uncertainty, dependence preserved |

- Draws are conditional on smoothing parameters unless `unconditional = TRUE`; neither the Gaussian nor the Metropolis-Hastings sampler samples smoothing parameters.
- The default sampler is the Gaussian approximation; `method = "mh"` suits cases where it is poor (for example binomial with many zeros). Multi-chain MH draws (`chains`, `mh_backend`) come with `sampling_diagnostics()`; the Gaussian sampler needs none.
- Use enough draws for the quantity: tail quantities and prediction intervals need many more than smooth plots. Re-run with more draws and another seed to check stability.
- Distribution-parameter models: `fitted_samples()` returns all parameters represented by predictors, and Gaussian location-scale models return the standard deviation (not its reciprocal). `fitted_moments()`/`conditional_moments()` (0.12) give response means, variances, SDs, skewness and kurtosis with delta-method or simulation intervals and, per the changelog, propagate covariance between parameters and, for ML/REML fits, global family parameters and dispersion. Checked against analytic values for Poisson, Gamma and `gaulss()` (variance (1/tau)^2); other families not run.

## p-values, edf, and variance components

- `summary(m)` smooth p-values (Wood 2013) test whether the term is zero; they are approximate, conditional on the smoothing parameters, and say nothing about size or shape. Terms shrunk to near-zero edf can still have p-values.
- edf is flexibility under the penalty, not "more significant". `edf` close to `k'` can indicate a basis restriction (check `k.check`), but not by itself.
- `variance_comp(type = "terms")` gives shares of linear-predictor variance by term. They describe the fitted model on this sample, not importance in general; with correlated terms shares can exceed 1 or be negative. Do not report term shares unless the output has the `.proportion` columns, and say which `type` was used (older builds returned the penalty table for `type = "terms"`; see the status table).

## Concurvity and identifiability

- `mgcv::concurvity(m, full = TRUE)` (or `gratia::model_concurvity()`): "worst" is an upper-bound-like diagnostic; "observed" and "estimate" are alternatives. High values mean one smooth can be approximated by the others; individual smooths may be unreliable and intervals optimistic.
- Do not interpret individual curves of heavily concurve terms as separate effects; report the combined fit or the sensitivity to dropping or adding a term. `ti()` terms with their main effects can be fragile.

## Residual checks that feed interpretation

Residual diagnostics belong to `gam-mgcv` (`appraise()`, `gam.check()`, DHARMa). gratia 0.12 widened them (quantile residuals, `dharma_residuals()`, surrogate residuals, `residuals_covariate_plot()`, posterior predictive checks; mostly changelog, only `dharma_residuals()` was run). For mixed models the checks can hold fitted random effects fixed (conditional) or average over them (marginal); use the one matching how the fit will be interpreted. Passing diagnostics make a fit usable, not correct, and none of them test the shape or the causal reading.

## Dependence

Residual autocorrelation or clustering makes intervals too narrow. gratia's model-checking article notes that residual correlation plots have no built-in significance bands, that lags count observation positions not elapsed time, and that some joint simulation checks are unsupported for correlated BAM and some PQL fits. State remaining dependence as a limitation, and prefer a generative model with a justified correlation structure when joint predictive simulation is needed.

## Sensitivity checks that make an interpretation more honest

- Refit with larger `k` and a different basis (`tp` vs `cr`; `ps` or `bs` for extrapolation-sensitive questions); compare the curves.
- Refit with `select = TRUE`; check whether the conclusion for weak terms persists.
- Compare with a simpler parametric model if the claim is about non-linearity.
- Refit with `unconditional = TRUE` intervals.
- Leave out a block of data (site, year) and check that the curve is stable.
- For bam, compare `discrete = TRUE` against exact fits for a subsample.
- Bootstrap max-t bands and omnibus bootstrap statistics: see `gam-mgcv/references/model-comparison.md`.
