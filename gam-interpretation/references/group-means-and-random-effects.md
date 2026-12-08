# Group means vs typical group: recipes

Evidence labels: "verified" means re-run here on synthetic data (date given); "reported" means one project and not re-run; "algebra" means derived, not run. Treat reported items as hypotheses. Concepts and the new-group tools are in [uncertainty-and-inference.md](uncertainty-and-inference.md) ("Random effects, new groups and held-fixed covariates"); wording of "population" is in [phrasing.md](phrasing.md).

## Contents
- Typical group is not the group mean
- Group-mean contrast from a conditional fit
- Averaging over an additive covariate under a log link
- A collinear covariate smooth and a group factor

## Typical group is not the group mean

Zeroing or excluding random-effect terms gives the curve of a zero-deviation group. Under a log link with skewed or zero-inflated outcomes it can sit several-fold below the group mean (a synthetic test gave 2.5 against 7.5). Overlay raw group means, and ask which summary the user wants (typical unit or group mean) before interpreting contrasts.

## Group-mean contrast from a conditional fit

For a conditional fit with `bs = "re"` or `"fs"` terms: predict every observed unit (or session) at every grid value with its own random effects included, then average per cell. This needs `predict()` on units x grid rows. Reported (mgcv 1.9-5, Tweedie and Gamma log link, 162 units): the result stayed within 0.8 bootstrap SD of the marginal fit, while the typical-unit curve (random terms excluded) was off by up to 5.7 SD.

## Averaging over an additive covariate under a log link

Averaging a group-mean prediction over the observed values of an additive covariate (for example age) does not need units x grid rows. Predict the grid with the covariate at a reference value, then multiply by `mean(exp(eta_i - eta_ref))`, where `eta_i` and `eta_ref` are link-scale predictions of one reference grid row at each unit's covariate value and at the reference value. Valid only for additive terms with no interaction with the covariate. Verified 2026-11-09 on a Poisson `bam` (mgcv 1.9-5, synthetic): matches brute force to rounding error.

## A collinear covariate smooth and a group factor

Excluding or zeroing a covariate smooth that is nearly collinear with a group factor shifts the predictions of the groups unequally. Because the smooth is additive on the link scale, the group contrast at an equal covariate value is unaffected; the distortion is a constant link-scale shift f(x_B) - f(x_A) across all other covariates. Report that shift, and the contrast under group-specific covariate values, as a sensitivity check. It does not fix identifiability: when covariate and group are confounded the contrast is not identified by the data (see concurvity in `uncertainty-and-inference.md`). Algebra only, reported from one project.
