# Resources for GAMs in R

## Contents
- Gavin Simpson (check first)
- mgcv documentation
- Tutorials, courses, papers
- Related packages
- When to look things up online

## Gavin Simpson (check first)

Gavin L. Simpson (Aarhus University) is the author of gratia and publishes tutorials, course materials and related packages. When a task involves gratia, plotting GAMs, posterior simulation, difference smooths, derivatives, or an unusual smooth, look here before relying on memory.

- gratia site, reference index, articles, changelog: https://gavinsimpson.github.io/gratia/
  - Articles worth reading: model checking (distributions, uncertainty, dependence), prediction comparisons and rates of change, smooth effects/interactions/surfaces, variance components, data slices, posterior simulation and the sampling migration guide, customising gratia plots (theme migration), transformed covariates, spatial smooths, shape-constrained models, SCAM, glmmTMB and sdmTMB support.
  - Changelog: https://gavinsimpson.github.io/gratia/news/index.html (read before using older code; sampling arguments, `draw()` colour arguments, parametric-term defaults and `fixef()` have changed; `utils::news(package = "gratia")` shows the installed version's changelog offline).
- gratia repo and issues: https://github.com/gavinsimpson/gratia
- Blog (From the bottom of the heap): https://fromthebottomoftheheap.net/ . Posts include random effects in GAMs with mgcv, extrapolating with B splines, gratia release notes, and a 2026 post on GAMs in livestock animal science.
- GitHub profile: https://github.com/gavinsimpson . Relevant repos seen in October 2026: `gratia`, `physalia-gam-course` (course materials), `au-viborg-gam-course`, `naboer` (neighbourhoods for mgcv's neighbourhood cross-validation, NCV), `palaeopen-sofia-2026` (training materials), `gams-in-animal-science-manuscript`. Re-list the profile for newer repositories.
- Introductory GAM talks and course materials are linked from the physalia repo and from https://github.com/eco4cast/Statistical-Methods-Seminar-Series (folder `simpson-gams`).
- Paper: Simpson (2018), Modelling palaeoecological time series using generalised additive models.

## gratia version differences

- 0.11.x renamed the sampling arguments (`n` became `n_draws`) and deprecated `evaluate_smooth()`.
- 0.12 deprecated the colour arguments of `draw()` and `grouped_by`, replaced `fixef()` with `fixed_effects()`, and requires R >= 4.4.0, mgcv >= 1.9-4 and ggplot2 >= 4.0.3.
- 0.12 `appraise()` switches to scalable plots from 10,000 observations, uses simulation reference bands for `tw()`/`Tweedie()` models, can show a posterior predictive check (`ppcheck = TRUE`), and `dharma_residuals()` needs no DHARMa. Surrogate residuals exist for `ocat()` and `multinom()` fits (changelog).
- `conditional_differences()` is absent in 0.11.2.10 and present from 0.11.2-64.
- 0.12 `fitted_values()`/`fitted_samples()` accept `marginalise = TRUE` to integrate over the fitted random-effect distribution (ran on a `bs = "re"` model in 0.12.1, numbers not checked against a manual integral; smoothing parameters and dispersion stay fixed, `min.sp` fits are rejected; the integral uses the estimated variance, which is poorly determined with few groups).
- 0.12.1 `variance_comp(type = "terms")` returns each term's variance share with intervals; the changelog extends it to `gam()`, `bam()`, `gamm()` and `gamm4()` fits (only a simulated Gaussian `gam()` was checked).

## mgcv documentation

- Help pages: `?gam`, `?gam.models`, `?smooth.terms`, `?choose.k`, `?gam.check`, `?k.check`, `?concurvity`, `?random.effects`, `?family.mgcv`, `?bam`, `?mgcv.FAQ`, `?predict.gam`.
- Index: https://stat.ethz.ch/R-manual/R-devel/library/mgcv/html/00Index.html
- GAMLSS: gamlss2 site https://gamlss-dev.github.io/gamlss2/ (R-universe, not CRAN); Merder et al. (2026), Nat Rev Methods Primers 6:49, https://www.nature.com/articles/s43586-026-00498-z . Extra mgcv families: https://github.com/gam-mafia/inlaws (experimental). Details in `gamlss-and-extra-families.md`.
- Book: Wood, S.N. Generalized Additive Models: An Introduction with R (2nd ed.), the reference for theory and mgcv.

## Tutorials, courses, papers

- Pedersen, Miller, Simpson and Ross (2019), Hierarchical generalized additive models in ecology: an introduction with mgcv, PeerJ 7:e6876, https://peerj.com/articles/6876/ . Code: https://github.com/eric-pedersen/mixed-effect-gams
- Noam Ross, free interactive course: https://noamross.github.io/gams-in-r-course/
- Noam Ross, curated list: https://github.com/noamross/gam-resources
- Sóskuthy (2021) GAMMs in linguistics (dynamic data); Dave Miller's note on Bayesian views of GAMs (both in Ross's list).

## Related packages

| Package | Use |
|---|---|
| gratia | ggplot2 plots, diagnostics (also for glmmTMB, lme4, gamm4, sdmTMB fits), smooth estimates, differences, derivatives, posterior simulation; CRAN 0.12.1 tested 2026-11-24 |
| gamm4 | GAMMs with lme4 (random slopes, correlated effects) |
| glmmTMB | smooths via `s()`, many families, zero inflation |
| brms | fully Bayesian GAMs with `s()`, `t2()` |
| scam | shape-constrained GAMs (also `mgcv::scasm()`) |
| DHARMa | simulation-based residual checks |
| marginaleffects | predictions, contrasts, slopes on the response scale |
| mgcViz | alternative visualisation and checks |

## When to look things up online

- gratia function not found, argument unused, or deprecation warning: check the changelog and reference index above.
- Unusual family, smooth, or spatial question: search Simpson's blog and the gratia articles, then the mgcv help.
- Package versions matter: confirm installed versions before suggesting syntax.
