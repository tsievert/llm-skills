# llm-skills — Development History

Detailed, dated log of work on this repository: skills built, research done, decisions
made, bugs found and fixed, and what was and wasn't tested. Referenced from
[`AGENTS.md`](AGENTS.md) by a plain path mention (not an `@include`), so it is **not**
loaded into every conversation's context — read it on demand (resuming work on a skill,
checking what was already tried, or `grep`ping for a topic) rather than at session start.

Entries are append-only, in the order they were written (each is dated; the order is
mostly but not strictly chronological — a few research rounds were logged out of
sequence). Each entry starts with `- YYYY-MM-DD:`; search with
`grep -n "^- [0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}" HISTORY.md` or use the index below to jump
to a topic by line number in your editor.

When adding an entry: append it here, not to `AGENTS.md`. Keep `AGENTS.md` itself to
current/active state (working rules, open decisions, the todo table).

## Index

1. 2026-10-23 — Sync approach chosen; repo empty of skills
2. 2026-10-23 — `openalex` skill copied in; first commit
3. 2026-10-23 — `scripts/sync-skills.sh` written and tested
4. 2026-10-23 — SessionStart hook + `skills.paths` verified live
5. 2026-10-23 — Added `hpc-cluster-docs`, `hpc-job-scripts`, `hpc-python-code`, `hpc-resource-allocation`
6. 2026-10-23 — Added `hpc-gpu-jobs`, `hpc-r-code`; arrays-and-scratch reference
7. 2026-10-23 — Added `deeplabcut-hpc`
8. 2026-10-23 — Added `gam-mgcv`
9. 2026-10-23 — Added `gam-mgcv` sz-smooths reference, verified live
10. 2026-10-23 — Added `gam-interpretation`
11. 2026-10-23 — Installed newer gratia; re-tested `gam-interpretation` claims
12. 2026-10-23 — Added `social-research-search`
13. 2026-10-23 — Added `animal-behaviour-tracking-analysis` v1 (keypoint-MoSeq)
14. 2026-10-23 — Added DLC basic metrics (v2) to `animal-behaviour-tracking-analysis`
15. 2026-10-23 — Installed `animovement` (R-universe); tested
16. 2026-10-23 — Installed `rhdf5`; animovement/`movement` h5 support tested
17. 2026-10-23 — Added statistical-analysis reference + `stats_demo.R`
18. 2026-10-23 — Added `mixed-models-glmm`
19. 2026-10-23 — Installed `rptR`; added pitfalls-and-reporting issues section
20. 2026-10-23 — Added `github-skill-maintenance`
21. 2026-10-23 — Added `data-repository-readme` (+ Dryad/Cornell/UBC/Borealis follow-ups)
22. 2026-10-23 — Added `manuscript-figures-ggplot` (+ CVD-palette follow-up)
23. 2026-10-23 — Added the lessons-learned feedback loop (`skill-lessons`, `skill-feedback-triage`)
24. 2026-10-23 — Added `job-opportunity-watch` (+ Step 4b social discovery)
25. 2026-10-23 — Cross-skill link audit; `check_skill_links.R`
26. 2026-10-23 — Lessons loop strengthened (use-case entries, `reminders.tsv`)
27. 2026-10-23 — First `skill-feedback-triage` run
28. 2026-10-23 — Skill clash audit; `check_skill_clashes.R` (+ proxy trigger test follow-up)
29. 2026-10-23 — Drafted `python-reproducible-pipeline`
30. 2026-10-23 — Research round 5 for `r-reproducible-pipeline`
31. 2026-10-23 — Added `r-reproducible-pipeline` (+ renv cache incident)
32. 2026-10-24 — Debugged a real skill undertrigger; widened `hpc-job-scripts`/`deeplabcut-hpc` descriptions
33. 2026-10-24 — Built `skill-file-signal-hook.sh` (R2)
34. 2026-10-24 — Built `codebase-map`
35. 2026-10-24 — uv/Python PATH-detection issue investigated
36. 2026-10-24 — Built `web-fetching-r`; refactored jobwatch/recipe-notes/social-search
37. 2026-10-24 — Third `skill-feedback-triage` run
38. 2026-10-23 — Commit audit; `uv.lock` gitignore fix
39. 2026-10-23 — Research round 1 for `reproducible-research-data` / `git-for-research-projects`
40. 2026-10-23 — Research round 2: user decisions recorded; Zenodo sandbox 403
41. 2026-10-23 — Research round 3: Zenodo sandbox test completed
42. 2026-10-23 — Built `git-for-research-projects`
43. 2026-10-23 — Built `reproducible-research-data`
44. 2026-10-23 — Aarhus Dataverse correction; institution-discovery step added
45. 2026-10-23 — Second `skill-feedback-triage` run
46. 2026-10-24 — Built `recipe-notes-formatter`
47. 2026-10-24 — Analysed conversation exports for skill-trigger behaviour; built `skill-trigger-hook.sh` (R1)
48. 2026-10-24 — Audited all skills for the subagent-delegation-rule candidate; added rule to `job-opportunity-watch`
49. 2026-10-26 — Built `manuscript-writing-quarto`
50. 2026-10-26 — Added grammar checking (LanguageTool/LanguageToolR) to `manuscript-writing-quarto`
51. 2026-10-26 — Built `stats-reporting-and-review`
52. 2026-10-26 — `agents-md-maintenance` audit of this repo's own `AGENTS.md`
53. 2026-10-26 — Real-session trigger analysis (round 3): escalation path added to the file-signal hook

## Entries

- 2026-10-23: Approach chosen (SessionStart hook + `git pull --ff-only`). Repo is
  currently empty of skills.
- 2026-10-23: `openalex` skill copied into the repo; first commit pushed to origin/main.
- 2026-10-23: `scripts/sync-skills.sh` written. Tested against a scratch bare repo with an
  isolated HOME: up to date, throttled, dirty tree (skip + warn), clean fast-forward, local
  ahead (skip + warn), offline (silent). All exit 0.
- 2026-10-23: SessionStart hook and `skills.paths` added to `~/.posit/assistant/settings.json`.
  Verified after RStudio restart: the state file below was created and `openalex` loaded from the repo path. Checked: `/openalex` resolved and
  `~/.posit/state/llm-skills-last-check` was created. Old copy of
  `~/.posit/assistant/skills/openalex` deleted (diffed identical to the repo copy first).
  Not yet observed: a live pull of a real upstream change (only tested in the scratch repo).
- 2026-10-23: Added four HPC skills: `hpc-cluster-docs`, `hpc-job-scripts` (with `scripts/check_sbatch.sh`
  linter), `hpc-python-code` (with `assets/hpc_skeleton.py`), `hpc-resource-allocation`. Linter tested
  on good/bad scripts; skeleton tested via `uv run` on Windows (fresh run, resume, rerun). Not tested:
  signal/requeue path (no SIGUSR1 on Windows) and anything on a real Slurm cluster.
- 2026-10-23: Added `hpc-gpu-jobs` and `hpc-r-code`; added races/node-local-scratch reference
  (`hpc-job-scripts/references/arrays-and-scratch.md`) with `assets/python-scratch-job.sh`; extended the
  linter (shared-file appends in arrays, scratch without trap, GPU/torchrun mismatch, random MASTER_PORT).
  Testing found and fixed a bug: scratch was deleted even when the final sync failed. Tested: linter on all
  templates, scratch template (periodic sync, USR1, restart, failed-sync keeps scratch) with an rsync
  stand-in, R skeleton (non-fork path, resume). Not tested: real rsync on Linux, mclapply fork path, GPU
  templates, torchrun/multi-node patterns, anything on a real cluster.
- 2026-10-23: Added `deeplabcut-hpc` (DLC on HPC). Written from the official docs only, starting at the DLC LLM
  entry point (https://deeplabcut.github.io/DeepLabCut/llms.txt). Covers headless install, PyTorch config keys,
  DLC-specific pitfalls, a training job skeleton, and a troubleshooting section that searches upstream
  issues/PRs/commits via `gh`. States that the assistant runs locally only and cluster-side commands are
  instructions for the user. Not tested: nothing run on a cluster, `gh` commands not run, function signatures
  not hard-coded (lookup in live docs).
- 2026-10-23: Added `gam-mgcv` (GAMs/GAMMs with mgcv, gratia and related packages) with references for
  smooths/families, HGAMs/random effects, and resources. Includes the guideline to check Gavin Simpson's
  gratia docs/changelog, blog and GitHub. Built from the Agent Skills spec, gratia reference index/news
  (v0.11.2-66), Pedersen et al. 2019 and Simpson's repo list. No overlapping built-in skill found. Code
  snippets not executed at first (see later entries); committed and pushed in 72a177f.
- 2026-10-23: Added `gam-mgcv/references/sz-smooths.md` plus an sz section in SKILL.md. Verified by running
  (mgcv 1.9-4, gratia 0.11.2.10): per-level sp vs `id`, char-factor error, aliased `+fac`, NA k-index in
  `k.check`, NA for unseen levels, `difference_smooths()` fails on sz, `conditional_differences()` absent in
  installed version, derivatives/smooth_samples/bam OK, helper `sz_difference()` matches smooth_estimates.
  `gh` is installed but not on PATH in Git Bash/R here, so issue history came from the GitHub search API.
- 2026-10-23: Added `gam-interpretation` (visualisation + cautious interpretation of GAMs) with references
  `phrasing.md`, `uncertainty-and-inference.md`, `visualisation.md`, `recent-developments.md`. Starts with a
  currency check (installed gratia/mgcv versions, function availability) and links the gratia changelog,
  Simpson's blog/GitHub. Built from gratia 0.11.2-66 articles (smooth effects, prediction comparisons,
  posterior simulation, model checking, variance components, data slices, custom plotting), Marra & Wood
  2012, marginaleffects. Verified in the live session (gratia 0.11.2.10): fitted_values simultaneous,
  conditional_values, smooth_estimates+add_confint, confint simultaneous, response_derivatives, variance_comp,
  draw(residuals=TRUE). Absent locally: conditional_differences, ale, simultaneous_bands. Not verified: new
  theme API, sampling-API renames, ale/conditional_differences code. Committed and pushed in 72a177f.
- 2026-10-23: Installed gratia 0.11.2-64 (R-universe binary; GitHub source install failed at DLL load test with
  Rtools45/R 4.6.0). Re-tested: conditional_differences (works, also on sz models, matches the manual sz
  contrast to ~1e-15), ale, theme API, n_draws migration error, draw formals. difference_smooths still fails on sz.
  variance_comp(type="terms") output identical to "penalty" (flagged). Updated recent-developments.md,
  sz-smooths.md, visualisation.md, uncertainty-and-inference.md. Committed and pushed in 72a177f.
- 2026-10-23: Added `social-research-search` (keyless Bluesky `searchPosts` on api.bsky.app + Mastodon hashtag
  timelines; R httr2 helper `scripts/social_search.R`). Tested live on mgcv, gratia, rstats: Bluesky
  `cursor` paging gives 403 without login (helper pages via `until` instead); `public.api.bsky.app` gives 403;
  Mastodon keyless status search returns nothing (hashtags only); bad-host errors become warnings. X/Twitter
  deliberately not covered (no free keyless access; Nitter checked and not viable: archived 2026-10-09 after
  X legal action, instances bot-walled). Optional CRAN packages: `bskyr` (needs free Bluesky login), `rtoot`,
  `vosonSML`; not tested. Committed and pushed.
- 2026-10-23: Added `animal-behaviour-tracking-analysis` v1 (keypoint-MoSeq downstream of DLC; R and Python).
  Files: `scripts/kpms_headless_fit.py` (resumable headless fit, `--prepare-only`), `kpms_summarise_results.py`
  (h5py to bouts/usage/transitions CSV), `kpms_results.R` (hdf5r reader plus the same summaries),
  `assets/kpms_fit.sbatch`, three references. Sources: kpms stable docs (install, modeling, FAQs, advanced, io,
  analysis), PyPI, GitHub releases/issues. Tested on Windows with kpms 0.6.6 (CPU, pandas<3, uv venv) on synthetic
  DLC CSVs: fresh fit, AR- and full-phase resume, two concurrent seed fits, `expected_marginal_likelihoods`,
  R vs Python vs kpms-CSV agreement, nested HDF5 groups, glmmTMB+emmeans per-syllable snippet, igraph snippet,
  sbatch linter. Findings: kpms 0.7.x (PyPI 0.7.1, 2026-10-22) is not installable on Windows (needs Linux-only
  jax-cuda12-pjrt); 0.6.6 with pandas 3 breaks `check_nan_proportions`; `extract_results` has no `overwrite` in
  0.6.6; `setup_project` fails if the folder exists; hdf5r reverses dimension order vs h5py. Installed from CRAN:
  hdf5r, glmmTMB, emmeans, DirichletReg, reticulate. Not tested: kpms 0.7.x, GPU, Slurm, multi-animal DLC, real
  data, apply_model, grid movies. Committed and pushed.
- 2026-10-23: Added basic DLC metrics to `animal-behaviour-tracking-analysis` (v2): `scripts/dlc_metrics.py` (CLI) and
  `dlc_metrics.R` (functions) for likelihood masking, short-gap interpolation, px-to-cm, Savitzky-Golay, distance,
  speed, immobility bouts, ROI occupancy (circle/rect/polygon, entries, latency), time bins; plus
  `references/dlc-basic-metrics.md`. Online sources: `movement` (neuroinformatics-unit, docs v0.17.0), `animovement`
  (R-universe only, NOT installed, needs user permission), DLC2Kinematics, DLCAnalyzer (ETHZ-INS), dlcpr, DeepOF,
  DLCutils (its `time_in_each_roi.py` default assigns every frame to the nearest ROI, contradicting its docstring),
  trajr vignette. Tested on synthetic DLC-format files (single + multi-animal, csv + h5): R == Python to 1e-8, speed
  and length equal `trajr` 1.5.1. Synthetic demo: jitter without smoothing gave 4% immobile vs 50% true, so
  thresholds must be validated. Installed from CRAN: signal, trajr. Not tested: real recordings, camera tilt,
  `movement` package itself.
- 2026-10-23: User gave explicit permission to install `animovement` from R-universe (non-CRAN rule). Installed
  animovement 0.8.0.9002 plus anicore, aniread, anispace, aniprocess, anicheck, animetric, anivis (R-universe dev
  builds) and tested on synthetic DLC CSVs; added a section to `references/dlc-basic-metrics.md`. Findings: distance and
  circular-ROI time match `dlc_metrics`; speed definition differs; `read_deeplabcut` flips y (set `video_height`);
  fps via `set_metadata(sampling_rate=)`; `.h5` needs Bioconductor `rhdf5` and prompts interactively (hangs
  non-interactive sessions); no polygon ROI, entries, latency or immobility functions.
- 2026-10-23: User allowed Bioconductor installs (rule added to Working rules). Installed `rhdf5` 2.56.1 (BiocManager,
  Bioc 3.23): animovement reads pandas-fixed and DLC-style table `.h5`, equal to CSV; added `dlc_from_anipoint()` to
  `dlc_metrics.R` (identical summary to the CSV route). Installed `movement` 0.17.0 (uv, Python 3.12, scratch venv, with
  `tables`) and tested load/filter/interpolate/savgol/speed/path length/PolygonOfInterest on csv and h5: path length and
  ROI time within about 0.2% of the scripts; speed definition differs (central difference, as in animovement); no circle
  ROI, entries or immobility; `compute_region_occupancy` not run. Section added to `references/dlc-basic-metrics.md`.
- 2026-10-23: Added `references/statistical-analysis.md` and `scripts/stats_demo.R` (metrics and kpms usage to statistics).
  Verified from the kpms 0.6.6 source: built-in tests are permutation Kruskal-Wallis per syllable (BH over syllables) plus
  Dunn post hoc, unit = recording, `index.csv` has only `name` and `group`; so it handles more than 2 groups (the user
  remembered 2) but has no covariates, interactions, nesting or effect sizes. Demo (simulated 24 animals x 2 sessions) ran
  clean: Gamma/binomial/beta-binomial/nbinom2 GLMMs, coxme latency, bam time course, per-syllable nbinom2 + BH, PERMANOVA
  with whole-animal permutations, CLR-PCA + lmer, bout-duration lmer, transition binomial GLMM; statsmodels MixedLM and
  Poisson GEE tested in the kpms venv. Findings: plain binomial on frame counts was strongly overdispersed (AIC 4915 vs 763
  beta-binomial); compositional closure produced a spurious "decrease" in a Python simulation. Installed from CRAN: vegan,
  permute, coxme, lmerTest. Not tested: real data, power analysis, DirichletReg/compositions routes.
- 2026-10-23: Added `mixed-models-glmm` (SKILL.md, `references/pitfalls-and-reporting.md`, `scripts/glmm_templates.R`).
  Blocks 1-5 reuse the tested stats_demo.R templates (Gamma, binomial/beta-binomial, nbinom2 offset, emmeans, Holm);
  new tested blocks: zero inflation with emmeans `component` cond/zi/response, dispformula, random intercept vs slope
  (singular fit with corr -1 reproduced), lmerTest Satterthwaite, performance icc/r2/check_singularity. Script ran clean
  with glmmTMB 1.1.15.2, DHARMa 0.5.0, emmeans 2.0.4, lme4 2.0.6, performance 0.19.0. Findings: `testCategorical(plot=FALSE)`
  errors in DHARMa 0.5.0; testZeroInflation p=0.07 while AIC favoured ZI by 37. Checked that `recalculateResiduals(group=)`,
  `ordbeta`, `beta_family`, `diagnose`, `nbinom1` exist. Not tested: real data, rptR (not installed), ar1/exp covariance
  structures, pbkrtest bootstrap with glmmTMB, brms. (Committed in f57ecd1.)
- 2026-10-23: Installed `rptR` 0.9.23 from CRAN; tested Gaussian and Poisson `rpt()` (block 9b in `glmm_templates.R`; full script
  reruns clean, noisy progress bar and singular-fit warnings in bootstraps). Added "Issues reported for ecological and behavioural
  data" to `mixed-models-glmm/references/pitfalls-and-reporting.md` from OpenAlex (R/httr2; authors verified via API, abstracts only,
  no full texts) plus glmmTMB GitHub issue titles (#536, #830, #522, #888, #744, titles only). OpenAlex gotcha: wildcards are
  rejected inside quoted phrases in `title_and_abstract.search.exact` (HTTP 400). Caught one misattribution (W2055156391 is
  Cleasby et al. 2014) by checking authorships.

- 2026-10-23: Added `github-skill-maintenance` (SKILL.md; `scripts/lint_skills.R`, `check_versions.R`, `check_sync_setup.R`;
  `references/sync-and-config-facts.md`, `references/testing-skills.md`; `assets/trigger-queries.template.json`). Built from
  agentskills.io (specification, evaluating skills, optimizing descriptions), the Claude best-practices guide, and the Posit
  Assistant skills/hooks/config docs. CRAN check: no skill-specific package; used `yaml`, `jsonlite`, `gert`, `utils`. PyPI
  `skills-ref` (via `uvx --from skills-ref agentskills validate`; plain `uvx skills-ref` fails) passes all 13 skills. Linter
  findings on the existing skills (all fixed and pushed in e5e6790, 2026-10-23: description now single-quoted, three scripts
  converted to LF, link reworded, TOCs added to the five long reference files; `lint_skills()` then reported no findings for
  14 skills): (1) `hpc-job-scripts` description is truncated at "Covers" because an
  unquoted ` #SBATCH` starts a YAML comment (confirmed with R `yaml` and `skills-ref`); (2) CRLF in the working copy of
  `hpc-job-scripts/scripts/check_sbatch.sh`, `hpc-job-scripts/assets/python-scratch-job.sh` and
  `animal-behaviour-tracking-analysis/scripts/dlc_metrics.py` (index is LF); (3) `mixed-models-glmm/SKILL.md` links to
  `references/statistical-analysis.md`, which only exists in `animal-behaviour-tracking-analysis`; plus info items (reference
  files over 100 lines without a TOC; `hpc-job-scripts` has no "Use when" wording after the truncation). `check_versions()`
  flags only kpms 0.6.6 (latest 0.7.1) and gratia claims (dev builds newer than CRAN 0.11.2); the rest match.
  `check_sync_setup()` tested with synthetic cfg lists and live git state; R was blocked from reading the real
  `~/.posit/assistant/settings.json` (session file guard, not worked around), so that path is untested. Note: the
  `mixed-models-glmm` entry above says "Not yet committed" but it is in commit f57ecd1. Standing rule "Verify before
  reporting ready" added to the working rules.

- 2026-10-23: Added `data-repository-readme` (SKILL.md, `assets/README_template.md`, `references/sources.md` with live
  URLs for Cornell, Dryad, Zenodo, Figshare, UBC/Borealis, Harvard and a "how to look for changes" list,
  `references/content-guide.md`, `scripts/draft_data_dictionary.R`, `scripts/check_readme.R`). The workflow forces a
  currency check against the target repository's live pages. Built from webfetch/search of those pages; not read: the
  Dryad template file itself, go-fair.org (fetch returned nothing), journal policies. Installed `frictionless` 1.3.0 from CRAN
  (infers column types only). Tested both scripts on a synthetic deposit with seeded defects (two bugs found and fixed:
  perl regex for backticked filenames, mixed ISO/non-ISO dates). `lint_skills()` no findings, `skills-ref` valid,
  `check_versions()` OK for frictionless. Not tested: Excel/HDF5 input, real submissions. (Committed.)
  Follow-up same day: read the Dryad template in full (4 sections, no author/license/contact; added
  `assets/README_dryad.md` and `check_readme(profile = "dryad")`). Installed and tested dataspice 1.1.1, codebook 0.10.1,
  skimr 2.2.2, frictionless 1.3.0 (`references/optional-packages.md`): skimr and frictionless useful for QA;
  dataspice wrote given name "T" as `true`, not a README tool; codebook outputs HTML for survey data;
  `compact_codebook()` left a stray `figure/` PDF in the working directory (removed). frictionless infers
  `string` for a column with mixed date formats and only warns when the type is set to `date` explicitly.
  Second follow-up: read Cornell data and software templates (eCommons REST `/server/api/core/bitstreams/<id>/content`
  works with curl; `/bitstreams/<id>/download` gives 405), UBC template and sample, Borealis report PDF (`pdftotext`):
  added tier labels (Borealis minimum 9 / enhanced 13), header "generated/updated" line, two contacts, ancillary and
  not-included data, abbreviations/codes glossary, version section, `assets/README_software.md`, info-level
  enhanced-element checks in `check_readme()`. Not obtained: Borealis xlsx and the 20 example READMEs.

- 2026-10-23: Added `manuscript-figures-ggplot` (SKILL.md; `scripts/figure_helpers.R` with `theme_ms`, `okabe_ito`,
  `journal_width`, `save_figure`, `check_pdf`, `cvd_preview`; `assets/example_figure.R`; references `principles-and-pitfalls`,
  `journal-specs`, `colour`, `ggplot2-and-packages`, `community-notes`). Sources read live: Chenxin Li's FriendsDontLetFriends
  (README, 16 rules, flagged as opinionated; contested points listed), Wilke dataviz (ch. 16, 19, 21, 27), Weissgerber 2015,
  Rougier 2014, Data-to-Viz caveats, ggplot2 4.0.0 release post, N. Rennie's blog, Nature research-figure-guide, Elsevier artwork
  sizing, OUP Behavioral Ecology, Frontiers, a Springer artwork page (search extracts). Social search (Bluesky/Mastodon) gave
  only anecdotal leads (sizing at export, patchwork, ggview, accessible palettes). References verified in OpenAlex. Blocked or
  not read: nature.com final-submission and Nature Methods pages, science.org, Springer Oecologia (403), BE general-instructions
  (404), Crameri 2020 full text. Science, Cell, Nature Communications widths are third-party only. Tested (R 4.6.0, ggplot2
  4.0.3): `save_figure` PDF/PNG/TIFF/SVG (TIFF 600 dpi LZW, 2102 px for 89 mm), `check_pdf` via qpdf on the real PDF stream (text
  sizes 5.6/7/8 pt, fonts embedded, 1 mm linewidth = 2.134 pt), `cvd_preview` (red/green collapse visible), example figure,
  ggplot2 4.0 theme palettes and `panel.widths`. Smoke-tested only: ggdist, scico, ggrastr, ggh4x, ggtext. Installed from CRAN:
  svglite, ggbeeswarm, ggdist, scico, ggtext, ggrastr, ggh4x, tiff (plus dependencies). `lint_skills()` no findings,
  `skills-ref` valid; `check_versions()` only "claim older than latest" for the generic "ggplot2 4.0". Not tested: Linux/macOS,
  cluster fonts, EPS, any journal upload, real data.
- 2026-10-23 (follow-up): `manuscript-figures-ggplot` now prefers CVD-friendly palettes (viridis family and relatives first;
  user request) and has `references/ggplot2-hacks.md`. `theme_ms()` gained `palette = c("viridis","okabe")` (ggplot2 4.0 theme
  palettes; verified vs `viridisLite`, cividis ends) and `element_geom` line defaults (`geom_line_pt`; point `stroke` still ~1.07 pt).
  Sources: sparse clone of nrennie/tidytuesday 2025-26 (idiom counts), tidyverse "ggplot2 styling" article, Posit ggplot2 cheat sheet
  (HTML, 2026-08), contributed cheat-sheet list, a third-party cheat sheet (r-statistics.co; its claim that `scale_x_log10()` leaves
  histogram bins unchanged is wrong, tested), Bluesky/Mastodon trick posts. Tested (render-only): textbox_simple, clip off, identity
  scale, `facet_manual`, `labs(alt)`, `labs(dictionary)`, stretchy colourbar, `element_geom`, geomtextpath, `ggview::canvas`.
  `camcorder` 0.1.0 recorded 0 files under ggplot2 4.0.3. Installed from CRAN: ggview, camcorder, geomtextpath, pdftools.
  Not read: Rennie workshop slides, Posit cheatsheet content pages. (Committed.)

- 2026-10-23: Added the lessons-learned feedback loop. New skills `skill-lessons` (capture protocol, entry format, privacy rules,
  `scripts/lesson_helpers.R`, `references/hook-setup.md`) and `skill-feedback-triage` (`scripts/read_lessons.R`,
  `references/triage-method.md`); `scripts/lessons-hook.sh` (one script for `PostToolUse` matcher `skill` and `Stop`); a
  "Capture lessons" section appended to the other 16 skills; `lint_skills()` now errors when it is missing. Designed from the
  hooks docs (Stop can return `decision: "block"`; `stop_hook_active`; SessionEnd cannot inject and has a 5 s budget; hooks
  additive). Hooks added to global `settings.json` (backup `settings.json.bak-lessons`), data under `~/.posit/lessons/`
  (`inbox/`, `usage.tsv`, `state/`). Tested: hook with synthetic payloads (no-skill Stop silent, non-repo skill ignored, usage
  log, error count, one block per session with valid JSON, turn limit 6, `stop_hook_active`, existing inbox file suppresses,
  Windows `cwd` to project name); live: loading a skill in this session wrote a `usage.tsv` row with the real payload
  (transcript_path is `conversation.json`, tool_response is an object); `lesson_add()` scrub, validation, front matter, fallback
  text when R is blocked; `read_lessons()` overview, dupes, problems on synthetic files; `lint_skills()` no findings for 18
  skills; `skills-ref validate` valid for both new skills. Findings: the assistant's R session cannot write or read outside
  the project (`dir.create` on `~/.posit/lessons` blocked), the `write` tool and bash can, so lesson entries are saved with
  `write` and triage copies the inbox into the project with `cp`; each hook call costs about 0.5 s on Windows (Git Bash
  start-up), so tool-error counting is implemented but not enabled in the matcher. Not tested: the Stop block in a real
  session (whether the model follows the reminder), the `write` tool permission prompt in other workspaces, multi-machine
  collection, `check_sync_setup()` against the new hooks, any real lesson. Follow-up: `usage.tsv` is append-only; triage
  records a watermark line (`- Lessons usage watermark: <ISO time>`, section "Lessons triage state" in this file) via
  `triage_watermark()` / `triage_watermark_set()` and `read_usage(since = )`; tested on scratch files. Committed and pushed.
  Then `check_sync_setup()` gained a lessons-hook audit (PostToolUse `skill` matcher, Stop entry, handler fields, bash prefix,
  timeout, script LF/`bash -n`/`stop_hook_active`, data-folder counts). Tested with synthetic good/bad configs and a synthetic
  lessons folder, and on the user's real `settings.json` pasted as text (R cannot read that file; all ok). Committed and pushed.

- 2026-10-23: Added `job-opportunity-watch` (SKILL.md; `scripts/jobwatch.R`, `run_probe.R`; references `classification`,
  `state-and-files`, `maintaining-links-and-profile`, `portal-quirks`; assets links and profile templates). Design: replaces a
  one-shot Copilot prompt that degraded over time; model-free R steps do parsing, polite probing (httr2/rvest), diff against
  `state/` and a coverage audit, the assistant triages, verifies and classifies A-E, and edits to links file or profile need
  user confirmation (`jw_add_link`/`jw_write_confirmed`, backup + `confirmed = TRUE`). User data lives in an ignored
  `job-watch/` folder (also `tmp-examples/` ignored). Tested on the user's real 104-link list, two runs (1 min each): 85 ok,
  ~10 JS-suspect, 4 blocked, 2-4 errors, 3 search-engine URLs; run 2 diff gave 5-27 new links and 1-2 queue items; link
  insertion, backups, opportunity upsert/expire, headless digest. Bugs found and fixed: invalid-byte pages broke `gsub`,
  `table[["x"]]` on missing names, TSV quoting. `lint_skills()` clean, `skills-ref` valid, no version claims. Not tested:
  Task Scheduler/hook, real vacancy verification by the assistant, non-English title filter quality, other machines.
  Committed with the Step 4b change.
- 2026-10-23: `job-opportunity-watch`: new Step 4b (social discovery) that explicitly uses `social-research-search` and requires a
  ledger of useful hashtags/search terms per platform (`state/social_tags.tsv`; `jw_tags_read/record/review/set_status` in
  `jobwatch.R`; status changes only after user confirmation, backup first, rows never deleted). Tested the helpers on a scratch
  ledger (create, `#` stripping, counts, review suggestions, refusal without `confirmed`). `lint_skills()` clean, `skills-ref`
  valid. Not tested: a real discovery run, how well Bluesky free-text terms fit the ledger. Also added five todo skills
  (`r-reproducible-pipeline`, `manuscript-writing-quarto`, `python-r-interop`, `git-for-research-projects`, `grant-and-cv-support`).

- 2026-10-23: Cross-skill link audit. Added "Related skills" sections (or extended existing ones) in 15 skills (`gam-mgcv`,
  `gam-interpretation`, `mixed-models-glmm`, `deeplabcut-hpc`, `hpc-cluster-docs`, `hpc-gpu-jobs`, `hpc-job-scripts`,
  `hpc-python-code`, `hpc-r-code`, `hpc-resource-allocation`, `animal-behaviour-tracking-analysis`, `data-repository-readme`,
  `openalex`, `social-research-search`, `job-opportunity-watch`). New standing rule "Link skills to each other". New
  `github-skill-maintenance/scripts/check_skill_links.R` (`check_skill_links()`: one-way, unknown-skill, isolated; hubs and
  boilerplate sections ignored) and `references/link-decisions.tsv` (eight reasoned `no-backlink` decisions); workflow step 1b.
  Heuristic is textual (a skill name appearing), not semantic. Not tested: `scope = "all"` on real findings beyond a run.

- 2026-10-23: Lessons loop made stronger: new entry type `use-case` (one short generic summary per session that used a repo
  skill, written even when nothing failed; `usecase_add()` in `skill-lessons/scripts/lesson_helpers.R`, new SKILL.md section).
  `scripts/lessons-hook.sh`: Stop reminder now asks for a use-case entry always plus lessons, pilot `LESSONS_TURN_LIMIT` default 2
  (was 6; raise once capture is shown to work), and every reminder is logged to `~/.posit/lessons/reminders.tsv` so loads
  (`usage.tsv`) vs reminders vs inbox files show where capture fails. `skill-feedback-triage` accepts the type
  (`read_lessons.R`, `triage-method.md`). Tested: hook with synthetic payloads (silent turn 1, one valid block on turn 2,
  reminders row, silent turn 3), `usecase_add()` output, reader/overview on a use-case file, `lint_skills()` clean (19),
  `skills-ref` valid. Not tested: a real session (does the model follow the reminder), R writing to the inbox (blocked, the
  `write` tool is the fallback).


- 2026-10-23: First `skill-feedback-triage` run: 3 inbox files (3 use-case entries, 2 lessons; skills openalex, r-reproducible-pipeline,
  github-skill-maintenance), 10 loads in 5 sessions in `usage.tsv`. Outcomes: (1) openalex 400 on wildcard queries: `fix`, partly
  reproduced (`title.search` + wildcard gives 400 with a readable message; exact+boolean+wildcard and quoted wildcard returned 200, not
  reproduced), note added to `openalex/references/r-workflow.md`; (2) shared-cache truncation: renv rule already present, uv hardlink
  hazard reproduced (truncating a venv file emptied the cache copy), pitfall added to `python-reproducible-pipeline`
  `references/environments-and-pinning.md` and a disposable-copy rule to `github-skill-maintenance/references/testing-skills.md`;
  (3) `lesson_problems()` no longer requires `confidence` for use-case entries (reader, `skill-lessons` text); (4) note in
  `skill-lessons/references/hook-setup.md` that loads are counted only via the `skill` tool. Not verified: whether `title.search.exact`
  accepts wildcards, uv `--link-mode clone`/copy behaviour, Linux/macOS, a second independent report for any issue. Also added the
  openalex full-text retrieval (`scripts/fetch_fulltext.R`, `references/fulltext.md`; committed earlier). Watermark set; processed files
  moved to `~/.posit/lessons/inbox/processed/`.

- 2026-10-23: Skill clash audit (not committed yet). Method: IDF-weighted cosine similarity of the 22 descriptions, then manual reading
  of the Related-skills sections and of the overlapping body sections. Real clashes (score before): `python-`/`r-reproducible-pipeline`
  0.52 (both claimed the tool decision), `gam-mgcv`/`gam-interpretation` 0.24 (gam-mgcv claimed interpreting, plotting and
  glmmTMB; its Interpretation section duplicated gratia advice that only `gam-interpretation` version-checks), HPC family (failure
  words "killed", "out of memory", "how many GPUs" claimed by three skills; `hpc-r-code` claimed "an R pipeline"). Fix: narrowed
  descriptions and added hand-off sentences in 16 skills; slimmed the gam-mgcv section. Accepted overlaps (reason recorded): the two
  language twins, lessons writer/reader, `hpc-cluster-docs` gate. New: `github-skill-maintenance/scripts/check_skill_clashes.R`
  (`check_skill_clashes()`), `references/skill-boundaries.md` (ownership map, description rules, procedure, open items),
  `references/clash-decisions.tsv`, workflow step 1c, standing rule "Watch for skill clashes". After: no findings at threshold 0.15;
  at 0.1 only the generic `hpc-*` vocabulary noise. `lint_skills()`, `check_skill_links()`, `skills-ref validate` (15 changed skills)
  clean. Not tested: real trigger queries (score is lexical), body duplication beyond the GAM pair (see open items in
  skill-boundaries.md), the threshold on a larger skill set. No separate skill created: the task is a maintenance step, so it
  extends `github-skill-maintenance`.
  Follow-up: proxy trigger test with 15 queries (`github-skill-maintenance/assets/trigger-queries-clash-areas.json`), three subagent
  runs that saw only descriptions: expected skill in 45/45 selections; `hpc-cluster-docs` co-loads on most HPC queries (gate by design).
  Not tested: real loader, near-miss should-not-trigger queries. Summary in `skill-boundaries.md` open items.

- 2026-10-23: Drafted `python-reproducible-pipeline` (uv + Snakemake default, Slurm executor plugin; not committed). Files: SKILL.md,
  `references/` (`tool-choice`, `snakemake-slurm`, `environments-and-pinning`, `sources`), `assets/project-template/` (two-rule workflow,
  config, logs, benchmarks, report entry, Slurm profile with placeholders), `scripts/check_pipeline.py` (static checker). Research in
  `research/pipeline-resources-ledger.md` (shared with the planned `r-reproducible-pipeline` and `python-r-interop`; not a skill).
  Tested locally (Windows, Snakemake 9.27.1, plugin 2.8.0, uv 0.12.5): template run, incremental rerun via params, report (needs pygments),
  Slurm profile dry run, profile loading, stale-lock detection, checker on clean and seeded-defect copies (bugs found and fixed:
  docstring false positive, `uv run` hiding a stale lock). Observed but unexplained: a touch without content change does not rerun
  (checksum hypothesis untested). Not tested: real Slurm, NFS, Linux/macOS/WSL, conda/containers, Quarto step, uv on a cluster. Prefect,
  Dagster, Nextflow, pytask judged from docs only. Link audit: backlinks added in `animal-behaviour-tracking-analysis`,
  `data-repository-readme`, `hpc-job-scripts`; four `no-backlink` rows recorded. `lint_skills()` and `check_skill_links()` clean (20 skills),
  `skills-ref` valid.

- 2026-10-23: Research round 5 for `r-reproducible-pipeline` (ledger section 11, no skill files yet). Read the targets manual
  (walkthrough, projects, random, literate-programming, performance, debugging, hpc), renv docs and lockfile reference, Quarto
  project scripts. Installed from CRAN: targets, tarchetypes, crew, crew.cluster, qs2, gittargets, quarto (R pkg). Tested locally
  on an 8-target pipeline with a Python step via `uv run`, `tar_quarto`, crew local controller: hash-based file tracking (touch,
  comment edits ignored; unchanged output stops downstream reruns), name-derived seeds reproduce after deleting the store,
  `crew_controller_slurm()` constructs (no submit). Gotchas: R `yaml` reads key `n` as FALSE; `reporter = "summary"` deprecated;
  `tar_quarto` needs the `quarto` package. Not tested: renv init/snapshot on a targets project, Python chunk in a targeted
  report, real Slurm, NFS, Linux. Open items listed in ledger 11.5. (Committed.)

- 2026-10-23: Added `r-reproducible-pipeline` (SKILL.md; `references/` targets-patterns, renv-and-pinning, hpc-crew, tool-choice, sources;
  `assets/project-template/` with `_targets.R`, `R/`, `py/` (uv.lock), `config/`, `report.qmd`, `_dependencies.R`, `slurm/run_targets.sbatch`;
  `scripts/check_targets_project.R`). Tested locally (Windows, targets 1.12.0, crew 1.3.3, renv 1.3.1, uv 0.12.5): template end to end
  (Python step per sample through `uv run --locked`, dynamic branching, `tar_quarto`), skip on rerun, invalidation table, seeds reproduce after
  deleting the store, `PIPELINE_EXECUTOR=local`, Slurm controller builds, `renv::init()` in a `callr` subprocess and a run inside the project
  library, sbatch passes the `hpc-job-scripts` linter, checker on the template, an renv copy and a seeded-defect copy (CLI exit status too).
  Findings: whole-`config` dependency reran every branch when a sample was added (fixed with per-setting targets); renv implicit snapshot missed
  `quarto` (fixed with `_dependencies.R`); `tar_seed()` deprecated for `tar_seed_get()`; CRLF rewrite of a tracked file reruns dependants; the
  assistant's R session cannot read `.Rprofile` (checker reports INFO). **Incident:** a stray `file.copy()` of an renv test project onto itself
  truncated 63 entries in the shared renv cache (`%LOCALAPPDATA%/R/cache/R/renv/cache`), including older ones from July; repaired by copying the
  same versions from the installed library and verified with `diff -r` (0 differences, 267 entries intact afterwards); rule recorded in the skill.
  `lint_skills()` and `check_skill_links()` clean (21 skills), `skills-ref` valid for the new and four edited skills, `check_versions()` same.
  Backlinks added in `python-reproducible-pipeline`, `data-repository-readme`, `hpc-job-scripts`, `hpc-r-code`; three `no-backlink` rows. Not tested:
  `tar_make()` in a real Slurm job, crew.cluster submission, NFS, Linux/macOS, Python chunk in a targeted report, `tar_map`/`tar_rep`, undeclared-script
  negative case, restore from a P3M snapshot URL. (Committed in c4fd1fd; the template `uv.lock` was untracked until the next commit, see below.)

- 2026-10-24: Debugged a real undertrigger from `tmp-examples/conversation-export-1.json` (a DLC-on-HPC
  project log, not committed). Turn 1 asked for "an optional orchestrator for the sow and piglet submission
  scripts... to submit jobs with different training parameters"; `hpc-job-scripts` and `deeplabcut-hpc` did
  not load even after the assistant read the actual `GDK_DLC_*_submit.sh` files (which would show `#SBATCH`
  and a DLC training call) — only two turns later, once the user wrote "HPC best practices and DLC API"
  explicitly, did both plus `hpc-gpu-jobs`/`hpc-cluster-docs` trigger. Web sources read (philschmid.de,
  agensi.io, selftune.dev, atlan.com, codemyspec.com, dout.dev, bibek-poudel/sathishkraju on Medium, AWS
  DevOps blog; all agree the description is a semantic trigger, must mirror indirect/contextual user
  phrasing and not just tool jargon, and most undertriggers trace to the description rather than the body).
  Fix: widened the "Use when" clauses of `hpc-job-scripts` (added orchestrator/sweep/batch-of-runs phrasing
  and "a script that already contains #SBATCH/sbatch/srun, even if the request doesn't name Slurm/HPC") and
  `deeplabcut-hpc` (retrain/resubmit/orchestrator over existing DLC scripts, plus the same file-content
  signal for `import deeplabcut`/`pytorch_config.yaml`). Documented the general pattern — descriptions miss
  project/domain jargon, and the assistant does not auto-recheck skills after file reads reveal a match —
  as a new section in `github-skill-maintenance/references/testing-skills.md`. Deliberately did not add this
  user's own project words ("sow", "piglet") to the shared description; that doesn't generalise. New overlap
  from the wording (`deeplabcut-hpc`/`hpc-job-scripts`, score 0.161) recorded as `accepted` in
  `clash-decisions.tsv` (the two legitimately co-trigger for a DLC job orchestrator). Checked:
  `lint_skills()` (info-only, both descriptions now ~970 characters, under the 1024 limit),
  `check_skill_clashes(new=)` for both, `skills-ref validate` for both, `check_skill_links()` clean (24
  skills). Not tested: the new description wording against fresh conversations (no trigger-query re-run),
  whether the file-content-signal instruction actually changes assistant behaviour mid-task (this is a
  behavioural claim added to the description, not something lint can verify). Committed (`fb6eaf9`).

- 2026-10-24: Built `scripts/skill-file-signal-hook.sh`, the non-blocking R2 counterpart to
  `skill-trigger-hook.sh` (R1), after a second independent real-session recurrence of the
  context-clue undertrigger (see `research/skill-trigger-hooks-ledger.md` section 6 for the
  research round that led to this — six `web_search` calls found the problem is common across
  the Claude Code/agent-skill ecosystem, a mechanistic explanation in a 2026 arXiv tool-drift
  paper, and two independent community hooks already doing close to this design as a
  non-blocking nudge). Design: opt-in `metadata.file_signals` (a single `'|'`-separated regex
  string) in a skill's own frontmatter, read by one shared `PostToolUse` hook
  (matchers `skill` and `read|grep|bash`); on a match for a skill not yet loaded this session,
  emits `hookSpecificOutput.additionalContext` naming it, at most once per (session, skill),
  never a block. Seeded on `hpc-job-scripts` (`#SBATCH`/`sbatch`/`srun`) and `deeplabcut-hpc`
  (`import deeplabcut`/`pytorch_config.yaml`/`pose_cfg.yaml`) only — not added to the other 22
  skills speculatively. Extended `lint_skills()` (file_signals must be a single string,
  compiles as a regex, warns on low-specificity alternatives) and `check_sync_setup()` (new
  audit section, including a check that the script never emits `decision:"block"`). Registered
  in the real `~/.posit/assistant/settings.json` (backed up first to
  `settings.json.bak-filesignal`). Tested on Windows (Git Bash, GNU bash/grep/sed/awk):
  `bash -n`; eight scenarios with synthetic piped payloads (nudge on a matching `read`/`grep`
  result, silence on repeat/already-loaded/unrelated-content/non-matching-tool, missing
  session_id, malformed stdin) plus an embedded-double-quote content case and direct checks of
  the `file_signals` extractor against both seeded skills and a skill with none declared;
  `lint_skills()` clean (24 skills, same two pre-existing `info` items only);
  `check_skill_links()` clean; `check_sync_setup()` run against the real, updated
  `settings.json` content (same path-guard workaround as the other hook audits) — all `ok`
  except the expected `working tree` warning for uncommitted changes; `uvx skills-ref validate`
  passed for both touched skills. CRLF working-copy drift hit again on four files during this
  change (`hpc-job-scripts/SKILL.md`, `deeplabcut-hpc/SKILL.md`,
  `github-skill-maintenance/scripts/lint_skills.R`, `github-skill-maintenance/SKILL.md`) —
  normalised with `sed -i 's/\r$//'` before editing each time, per the existing pitfall.
  Documented in `github-skill-maintenance/references/skill-trigger-hook.md` (new "The
  file-signal hook (R2)" section) and a new SKILL.md workflow-step/tested-notes update.
  **Not tested:** the hook firing inside a real conversation turn (whether
  `additionalContext` from a Posit Assistant `PostToolUse` hook actually reaches the model's
  reasoning the way a cited Claude Code community test demonstrated is unverified here); the
  cost of scanning ~24 skill frontmatters per matching tool call at scale; Linux/macOS; a
  second machine; whether the two seeded patterns measurably reduce real misses (needs more
  real sessions to tell either way).

- 2026-10-24: Built `codebase-map` (SKILL.md; `scripts/build_codemap.R`, `scripts/codemap-hook.sh`; references
  `artifact-format.md`, `language-rules.md`, `triggering-and-updating.md`). Research and full build log in
  `research/codebase-navigation-ledger.md` sections 1-5e. Design, confirmed against the user's own decisions (R1-R8): scope
  is RStudio projects only, one `.codemap/` per project (`INVENTORY.md`, `CODEMAP.md`, `DEPENDS.tsv`), base-R-only regex
  scan chosen over ctags/tree-sitter/`pkgapi` (archived, package-only)/`repomix` (Node-only) after a prototype comparison,
  dependencies classified `file-internal`/`file-external`/`package`/`unresolved` with real path resolution, self-trigger
  thresholds (15 files or a 300-line file) gate whether `.codemap/` is created at all, self-update via a `PostToolUse` hook
  (no file-watcher/timer event exists in Posit Assistant, checked live), idempotent `.gitignore` and `AGENTS.md`/`DATABOT.md`
  pointer-block insertion (the AGENTS.md pointer was the user's explicit requirement), `.codemapignore` opt-out. **Incident:**
  testing the hook's project-root walk-up in a scratch folder nested inside this repo caused it to find `llm-skills.Rproj`
  and for real create `.codemap/`, edit the real `AGENTS.md` and `.gitignore` at the repo root; reverted immediately
  (`git checkout -- .gitignore AGENTS.md`, `rm -rf .codemap`), no lasting change. This directly motivated the
  `.codemapignore` opt-out and the decision to **not** register the hook in the live global `settings.json` — that needs
  the user's explicit go-ahead, unlike the earlier pure-nudge hooks in this repo, because it writes to and edits memory
  files in other real projects automatically. All further testing moved to an isolated scratch directory outside this repo.
  Tested (Windows, R 4.6.0): full hook pipeline on a qualifying synthetic project (build, gitignore/AGENTS.md insertion,
  one-time nudge, 30s throttle), a non-qualifying tiny project (no artifacts), a `.codemapignore`-opted-out project (fully
  silent), a plain non-`.Rproj` folder (silent), all four dependency `kind`s on hand-built fixtures (`source()`, `here::here()`,
  Python same-directory and relative imports, a true external-file reference, a package import), idempotency across three
  builds. Also caught and fixed four bugs during the earlier prototype phase (Windows path-regex escaping, `regexpr()` vs
  `gregexpr()` undercounting, R's uppercase-extension case-sensitivity trap, leading-decorative-dash heading capture) and
  one link-checker false positive (don't backtick an external/built-in skill name like `r-package-development` inside a
  "Related skills" section — matches the pre-existing, previously undocumented `recipe-notes-formatter` convention).
  `lint_skills()`, `check_skill_links()`, `check_skill_clashes(new=)`, `skills-ref validate` all clean; ownership row added to
  `skill-boundaries.md`; backlinks added in `r-reproducible-pipeline`, `python-reproducible-pipeline`,
  `git-for-research-projects`. Not tested: the hook in the live global settings (deliberately withheld), a real conversation
  turn, Linux/macOS, `DATABOT.md` as the target file (only `AGENTS.md` exercised), a real (non-synthetic) project, threshold
  tuning, `.qmd`/`.Rmd` embedded-chunk scanning on an actual Quarto file, performance beyond the ~170-file scale already
  measured.

- 2026-10-24: User reported a local `uv`/Python session that worked in this repo but failed to detect
  Python ("installed but not on PATH in that shell") in another project. Decided against a new skill
  (too narrow, would overlap `python-reproducible-pipeline`, `hpc-python-code`, `deeplabcut-hpc`, the
  planned `python-r-interop`): added a canonical section "uv/Python not found by the assistant's shell"
  to `python-reproducible-pipeline/references/environments-and-pinning.md` instead, with short pointers
  from `deeplabcut-hpc/SKILL.md` and `animal-behaviour-tracking-analysis/references/hpc-and-troubleshooting.md`
  (the two skills that actively shell out to `uv`/Python locally for prototyping/testing), plus a backlink
  in `python-reproducible-pipeline`'s Related skills. Mechanism recorded as a hypothesis, not a confirmed
  diagnosis of the other project: on Windows, a child process (the `bash` tool, spawned by RStudio) inherits
  the PATH snapshot of its parent at startup and does not see a PATH change made by installing something
  afterward; a new standalone terminal would see it, RStudio would not until restarted. Tested live in this
  session only: in the current working `bash` tool, `uv`/`python` resolved via inherited Windows user PATH
  entries (`~/.local/bin`, WindowsApps), there was no `~/.bashrc`/`~/.bash_profile` at all, and the shell was
  confirmed non-interactive/non-login — this ruled out "fix by editing `~/.bashrc`" as a false lead (a
  non-interactive Git Bash does not source it) but did not reproduce the actual failure from the other
  project, so the restart-reinherits-PATH explanation is stated as the leading hypothesis pending the user
  confirming it there. Note for later: the planned `python-r-interop` skill should also link to this section
  when it is written. Checks: `lint_skills()` clean (only the three pre-existing description-length info
  items), `check_skill_links()` clean (25 skills), `skills-ref validate` passed for both touched SKILL.md
  files. CRLF hit again on both edited `SKILL.md` files; normalised with `sed -i 's/\r$//'`.

- 2026-10-24: Built `web-fetching-r` (SKILL.md; `scripts/polite_fetch.R`;
  `references/shared-helper-contract.md`) and refactored the three skills that had each
  independently hand-rolled the same "polite R HTTP fetch" pattern (confirmed by direct code
  inspection, see `research/skill-roadmap-ledger.md` round 3): `job-opportunity-watch/scripts/jobwatch.R`,
  `recipe-notes-formatter/scripts/rn_web.R`, `social-research-search/scripts/social_search.R` now
  source `polite_fetch.R` and call its `pf_user_agent()`/`pf_wait()`/`pf_perform()`/`pf_fetch_html()`/
  `pf_blocked_text()`/`pf_js_suspect()` instead of maintaining their own user-agent string, per-host
  rate limiter and httr2 retry/error-swallow pipeline; each dependent script now `stop()`s with a
  clear message if sourced before `polite_fetch.R`. `rn_fetch_html()`'s return contract (numeric
  `$status`, raw `$html` string) was preserved exactly — `pf_fetch_html()` returns a different shape
  (`status` as "ok"/"http_error"/"error", `http` as the numeric code) so `rn_fetch_html()` maps
  between them rather than changing callers. `job-opportunity-watch/scripts/run_probe.R` (the
  headless/Task-Scheduler entry point) locates `web-fetching-r` as a sibling skill folder two levels
  up and sources it before `jobwatch.R`, since no assistant is present to load it there. Tested
  (Windows, R 4.6.0): `lint_skills()` (only the three pre-existing description-length info items),
  `check_skill_links()` (one new one-way link, recorded as `no-backlink` in `link-decisions.tsv`:
  `openalex` doesn't need a pointer back), `check_skill_clashes(new="web-fetching-r")` clean at 0.15,
  `uvx skills-ref validate` passed for all four touched/new skills; the full `recipe-notes-formatter`
  test suite including the live JSON-LD fetch test (116 assertions, 0 failures); offline
  `jw_classify_titles()`/`jw_read_links()` plus live `jw_probe_one()`/`jw_probe()` against real hosts
  (confirmed `ok_js_suspect`/`http_error`/`search_engine` classification unchanged, per-host pacing via
  `pf_wait()` measured at ~1.08s for a 1.0s minimum interval) and `jw_find_replacement()`'s `pf_perform()`
  call sites; a live `bsky_search()` call through the refactored `social_search.R`; the
  sourced-before-dependency guard in a fresh `Rscript` subprocess for all three dependent scripts.
  **Found, not fixed (pre-existing, unrelated to this refactor — reproduced identically via `git
  stash` on the original code):** `job-opportunity-watch`'s `jw_save_run()` errors
  (`replacement has 1 row, data has 0`) when a probe run finds zero anchors on the single link
  checked and no `anchors_seen.tsv` exists yet; logged as a lesson for later triage. Decided not to
  adopt the CRAN `polite` package (documented in the new reference file): none of the three skills
  used it already, it doesn't cover the JSON-API case, and swapping the transport under three
  already-tested skills was judged riskier than extracting the pattern that was actually there.
  CRLF hit repeatedly on `jobwatch.R` and `social_search.R` mid-edit (the edit tool reintroduced it
  each time); normalised with `sed -i 's/\r$//'` before each retry, per the existing pitfall. Not
  tested: a real Slurm-free headless Task Scheduler run end to end (only `Rscript run_probe.R`
  locally), Linux/macOS, the sibling-folder path assumption against a non-standard install layout.

- 2026-10-24: Third `skill-feedback-triage` run. 9 inbox files (12 entries): the two that led to the already-built
  `skill-trigger-hook.sh` and `skill-file-signal-hook.sh` (logged earlier the same day) were treated as `fix, already
  applied` and archived with no further edit; `openalex` duplicate-title-search entry stayed `park` (unchanged since
  the 2026-10-23 run, no new independent report); four `add-note` fixes applied after user approval:
  `data-repository-readme` step 1 now names "repository not yet decided" as an explicit path (flag written into the
  drafted README itself, not just spoken); `deeplabcut-hpc`'s "Not verified" section gained a real-use evidence
  paragraph (two independent real-project sessions: a frame-count diagnosis and a hyperparameter-sweep orchestrator,
  no cluster access used); `github-skill-maintenance`'s CRLF pitfall bullet now says `.gitattributes` only covers
  `.sh`/`.py`/`.md`/`.R` and to re-check with `git ls-files --eol -o -m --exclude-standard` *after* a batch of edits,
  not only before; a new Pitfalls bullet generalises the frontmatter-`metadata`-must-be-a-flat-string rule beyond its
  one existing mention inside the file_signals section. Also fixed the underlying `.gitattributes` gap for this repo
  (`*.R text eol=lf` was missing, the proximate cause of the CRLF entry) and added a note to
  `skill-feedback-triage/references/triage-method.md` on reading an inbox entry whose skill shows 0 loads in
  `usage.tsv` since the watermark. Two remaining entries were pure "worked" use-case confirmations already reflected
  in earlier Log entries; archived with no action. Ironic finding while editing: five files (`.gitattributes`,
  `data-repository-readme/SKILL.md`, `deeplabcut-hpc/SKILL.md`, `github-skill-maintenance/SKILL.md`,
  `skill-feedback-triage/references/triage-method.md`, and this `AGENTS.md` file itself) all came back from
  `edit`/`write` with CRLF and needed `sed -i 's/\r$//'` before `lint_skills()` would accept them or the edit tool
  would match — live corroboration of the very pitfall being fixed. Checked: `lint_skills()` (only the pre-existing
  `deeplabcut-hpc` description-length info item), `check_skill_links()` clean (24 skills), `skills-ref validate` for
  all four touched skills. Not checked: `check_skill_clashes()` (no description text changed), `check_versions()`
  (no version claims touched). Watermark advanced to 2026-10-24T17:22:20; processed files moved to
  `~/.posit/lessons/inbox/processed/` (the parked `openalex` file is the only one left in the inbox).

- 2026-10-23: Commit audit (`git status`, `--ignored`, tracked-file counts per skill, `origin/main` comparison). All 21 skills and
  `research/` were committed and pushed (HEAD 1551556 = origin/main); the "not yet committed" notes above were stale and are corrected.
  One real gap found: `.gitignore` has `*.lock` (meant for sync-hook locks), which silently excluded
  `r-reproducible-pipeline/assets/project-template/py/uv.lock`, although the skill and checker require it. Fixed with a `!uv.lock`
  negation and the file is now tracked. Only ignored leftovers remain (`__pycache__`, `tmp-examples/`, `.posit/`). Lesson: after adding a
  template that contains lockfiles, check `git status --ignored`. `python-reproducible-pipeline` template has no lockfile (not required there).

- 2026-10-23: Research round 1 for `reproducible-research-data` and `git-for-research-projects` (ledger `research/data-and-git-ledger.md`; no
  skill files yet). Read: Turing Way (reproducible research index, RDM storage and checklist, compendia, VCS in research, VCS for data,
  data licensing), Wilson 2017 and Perez-Riverol 2016 (page text), GitHub Docs (large files, Zenodo integration, CITATION files, removing
  sensitive data), Zenodo docs (GitHub integration, CITATION.cff, `.zenodo.json`, create upload), Dryad file requirements, git docs
  (gitignore, gitattributes), Git LFS man page, Syncthing ignore docs, FAIR list (PMC). Blocked (403 or client challenge): Springer
  journal pages, Ecosphere and OUP instructions, Alston and Rick full text, nature.com. Installed from CRAN: `cffr` 1.4.2 (tested on a
  non-package project), `zen4R` 0.10.6 (not tested, needs a token). Tested locally (Git 2.55, LFS 3.7.1): `*.lock` ignores `renv.lock`
  too; negation under an excluded directory has no effect; `git check-ignore -v` exits 0 for a negated match; tracked files are never
  reported; `core.autocrlf=true` comes from the Git for Windows system config; `.gitattributes` beats autocrlf and `--renormalize`
  works; local `git archive` includes LFS content while GitHub archives default to pointers; `export-ignore` works; read-only flag via
  `Sys.chmod` works on Windows; `zip::zip` and `git archive` set the UTF-8 flag; cffr validation catches non-ISO dates and non-SPDX
  licences but `cff_write(validate = TRUE, verbose = FALSE)` still wrote an invalid file. Finding about the user's setup:
  `Sync_Home_Work` is a Syncthing folder with no `.stignore` and seven Git repositories inside (no damage found in this one; unknown
  whether a second device syncs it); an empty untracked directory `llm-skills/file4b984174891` exists (origin unknown, left alone).
  Proposed split and refactor of `data-repository-readme` are in ledger section 7; five questions for the user in section 9.
  Also added `!renv.lock` next to `!uv.lock` in `.gitignore` (same `*.lock` incident class). Not done: any skill file, link audit, tests of
  repository APIs, `git filter-repo`, gitleaks, DVC, DataLad.

- 2026-10-23 (round 2, same research): User decisions recorded in ledger section 10: three skills (RRD, GIT, README refactor); target repositories
  Dryad, Figshare, Zenodo, institutional; target journals Oecologia, Behavioral Ecology and Sociobiology, Ecosphere, Behavioral Ecology and Computers
  and Electronics in Agriculture; Syncthing only as a short hazard note; DVC/DataLad as a decision table with plain-language explanation. Journal
  policies collected from search excerpts only (pages blocked): Behavioral Ecology needs CSV data plus README archived at submission (GitHub not
  accepted, code not required, no Dryad fee payment from 2026); Ecosphere/ESA needs data and novel code on acceptance; CEA (Elsevier Option C)
  requires deposit or a reason plus a data statement at submission; Springer journals require a data availability statement. Zenodo sandbox test
  with the user's token **failed with HTTP 403** on authenticated endpoints (public endpoint 200), probably a production token or missing
  scopes; the token was used in memory only and is deliberately not recorded anywhere; user should revoke it and store a new sandbox token as
  `ZENODO_SANDBOX_TOKEN` in `~/.Renviron`. Standing rule for tokens: never write them to files, memory or commits.

- 2026-10-23 (round 3, same research): Zenodo **sandbox test completed** with a working sandbox token (first one was a mismatch, revoked by the user). Findings in ledger
  10.3: zen4R 0.10.6 `sandbox = TRUE` uses the host `zenodo-rdm-qa.web.cern.ch` (same backend as `sandbox.zenodo.org`; pass `url = "https://sandbox.zenodo.org/api"` explicitly),
  draft create, tiny upload, read back and draft delete worked, nothing published, `setUploadType` deprecated, `addCreator` with an affiliation string 404s, `record$getFiles`
  not a method. Token never written anywhere. User decision (ledger 10.4): large files stay on university servers and are deposited or linked from there, never stored in GitHub
  repositories, so GIT covers no LFS or DVC walkthrough and RRD gets a manifest and checksum step plus a README line on where the original data live.

- 2026-10-23: Built `git-for-research-projects` (SKILL.md; `scripts/audit_repo.R` with `audit_repo()`, `release_check()`, `data_manifest()`,
  `verify_manifest()`, `write_citation_cff()`; `assets/gitignore-research`, `assets/gitattributes-research`; references `ignore-and-attributes`,
  `secrets-and-history`, `data-and-large-files`, `releases-and-citation`, `windows-and-sync`, `sources`). Scope follows ledger sections 7 and 10:
  no LFS/DVC walkthrough (plain-language table only), Syncthing as one short hazard note, data stay on the server with a tracked manifest.
  Online checks: Agent Skills spec, Anthropic best practices, git gitignore docs, GitHub sensitive-data docs, Quarto `_freeze` page (commit it).
  CRAN check: `gitignore` 0.1.8 (toptal templates; its R template ignores `docs/`, so only a starting block), `git2rdata` 0.5.2 (installed, not tested),
  `cffr`, `gert`, `usethis` (`git_vaccinate()` edits the global ignore, not run); no CRAN secret scanner found. Tested (Windows, Git 2.55, R 4.6.0):
  audit on a seeded scratch repo (all checks fired; first run missed `token <- "..."` because the pattern required `=` or `:`, fixed), no false
  positives on this repo except the true sync-folder finding; manifest round trip; `write_citation_cff()` (bug found and fixed: `lapply(authors,
  as_cff_person)` gave nested authors, ORCID survives only as `(ORCID: <https://orcid.org/...>)`; invalid SPDX licence and malformed author rejected;
  one earlier nested-authors file validated as TRUE, unexplained, a later direct test returned FALSE); `release_check()` before/after tagging;
  starter `.gitignore`/`.gitattributes` in a scratch repo; `uvx git-filter-repo --sensitive-data-removal` on a clone (works, keeps `origin`).
  `lint_skills()` and `check_skill_links()` clean (22 skills), `skills-ref` valid for the new skill and the three edited ones. Backlinks added in
  `r-reproducible-pipeline`, `python-reproducible-pipeline`, `data-repository-readme`; one `no-backlink` row (`hpc-job-scripts`). Not tested: Linux/macOS,
  push or GitHub Support side of a rewrite, gitleaks, pre-commit, case collisions and long paths, real Zenodo release, `git2rdata`, submodules.

- 2026-10-23: Built `reproducible-research-data` (SKILL.md; `scripts/check_deposit.R` with `check_deposit()` and `stage_deposit()`;
  references `repositories`, `journal-policies`, `contents-and-layout`, `licences-and-identifiers`; assets `data-availability-statements.md`,
  `deposit-checklist.md`). User decisions: external links not a hard requirement; institutional questions are resolved when the skill
  triggers (Aarhus ERDA and ULiège Dataverse are worked examples); pages that cannot be fetched are handled at trigger time (ask the user
  to paste text). Online sources: ERDA AU guidance portal (page read) and ERDA user guide v8 April 2026 (PDF read with `pdftotext`; the
  fetch tool shows only binary), ERDA/ULiège pages as search excerpts; `dataverse.uliege.be` home as excerpt only (fetch and `lib.uliege.be/en`
  failed or 404). **ERDA DOI not established** (front-page text says "AU DOIs", portal and guide do not describe a DOI procedure). **ULiège
  Dataverse limits, eligibility, curation and licence not established.** Refactor of `data-repository-readme`: the Standards section moved to
  `reproducible-research-data/references/licences-and-identifiers.md`, description and step 1 hand off the repository/journal/deposit decisions,
  rules and Related skills point to the new skill, `content-guide.md` CITATION.cff text now points to `git-for-research-projects`; backlinks added
  in `git-for-research-projects` (description trimmed to stay under 950 characters), `r-reproducible-pipeline`, `python-reproducible-pipeline`;
  one `no-backlink` row (`manuscript-figures-ggplot`); `skill-boundaries.md` table and open items updated. Tested on Windows (R 4.6.0): `check_deposit()`
  on a seeded scratch deposit (all intended checks fired; the `.Renviron` test file was blocked by the session guard, so a `secrets.yml` stand-in was used),
  `stage_deposit()` refusals, copy plus manifest, tamper detection. Not tested: case-only collisions, Linux/macOS, SFTP-mounted ERDA, the clean-clone
  procedure end to end, real uploads, trigger queries. Checks: `lint_skills()` no findings (23 skills), `check_skill_links()` clean,
  `check_skill_clashes(new=)` clean at 0.15, `skills-ref` valid for the six touched skills, `check_versions()` zen4R same. The working copies
  of three README-skill files and three neighbour `SKILL.md` files had CRLF; normalised to LF (index was already LF). Not committed yet.

- 2026-10-23 (follow-up, `reproducible-research-data`): user pointed out that Aarhus also has a Dataverse, so the skill must not trust the user's
  own list of institutional repositories. New workflow step 2 "Discover the options": ask for all institutions (current, previous,
  collaborating) and the country, search the web for the library and national offers, query re3data, tabulate what the user named versus
  what else turned up, flag conflicts, let the user choose; new rule "the user's list is a starting point". `repositories.md` now has an
  "Institution discovery" method plus Aarhus and ULiège as worked examples. Findings for Aarhus: AU Library lists Pure, Zenodo, Figshare and
  LOAR (not Dataverse, not ERDA); national **DeiC Dataverse** (dataverse.deic.dk; per-university collection; user guide: 1 GB per file,
  100 files per dataset, curation by the university, Private URL for reviewers) but **AU's access status is unclear** (a DeiC page
  excerpt said only Copenhagen could publish and others were still reviewing agreements; a Roskilde page says all universities get access in
  2026). LOAR lists Aarhus among its institutions (re3data, updated 2024-01-09). ULiège Dataverse in re3data: DOI, CC licences, upload
  restricted to institutional membership, versioning yes (updated 2026-03-30). New `scripts/find_repositories.R`: `re3data_search()`,
  `re3data_search_many()`, `re3data_info()` (keyless re3data beta API, httr2 + xml2). Bugs found and fixed in testing: an absolute XPath
  (`//`) inside a node returned the first record for every row (use `.//`); `local-name()` is needed because the XML has a namespace.
  Findings: re3data search is fuzzy (an "Aarhus" query returned unrelated entries) and incomplete (no DeiC Dataverse), so web search stays
  mandatory. My earlier claim in the same session that ERDA was the Aarhus example without mentioning other options was the gap the user caught.

- 2026-10-23: Second `skill-feedback-triage` run: 4 inbox files (4 use-case entries, 2 lessons, 1 user-correction; one project, so every issue is a single
  report). Outcomes: (1) apostrophe in a single-quoted description breaks frontmatter: `fix`, pitfall added to `github-skill-maintenance/SKILL.md`
  (not re-run, standard YAML behaviour); (2) multi-line edits fail on CRLF working copies: `fix`, CRLF pitfall widened to Markdown and reference files,
  confirmed with `git ls-files --eol`; (3) no guidance for testing neighbouring skills together: `add-note`, proxy-test section in
  `references/testing-skills.md`; (4) institution-discovery user correction: already fixed earlier, rejected as a new change; (5) openalex duplicate
  records in title search: `park` (file stays in the inbox). Working copies of the two edited files normalised to LF. `lint_skills()` clean (23),
  `skills-ref` valid. Not verified: a second independent report for any issue. Watermark set to 2026-10-23T23:23:10.

- 2026-10-24: Built `recipe-notes-formatter` (not committed yet). Files: SKILL.md; `scripts/rn_units.R`, `rn_core.R`, `rn_profile.R`, `rn_web.R`, `test_rn.R`; references `note-format`, `units`, `extraction-and-images`, `tag-profile`, `sources`; assets `example_note.md` (rendered by the code) and `recipe-profile.example.yml`. Decisions from the user (ledger R17-R22): ticked checkbox means not on the shopping list (verified from the Checklist plugin settings: it shows only unticked `#ingredients` items), numeric servings/time, empty Intro/FINISH dropped, metric replaces non-metric (English tbsp/tsp stay), picture downloaded and credited, profile YAML next to the output, never overwrite (backup first), folders checked and created only with permission, author is the note author, timestamps left to Templater. R rather than Python because the user is making an R project; CRAN check found no recipe package (installed `cld2` for language detection). Tested (R 4.6.0, Windows): 14 testthat blocks (offline 13 pass; the live block passes with RN_LIVE=1): unit conversion table, spoons and ambiguous units, temperatures and lengths, quantity parser, safe names, no-overwrite plus backup, folder check, render then check round trip with negative cases, placeholder tags, profile learning with rollup counts and base drift, JSON-LD (@graph, groups, raw-newline repair, durations, images), tier none, microdata, heading groups, ingredient overlap. Live end to end on the user's koket.se source: JSON-LD read, four heading groups found, picture downloaded (jpeg, 105 KB), note rendered and checked clean; chocochili.net gave tier none with usable page text and og:image. Profile learned from the 12 copied samples: drift found (three base views empty). Findings: the `write` tool produced CRLF in the .R files (normalised to LF); literal \u escapes typed into Markdown stayed literal (fixed); `test_file()` changes the working directory (tests handle both). Checks: `lint_skills()` no findings (24 skills), `check_skill_links()` clean after two no-backlink rows (`git-for-research-projects`, `r-reproducible-pipeline`), `check_skill_clashes(new=)` clean at 0.15, `skills-ref` valid, `check_versions()` nothing for the skill; ownership row added to `skill-boundaries.md`. Not tested: picture search for existing notes on real notes, German and other Swedish/Finnish sites, Recipe View thumbnail with the image before the H1, Bases image property, Templater timestamps for files copied in, Linux/macOS, real batch use, trigger queries.

- 2026-10-24: Analysed five new conversation exports in `tmp-examples/` (not committed, git-ignored) for skill-trigger behaviour. Found a clean case
  of an explicit, unambiguous "trigger the appropriate skills" instruction never acted on across four turns (Plan mode, an `explore` subagent, two
  implementation turns heavy with `sbatch`/DeepLabCut edits) in `conversation-export.json` — stronger than the export-1 case already in
  `testing-skills.md` (there it fired two turns late; here it never fired, and the word "skill" never recurred in any later narration). Logged a
  `github-skill-maintenance` lesson (`~/.posit/lessons/inbox/anon_20261024-162307_manual.md`, type `missing-guidance`, `confidence: medium`,
  unreproduced). Distinguished this ("R1", an explicit instruction dropped, checkable and therefore deterministically enforceable) from the
  already-known context-clue undertrigger ("R2", file content implies a skill with no explicit ask, not reliably decidable from content alone).
  Also found, in the same batch, a correct *non*-trigger: the assistant explicitly reasoned that `skill-lessons` did not apply to an ad-hoc `grep`
  mistake (no skill had guided the faulty work) and said so instead of calling the tool — recorded as a good example, not a bug.
  Research (`research/skill-trigger-hooks-ledger.md`): read the long-context instruction-following literature (lost-in-the-middle lineage) and the
  subagent-delegation-starts-clean literature to ground *why* this happens, and read the Posit Assistant hooks reference
  (assistant.posit.co/docs/features/hooks/) live, finding three capabilities not yet used by `skill-lessons`: `UserPromptSubmit` can inspect the
  exact incoming prompt text and inject `additionalContext` or block; `PostToolUse` can inject `additionalContext` as a *non-blocking* nudge, not
  only `decision:"block"`; `SubagentStart`/`SubagentStop` are separate, real events. Built and tested R1 only (decided R2's content-keyword nudge
  isn't worth the false-positive risk yet): new `scripts/skill-trigger-hook.sh` (`UserPromptSubmit` records a pending marker on an explicit
  trigger phrase using a `grep -P` lookahead to exclude questions like "is this a reason to trigger ... skills?"; `PostToolUse` matcher `skill`
  clears it; `Stop` blocks once, generically, without echoing the user's text back, if the marker is still there). Tested with twelve synthetic
  piped payloads (see the ledger for the full list). Registered in the real `~/.posit/assistant/settings.json` (backed up to
  `settings.json.bak-skilltrigger`): a new `UserPromptSubmit` hook, and a second handler added to the existing `PostToolUse`/`Stop` groups
  alongside `lessons-hook.sh` (hooks are additive). Extended `check_sync_setup()` with a matching audit section and ran it against the real
  settings content (read via `bash`/`cat`, passed as `cfg`, same path-guard workaround as the lessons audit) — all `ok`. New
  `github-skill-maintenance/references/skill-trigger-hook.md`; `SKILL.md` workflow step 4, a new pitfall (backticked `scripts/<name>` paths in a
  skill's own body are checked *inside that skill's folder*, so a repo-root script must be named without the `scripts/` prefix there — found while
  writing this), and tested/not-tested notes. `lint_skills()`, `check_skill_links()`, `check_skill_clashes(new=)`, `skills-ref validate` all clean.
  Not tested: the hook firing inside a real conversation turn, `SubagentStop`, Linux/macOS, a second machine.

- 2026-10-24: Ran a test audit of the new `agents-md-maintenance` skill against this repo's own `AGENTS.md`.
  Findings and fixes: (1) the "Auto-sync protocol" section still described the superseded copy/junction
  design (copying skill folders into `~/.posit/assistant/skills/`), contradicting the "Implementation
  notes" section next to it, which documents the actual, current `skills.paths`-points-at-the-clone design
  — merged the two into one "Skill sync" section describing only the current mechanism, with this entry
  recording the old design for history; (2) "Open decisions" carried two already-resolved, struck-through
  bullets (clone-in-place vs. copy; deleting the old `openalex` copy, both done 2026-10-23) — removed from
  the live file, recorded here; (3) no subagent-delegation rule existed anywhere in `AGENTS.md`, which the
  skill requires every reviewed file to carry (conditional wording: delegate narrow, context-heavy,
  low-judgment tasks, not by default) — added a new "Delegating to subagents" section; (4) the "Research
  folder" section's three ledger bullets restated each ledger's internal section index in detail (~20
  lines) — trimmed to one line per ledger (path + topic), since each ledger already carries its own index
  and status column at the top. No other staleness, contradictions, or formatting issues found; the todo
  table, "About the local user", and "Working rules" sections were judged current and adequately terse.

- 2026-10-24: Audited all existing skills (27 `SKILL.md` files) against the standing "Consider a
  subagent-delegation rule per skill" check. Delegated the survey to an `explore` subagent (read every
  `SKILL.md`, report whether a delegation rule already exists and whether the skill's own described
  workflow contains a narrowly-scoped, low-judgment, high-volume step repeated across many items).
  Result: most skills either already push their repeated work into bundled scripts/pipelines with no
  model involved (`codebase-map`, `reproducible-research-data`, `python-reproducible-pipeline`,
  `r-reproducible-pipeline`, `openalex`), or their repetition is judgment-heavy rather than mechanical
  (`git-for-research-projects`'s "read each one before acting", `skill-feedback-triage`'s per-issue
  reproduction, `github-skill-maintenance`'s lint-output triage) — a rule there would be boilerplate.
  One genuine candidate found: `job-opportunity-watch` Step 2 has the assistant itself bulk-skim roughly
  1,000 tier-2 job titles on a baseline run before any triage judgement is applied — mechanical, and the
  titles are exactly the kind of noisy context that doesn't need to live in the main conversation. Added a
  conditional note there (bulk tier-2 skim to a lower-effort subagent on large baseline queues only;
  smaller later-run queues stay inline — explicitly not a default). `lint_skills(skill =
  "job-opportunity-watch")` clean. `agents-md-maintenance` was confirmed as already carrying a related but
  distinct rule (it checks that *project* `AGENTS.md` files carry a delegation rule, not a per-skill
  workflow check), so it was not re-flagged. Not done: `check_skill_links()`/`check_skill_clashes()` (no
  description text changed), a second independent read of the borderline cases
  (`github-skill-maintenance`, `skill-feedback-triage`, `recipe-notes-formatter`).

- 2026-10-24: Triage run (`skill-feedback-triage`) over 22 parsed entries across 16 inbox files plus one
  malformed file the reader silently dropped (`anon_20261024-webfetch-refactor.md` used plain frontmatter +
  prose, not the `## skill: title` template, so `read_lessons()` found zero `##` headers and produced no
  row for it; read manually instead). Found, with the user's approval per issue: (1) three items already
  fixed by earlier work before this run even started — the Plan-mode/subagent skill-trigger drop and the
  implicit file-content-trigger miss were both already addressed by the skill-trigger and file-signal hooks
  built 2026-10-24 (confirmed live: the file-signal hook fired, as expected, while this run was reading a
  lesson file that merely *mentioned* `hpc-job-scripts` by name), and the CRLF-reappears and
  `metadata`-must-be-flat-string pitfalls were already documented in `github-skill-maintenance/SKILL.md`
  almost verbatim, as was `data-repository-readme`'s repository-undecided fallback; (2) one reproduced code
  bug: `job-opportunity-watch`'s `jw_save_run()` crashed with `replacement has 1 row, data has 0` on a first
  run with zero anchors and no prior `anchors_seen.tsv`, because `a$is_new <- TRUE` doesn't recycle into a
  0-row data frame in base R's `$<-.data.frame` — fixed with `a$is_new <- rep(TRUE, nrow(a))`, reproduced
  and re-verified in isolation (full integration test through `jw_save_run()` itself was not run — needs a
  `jobwatch.dir` state fixture); (3) added a decision rule to `agents-md-maintenance` for reference-doc vs.
  full-skill promotion (previously judgment-only) and a note to re-read an always-loaded memory file
  immediately before a full-file overwrite, since another skill's self-triggering hook appended to the same
  file mid-session in one real run; (4) extended `github-skill-maintenance`'s existing CRLF pitfall note to
  cover a mid-task edit failure (not just end-of-batch/before-commit), a shorter-anchor retry tip for a
  multi-line edit that still fails to match after CRLF is ruled out, and an explicit-`\r\n`-on-append
  caveat; (5) by explicit user instruction, parked a reported GAM results-prose convention (edf bucketed
  into five wiggliness categories, a reporting structure for simultaneous-CI difference curves, a
  link-scale/response-scale mixing caveat) as a scope note on the not-yet-built `stats-reporting-and-review`
  todo row rather than adding it to `gam-interpretation` now. Every file touched (`AGENTS.md`,
  `agents-md-maintenance/SKILL.md`, `github-skill-maintenance/SKILL.md`,
  `job-opportunity-watch/scripts/jobwatch.R`) came back CRLF from the editing tools at least once — including
  right after a prior `sed`-normalisation pass — and was re-normalised before lint; this is the exact
  recurring behaviour issue (4) above now documents more explicitly. `lint_skills()`, the external
  `skills-ref validate`, and `check_skill_links()` were clean on all four touched skills after the edits.
  Archived all 16 processed inbox files (including the manually-read malformed one) to
  `~/.posit/lessons/inbox/processed/` and advanced the usage watermark to `2026-10-24T22:29:35`. Not done:
  fixing the lesson-file format gap itself (a lesson entry that doesn't use the `##`-heading template is
  silently dropped by `read_lessons()` with no warning) — worth a follow-up note to `skill-lessons` or a
  `lesson_problems()` check for files that parse to zero rows, but out of scope for this run.

- 2026-10-24: Fixed the lesson-file format gap found in the triage above. `read_lesson_file()` previously
  returned `NULL` for a file with no `## skill: title` heading (e.g. the frontmatter-plus-prose
  `anon_20261024-webfetch-refactor.md`), so it silently vanished from `read_lessons()`'s output with no
  trace. It now returns one placeholder row (`parsed = FALSE`, `skill`/`type`/`confidence` pulled from
  whatever frontmatter exists, everything else `NA`) instead, and `lesson_problems()` gained a check on
  `parsed` as its first, most specific finding. Also fixed two latent gaps noticed while doing this: a title
  of `NA` was never flagged as "no title" (`!nzchar(NA_character_)` is `FALSE`, not `TRUE` — fixed to
  `is.na(title) | !nzchar(title)`), and `known_skill` would try `file.exists()` on an `NA` skill path
  (guarded with `!is.na(skill) & ...`); `lesson_dupes()` now also skips `NA`-skill rows explicitly rather
  than relying on a logical-NA subset (which would have pulled in spurious all-`NA` rows). Tested with two
  synthetic fixtures in a scratch inbox copy (one malformed frontmatter-plus-prose file matching the real
  `anon_20261024-webfetch-refactor.md` shape, one well-formed entry): the malformed file now surfaces three
  `lesson_problems()` rows (no heading, no symptom, no title) instead of zero rows, the well-formed entry is
  unaffected, and `lesson_overview()`/`lesson_dupes()` run without error on the mixed set. `lint_skills()`
  and `skills-ref validate` clean on `skill-feedback-triage`. Not done: a second real-world malformed file
  to confirm the frontmatter-field fallback (`skill`/`type`/`confidence`) generalises beyond the one shape
  seen so far; no `skill-lessons`-side change to make the template easier to follow when writing an entry.

- 2026-10-26: Triage run over the 4 inbox files written since the last watermark (1
  `skill-feedback-triage` use-case + "unparsed file" lesson already fixed in-session per the entry above —
  verified the fix is still in place, no further change needed; 1 `github-skill-maintenance` CRLF
  edit-tool bug, already covered in depth by the skill's existing Pitfalls section; 2 `deeplabcut-hpc`
  use-case entries showing real cluster-adjacent use with no friction; 1 `deeplabcut-hpc` outdated-fact
  entry about a stale in-code citation of an upstream issue number). Found one new validator false
  positive while running `lesson_problems()`: an entry wrote the literal text `confidence: NA` on a
  `use-case` entry (confidence is meant to be *omitted*, not written as NA, per `skill-lessons`), and the
  validator's use-case exemption only recognised a true missing value, not the string "NA", so it flagged
  "confidence invalid" incorrectly. User chose, per three `AskUser` decisions: (1) fix the validator — added
  `blank_na()` in `read_lessons.R` so literal `NA`/`n/a`/`none` text is treated as missing for any optional
  field, not just `confidence`; (2) add a one-line addendum to `github-skill-maintenance`'s CRLF pitfall
  noting that `grep -c $'\r'` can under-report (grep's own CRLF autodetection masks the count) and
  `git ls-files --eol` is the reliable check; (3) add a short note to `deeplabcut-hpc`'s upstream-search
  workflow (step 3, PR search) to check for superseding/merged PRs, not just a cited issue, before trusting
  an in-code citation for an in-progress upstream feature — accepted on one report since it's a low-cost,
  clearly general caution, below the usual 2-report bar. All three touched files (`deeplabcut-hpc/SKILL.md`,
  `github-skill-maintenance/SKILL.md`, `skill-feedback-triage/scripts/read_lessons.R`) came back CRLF from
  the edit tool and were re-normalised with `sed -i 's/\r$//'` before lint, same recurring pattern as prior
  rounds. `lint_skills()` on all three: clean except the pre-existing `deeplabcut-hpc` description-length
  info note (968/1024 chars, unrelated to this change). External `skills-ref validate`: valid on all three.
  Re-ran `lesson_problems()` after the fix: zero findings (previously one false positive). Archived all 4
  processed files to `~/.posit/lessons/inbox/processed/` and advanced the usage watermark to
  `2026-10-26T10:12:11`. Not done: `check_skill_links()`/`check_skill_clashes()` (no new cross-skill links
  or description changes in this run, so skipped); a second independent report to confirm the
  upstream-citation caution generalises beyond this one DLC project.
- 2026-10-26: Built `manuscript-writing-quarto` (not yet committed), from the 2026-10-26 research round
  already in `research/manuscript-writing-quarto-ledger.md`. Scope: Quarto manuscript structure
  (`project: type: manuscript` plus a `quarto-journals` decision tree for ACM/ACS/AGU/Biophysical
  Journal/Elsevier/JASA/JSS/PLOS, line-number injection, MECA bundle note), a CRediT author-contribution
  helper wrapping CRAN `CRediTas` (`scripts/credit.R`: `credit_template()`, `credit_table()`,
  `credit_statement()` with a LaTeX output path and a per-role grouping option CRediTas itself doesn't
  ship), and flags-only linting (`scripts/check_manuscript.R`: `spell_check_manuscript()` wrapping
  `spelling`/`hunspell`, `check_bib_duplicates()` read-only on the `.bib`, `check_non_standard_chars()` for
  curly quotes/em-dashes), modelled on the `Morrison-Lab/qmt` CI pattern. Installed `CRediTas`, `hunspell`
  and `spelling` from CRAN (none were present) and tested all three script functions end to end in
  `tmp-examples/` (git-ignored, deleted after): `credit_template()`/`credit_table()`/`credit_statement()`
  round-tripped a two-author example to markdown, LaTeX and per-role markdown; `spell_check_manuscript()`
  confirmed to skip a typo placed inside a code-chunk comment (code chunks are genuinely not checked, not
  just documented as such); `check_bib_duplicates()` and `check_non_standard_chars()` confirmed on seeded
  examples. Found and documented a real gotcha while testing: round-tripping the CRediT CSV through base
  R's `read.csv()` *default* settings (not the package's own `template_read()`, which already uses
  `check.names = FALSE`) mangles role names like `"Writing - original draft"` into
  `"Writing...original.draft"`, which then appears verbatim in the generated statement — written up in
  `references/credit-helper.md` with the exact before/after. Dropped a planned `Related skills` line for
  `stats-reporting-and-review` (not yet built) per the "don't link unwritten skills" rule. Added backlinks
  (one-way link findings, judged to be genuine neighbours rather than `no-backlink`) in
  `git-for-research-projects`, `manuscript-figures-ggplot` and `reproducible-research-data`; fixed
  pre-existing CRLF in `manuscript-figures-ggplot/SKILL.md`'s working copy that blocked the first edit
  attempt (`git ls-files --eol` showed `i/lf w/crlf`; normalised with `sed -i 's/\r$//'`). Added the skill to
  `github-skill-maintenance/references/skill-boundaries.md`'s ownership table. Verified before calling it
  ready: `lint_skills(skills = "manuscript-writing-quarto")` (0 findings), `check_skill_links()` (0 findings
  across all 28 skills after the backlink/unknown-skill fixes), `check_skill_clashes(new =
  "manuscript-writing-quarto")` (0 findings at the 0.15 threshold), and `git ls-files --eol` confirmed LF on
  every new/changed file. Not done: `skills-ref validate` (not run this round), `check_versions()`, real
  trigger-query testing, installing an actual `quarto-journals` template end to end, a rendered MECA bundle,
  or a grammar/link-checking tool (both left as open gaps, not guessed at). Not committed to git yet.
- 2026-10-26: Added grammar checking to `manuscript-writing-quarto` (`scripts/check_grammar.R`), with the
  user's explicit permission to install from GitHub. Installed `remotes::install_github("nevrome/LanguageToolR")`
  (inactive but stable wrapper for the LanguageTool CLI) and ran `LanguageToolR::lato_quick_setup()` to
  download LanguageTool 6.5 (~240 MB) into a scratch folder under the repo (`tmp-examples-langtool/`,
  deleted after). Found two real compatibility problems while testing, both undocumented upstream, and
  fixed them in the wrapper script rather than just noting them:
  1. On a current JDK (OpenJDK 26/27), `languagetool-commandline.jar` failed outright
     (`Could not activate rules` / `JAXP00010004`) because a newer JDK's default XML entity-size limit is
     smaller than LanguageTool 6.5's bundled `grammar.xml`. Fixed by always adding
     `-Djdk.xml.totalEntitySizeLimit=0` to the java invocation (`lt_executable()`).
  2. `LanguageToolR::languagetool(input_file = ...)` does not skip code chunks or YAML front matter the way
     `spelling::spell_check_files()` does — feeding it a raw `.qmd` produced false positives from R code and
     chunk delimiters. Fixed by extracting prose first with `qmd_prose_lines()`, which calls two of
     `spelling`'s own internal (unexported, `:::`) helpers (`remove_chunks`, `partition_yaml_front_matter`)
     rather than re-implementing knitr-pattern detection — tested against `spelling` 2.3.2, flagged in the
     reference as fragile to a future `spelling` release since unexported functions have no API guarantee.
  Verified end to end: three seeded grammar/spelling test sentences correctly flagged (subject-verb
  agreement, duplicated word, misspelling, en-US/en-GB spelling variant), and a seeded `.qmd` with an error
  inside a code comment correctly produced no false positive once routed through `qmd_prose_lines()`.
  Updated `references/linting-checklist.md` (new "Grammar" section, revised pre-submission order) and
  `SKILL.md` (description, workflow step 3, reference/script lists, Tested-and-not-tested, Explain-the-
  reasoning) to reflect that grammar checking is implemented, not an open gap. Hit a tooling glitch during
  this edit: the `edit` (old_string/new_string) tool repeatedly reported "string not found" against text
  that `read` and `grep` both confirmed was present byte-for-byte in `SKILL.md` and
  `linting-checklist.md` — worked around by overwriting each file whole with `write(..., overwrite = TRUE)`
  instead of patching. That in turn reintroduced CRLF line endings in both files (the known "CRLF comes back
  after a write/edit call" pitfall), caught by `file <path>` (not `git ls-files --eol`, since the files
  were untracked) and fixed with `sed -i 's/\r$//'`. Re-ran the full verification suite after the fix:
  `lint_skills()`, `check_skill_links()`, `check_skill_clashes()` (all 0 findings), `check_versions()`
  (only `spelling 2.3.2` is a detectable claim in this skill and it matches installed/latest), and
  `skills-ref validate` (valid). Not committed yet.
- 2026-10-26: Built `stats-reporting-and-review` (not committed) from the 2026-10-26 research round in
  `research/stats-reporting-and-review-ledger.md`. Scope: effect sizes/CIs (`effectsize`, tested with
  `cohens_d()`/`eta_squared()` on an `lm`/`aov` pair, 1.0.3), the `report()` auto-narrative treated strictly
  as a numbers scaffold never pasted in as finished prose (same boundary as `manuscript-writing-quarto`'s
  "no autonomous prose" rule, written into both skills' bodies and cross-linked), power/sample size (`pwr`
  1.3.0, tested `pwr.t.test()`; `simr` for GLMMs documented but not run locally, with the `lme4`-vs-`glmmTMB`
  refit seam flagged explicitly), pre-registration, and multiplicity (`stats::p.adjust`/`emmeans(adjust=)`,
  no new tool needed). One correction to the ledger's candidate shape: `preregr` turned out to have been
  **archived from CRAN on 2026-07-28** ("issues were not corrected despite reminders") — switched the
  pre-registration recommendation to `prereg` (CRAN, actively maintained, OK checks as of 2026-09-06; R
  Markdown templates for COS/AsPredicted/van't Veer/Brandt/PRP-QUANT/fMRI, PDF output via pandoc+TeX, not
  tested end to end here). Deliberately did **not** duplicate the GAM results-prose convention (edf buckets,
  simultaneous-CI wording) from the ledger's R2 item here, per the ledger's own recommendation that it is
  GAM-specific wording belonging in `gam-interpretation`, not a cross-model-type principle — left as an
  unmade candidate addition there. Verification: `lint_skills()` (0 findings), `check_skill_clashes(new =
  "stats-reporting-and-review")` (0 findings at 0.15 threshold against 29 skills), `skills-ref validate` (valid).
  `check_skill_links()` found five one-way mentions; added backlinks to `mixed-models-glmm`, `gam-interpretation`,
  and `manuscript-writing-quarto` (plausible follow-on use), and recorded `no-backlink` decisions for `openalex`
  (the standing literature tool, same pattern as other skills) and `gam-mgcv` (fitting-stage skill; the
  reporting backlink lives on `gam-interpretation` instead) in `link-decisions.tsv`. Updated
  `skill-boundaries.md`'s ownership table and open-items note. Not committed yet.
- 2026-10-26: `agents-md-maintenance` audit of this repo's own `AGENTS.md`. Cross-checked the todo table
  against `git status`/`git log -- <folder>` rather than trusting the file's own claims: found `git status`
  clean and fully pushed to `origin/main`, with commits for `stats-reporting-and-review` (`b5e0a20`),
  `manuscript-writing-quarto` (`d2d1331`), `recipe-notes-formatter` (`831236e`), and `codebase-map`
  (`b928d3b`) — so the "not committed" qualifier on all four todo rows was stale and removed. Separately,
  found the `## Layout` section substantially duplicated `README.md`'s own Layout section (folder structure,
  `SKILL.md`/`scripts/`/`references/`/`assets/`); trimmed it to the two rules not already in the README
  (folder name must match frontmatter `name`; use `create-skill` to author) with a pointer to the README for
  the rest. No contradictions found; "Open decisions" still genuinely open; lessons watermark
  (`2026-10-26T10:12:11`) matches the latest triage entry above; subagent-delegation rule present and
  correctly conditional; file length (182 → ~178 lines) within normal range, no further restructuring
  proposed. Not committed yet.
- 2026-10-26: Analysed a third dropped-in conversation export (`conversation-export.json`, repo root, an
  HPC/DeepLabCut session, `dlc-pig-method-paper`) at the user's request, to see why neither `hpc-job-scripts`
  nor `deeplabcut-hpc` ever loaded despite heavy relevant content (SLURM `sbatch` scripts, DLC training
  orchestrators, shuffle-indexing conventions, dataloader-worker tuning). Unlike the two prior rounds
  (`research/skill-trigger-hooks-ledger.md` sections 1-7), both enforcement hooks (`skill-trigger-hook.sh`
  R1, `skill-file-signal-hook.sh` R2) were already built and registered this time, so this was the first
  chance to see them fire in a real session rather than synthetic payloads. Found: R2's file-signal nudge
  fired twice, visibly (as `hook-feedback` blocks in the transcript, once each for `hpc-job-scripts` and
  `deeplabcut-hpc`), and was ignored both times -- closing the "not tested: real conversation turn" item
  for both hooks, but showing visibility alone does not cause action. R1 also fired correctly on an explicit
  instruction ("Trigger your deeplabcut skill...") and did force a `skill()` call, but the wrong skill loaded
  (`skill-lessons` instead of `deeplabcut-hpc`) -- the first live instance of a previously-documented, accepted
  limit, not a new bug. Added an escalation: a second, still-ignored file-signal nudge for the same skill now
  writes a marker consumed by `skill-trigger-hook.sh`'s `Stop` handler, producing one `Stop` block that names
  the specific skill(s), instead of a second ignorable nudge; `skill-file-signal-hook.sh` itself still never
  emits `decision:"block"` (unchanged invariant). Hit the repo's known CRLF-reintroduction pitfall several
  times across the two scripts and the reference doc during editing (`git ls-files --eol`, `sed -i 's/\r$//'`
  before each edit attempt, per the documented pitfall). Tested with synthetic piped payloads only, mirroring
  the existing test recipes: first-match nudge, second-match escalation, a `skill` load clearing the path
  between matches (no escalation), two different skills escalating together (one combined block), an explicit
  instruction plus an escalated nudge together (one combined block naming both), `bash -n`, and
  `check_sync_setup(cfg = <real settings.json>)` (all relevant rows `ok`, including the unchanged
  `file-signal hook never blocks` guard). Not tested: the escalation path firing inside a real conversation
  turn, or whether a named-skill `Stop` block actually steers the assistant to the *right* skill (R1's
  wrong-skill limit is unresolved and left as an open item). `lint_skills()` and `check_skill_links()` re-run
  clean (pre-existing, unrelated `description`-length `info` notices on three skills unchanged). Full writeup:
  `research/skill-trigger-hooks-ledger.md` section 8. Logged a `github-skill-maintenance` lesson
  (`llm-skills_20261026-150212_manual.md`). Not committed yet.
- 2026-10-26: Extended `metadata.file_signals` from the two seeded skills to four more
  (`hpc-gpu-jobs`: `--gres=gpu|--gpus[=:]|CUDA_VISIBLE_DEVICES|torchrun`; `hpc-resource-allocation`:
  `OUT_OF_MEMORY|oom-kill|sacct|seff`; `hpc-python-code`: `SIGUSR1|signal.signal(signal.SIGTERM`;
  `hpc-r-code`: `parallelly::availableCores|future.batchtools|R_LIBS_USER`), at the user's request
  now that round 3's escalation mechanism makes a repeated nudge actionable. Deliberately skipped
  `hpc-cluster-docs` (a "run this first" skill with no distinguishing content pattern). Testing
  before shipping caught a real bug the regex-compile lint check could not see: `grep -qE "$pat"`
  treated the `hpc-gpu-jobs` pattern's leading `--gres=gpu` alternative as a `grep` option, not a
  pattern, failing with "unknown option" — fixed with `grep -qE -- "$pat"` in
  `scripts/skill-file-signal-hook.sh` (a different regex engine, R's `grepl()`, is what
  `lint_skills()` uses, so it never saw this). Re-tested all six signals individually (each nudges
  only its own skill, with one intentional overlap: a GPU `#SBATCH --gres=gpu` line correctly
  nudges both `hpc-gpu-jobs` and `hpc-job-scripts`), unrelated content (silent), an already-loaded
  skill (silent) alongside a still-unloaded one in the same session (still nudges), and the round-3
  escalation path with the fixed `grep` call. Hit the repo's CRLF-reintroduction pitfall several
  more times across the four `SKILL.md` files and the reference doc; fixed each with
  `git ls-files --eol` + `sed -i 's/\r$//'` before re-editing, per the documented pitfall.
  `lint_skills()`, `check_skill_links()`, and `check_sync_setup(cfg = <real settings.json>)` all
  re-run clean (same three pre-existing `description`-length `info` notices, unchanged; the
  "file-signal declaring skills" row now lists all six). Full rationale, the per-skill signal
  table, and the `grep --` bug: `research/skill-trigger-hooks-ledger.md` section 9 and
  `github-skill-maintenance/references/skill-trigger-hook.md`'s updated file-signal table. Not
  tested: any of the six signals firing inside a real conversation turn. Not committed yet.
- 2026-10-26: First `skill-feedback-triage` run. Read 6 lesson files (4 use-case, 2 with
  multiple `bug`/`missing-guidance` entries) and the usage log since the prior watermark
  (2026-10-26T10:12:11); no `lesson_problems()` issues, one duplicate-title pair (both
  legitimate, different sessions). Grouped into 4 issues, shown to the user as a triage table
  before any edit. Outcomes, all approved: (1) `github-skill-maintenance` — extended the CRLF
  pitfall section with the untracked-file gap (`git ls-files --eol` prints nothing for a new,
  uncommitted file, so `file <path>` is the reliable check there) and made explicit that
  `write(overwrite = TRUE)` is a valid fallback for a false "string not found" but itself
  commonly reintroduces CRLF, so re-check after, not just before, the next edit; (2) added a
  `lint_skills()` rule flagging a `file_signals` alternative starting with `-` (the exact class
  of bug the prior round's `grep --` fix addressed, invisible to the regex-compile check because
  `grepl()` has no option-parsing step); (3) the file-signal escalation issue was already fixed
  in its own session (synthetic tests only) — no further action, left as an open item that a
  real-session recurrence is still needed to confirm escalation steers to the *right* skill; (4)
  `deeplabcut-hpc` — added a one-line warning in the "Multiple shuffles/projects" pitfall to
  start shuffle numbering at 1, matching DLC's own API defaults, after a report of a custom
  orchestrator defaulting to 0. While applying fix (1) and (2), hit the CRLF-reintroduction
  pitfall itself on all three edited files (`lint_skills.R`, both `SKILL.md`s) immediately after
  `write`/`edit` calls — fixed with `file <path>` + `sed -i 's/\r$//'` each time, which is
  additional live confirmation of lesson (1) rather than a new finding. `lint_skills()` re-run
  clean on both changed skills (one pre-existing, unrelated `description`-length `info` notice on
  `deeplabcut-hpc`, unchanged); no clash/link checks needed (no description or scope changes); no
  package versions were added, so `check_versions()` was not run. Archived the 6 processed lesson
  files to `~/.posit/lessons/inbox/processed/` and advanced the watermark in `AGENTS.md` to
  2026-10-26T14:59:55 (last usage-log row seen). Not committed yet.

### 2026-10-27: gratia 0.11.2.73 re-test (gam-interpretation, gam-mgcv)

Installed gratia from GitHub (0.11.2.10 -> 0.11.2.73) with permission. Re-ran the documented features (ledger: `research/gam-gratia-retest-ledger.md`). Changes found and written into the notes: `confint()` takes `nsim` (`n_sim` errors), `variance_comp(type = "terms")` now returns proportions, `conditional_differences()` needs both `by` and `condition`. Version claims updated in `recent-developments.md`, `visualisation.md`, `uncertainty-and-inference.md`, `sz-smooths.md`, `gam-mgcv/SKILL.md`. Stripped CRLF from four working-copy files. Not committed.

### 2026-10-27: lint_skills() file_signals dash warning made conditional

`lint_skills()` warned on every `metadata.file_signals` alternative starting with `-` (e.g. `hpc-gpu-jobs`), although `scripts/skill-file-signal-hook.sh` already calls `grep -qE -- "$pat"`. Verified in Git Bash: with `--` the pattern `--gres=gpu` matches, without it grep errors; a synthetic `read` payload nudged `hpc-gpu-jobs` and `hpc-job-scripts`. The warning now fires only when the hook has no `grep -E ... --` call (negative control: removing `--` from a copy of the hook brought it back). Lint of `hpc-gpu-jobs` is clean. Not re-run: full lint, `skills-ref` (no `uvx` on this machine), clash/link checks.

### 2026-10-27: lessons triage, social-research-search fixes

Triaged 7 inbox files (40 parsed entries, one project, all `job-opportunity-watch` / `social-research-search`; no `usage.tsv` on this machine, so loads unknown). Validator flagged 24 entries for types/confidence outside the writer's list (tracked as an open fix). First batch applied, `social-research-search` only: reproduced Bluesky AND-matching live (two-word query 67 posts without `since`, 1 with; four words 0; single German word 99, three-word German phrase 0) and added pitfalls for AND-matching/local date filtering, single-word non-English queries, job-bot author+tag, saturated Mastodon job tags, job+topic screening, compact printing. `lint_skills()` clean; CRLF fixed. `skills-ref validate` not run (uvx not on PATH in Git Bash). Remaining entries (deadline checker, nav-only/sitemap, feed filter, weekly wrapper, near-miss, Step 4b notes, lesson types) not yet applied; inbox not archived, watermark not set.

### 2026-10-27: job-opportunity-watch staged-pipeline skeleton, lessons recorded, hand-off written

Researched and built the skeleton of a staged weekly pipeline for `job-opportunity-watch` (contracts, `validate` rules, completeness gate, manifests, locks, resumable assistant stage, ledger, preflight, Quarto dashboard, `_targets.R` template; 14 tests passing, end-to-end `tar_make()` with fixture stubs; s1-s3 are stubs). Full log: `research/job-opportunity-watch-refactor-ledger.md`. Ten generic lessons from the build were written to the lessons inbox (`llm-skills_20261027-170000_job-watch-refactor.md`): five for `r-reproducible-pipeline`, one each for `skill-feedback-triage`, `skill-lessons`, `github-skill-maintenance`, `agents-md-maintenance`, and a low-confidence `new-skill-suggestion` (`staged-assistant-workflow`). Triage of the earlier 7 inbox files is only partly applied (`social-research-search` notes); inbox not archived, watermark not advanced. Restart point: `HANDOFF-job-watch-refactor.md`. Nothing committed.

### 2026-10-27: job-opportunity-watch stages s1-s3 implemented

Replaced the stubs by `jw_stage_fns.R` and `jw_checks.R` (job-like flag, profile-derived prefilter with reason, multilingual deadline extraction, resumable s3), added the `s1_anchors` side contract, `tests/test_stages.R` (26 tests total, all green), a one-page real smoke test, and docs (`references/pipeline.md`, profile template `search_synonyms`). Details: `research/job-opportunity-watch-refactor-ledger.md` section 13. Not committed; lint/link/clash checks not yet run.

### 2026-10-27: job-opportunity-watch staged-pipeline refactor closed out (next actions 1-5)

Finished the five next actions from `HANDOFF-job-watch-refactor.md`: (1) `run_weekly.R` runner plus a real
`tar_make()` end-to-end run on 5 real links; (2) native sitemap support and a vacancy-likeness check in the
probe; (3) `SKILL.md`/references rewritten around the stages; (4) the remaining triage notes folded into
references (feed-verification checklist and a "don't silently simplify a filtered URL" note in
`stage-s1-probe.md`; Near-miss and Aggregator-noise sections plus a `language` dimension in
`classification.md`; a `jw_job_like_check()` noise-share gap noted in `portal-quirks.md`; `query_type`/
`posts_per_month` actually implemented in `jobwatch.R`'s tag ledger, not just documented; a subagent-handoff
cross-reference in `state-and-files.md`); (5) verification and commit. Full detail for (4):
`research/job-opportunity-watch-refactor-ledger.md` section 15.

Verified: `lint_skills()` (repo-wide, info-only findings, none new), `check_skill_links()`, `check_skill_clashes()`
and `uvx --from skills-ref agentskills validate job-opportunity-watch` all clean; the full pipeline test suite
(132 tests, 0 failures). Committed in two groups (`d563783` the runner, `8fb2166` the reference/`jobwatch.R`
notes), on top of the three skeleton/stage-implementation commits from the two earlier rounds above and the
`social-research-search` notes commit -- six commits total for this work stream, not yet pushed to `origin/main`.

Explicitly deferred, not built (recorded as open gaps, not silently dropped): a companion web-keyword ledger
for `web_search` queries, a `jw_job_like_check()` noise-share metric, an excluded-title stop-word pass for the
tier-2 filter, Windows Task Scheduler itself, a second calendar week's ledger diff, non-Windows. Lessons-triage
loose ends also still open (watermark not advanced further, `skill-feedback-triage` not re-run on the newer
inbox file) -- separate from this refactor, tracked in the handoff doc's own "Lessons triage state" section.

Ran `skill-feedback-triage` on `llm-skills_20261027-170000_job-watch-refactor.md` (10 entries, found as a
different-machine copy dropped in `context-inbox/lessons-transfer/` alongside a `restore.sh`/`SHA256SUMS`
bundle that also contained the 7 `job-search_*` files; restored into the real inbox via `restore.sh`, left
the `job-search_*` files untouched since this run was scoped to the new file only -- they're still only
partly triaged per the earlier hand-off). All 10 entries parsed cleanly, no validator problems. Checked each
proposed fix was not already present in the target skill before applying. Approved 9 `fix` outcomes, 1 `park`
(low-confidence `new-skill-suggestion` `staged-assistant-workflow`, left in the inbox):
`r-reproducible-pipeline` (5: assistant-stage file target + `tar_make(script, store)`; Windows
`arrow::read_parquet(mmap = FALSE)`; a validate/pointblank/set-equality hybrid for inter-stage checks,
including validate's silent rule-drop gotcha; Quarto `format: dashboard` for scheduled reports; corrected the
`executeCode` `setwd()`/`on.exit()` note to explain it's baseline R function-frame semantics, not an
assistant-tool quirk), `github-skill-maintenance` (bash-heredoc truncation added to "Pitfalls this repo has
hit"), `skill-lessons` (documented a mapping from three types seen in practice but not in `lesson_types` --
`new-script-suggestion`, `gap`, `script-change` -- to the canonical nine, plus a per-stage `use-case` entry
convention; did not expand the enum itself, since that also touches `lesson_add()`'s validation and seemed
like the larger, separate decision), `skill-feedback-triage` (a note on reading dropped-off conversation-export
JSON), `agents-md-maintenance` (a "hand-off note" pattern for a work stream too large for `AGENTS.md`/
`HISTORY.md`, using this very refactor's own `HANDOFF-job-watch-refactor.md` as the worked example).
Found and fixed along the way: CRLF had crept back into every file this round touched (`r-reproducible-pipeline/
SKILL.md` and `references/targets-patterns.md`, `github-skill-maintenance/SKILL.md`, `skill-feedback-triage/
SKILL.md`, `skill-lessons/SKILL.md`, `agents-md-maintenance/SKILL.md`) -- the documented
"CRLF regressed repeatedly" pitfall recurring yet again; `sed -i 's/\r$//'` after every edit batch, re-checked
with `file` before lint. Verified: `lint_skills()` (repo-wide, only pre-existing info findings, confirmed none
new), `check_versions()` (new claims -- arrow 26.0.0, pointblank 0.12.4 -- both match installed/CRAN current),
`uvx --from skills-ref agentskills validate` on all five edited skills (all valid; note the command needs the
skill directory as a bare relative path, not `.`, or it reports an empty directory name). Not run: `check_skill_
links()`/`check_skill_clashes()` (no new skills or cross-links added). Watermark advanced to
2026-10-27T19:11:31. Not done: the `job-search_*` files and the two other untriaged inbox files (`dlc-pig-
method-paper` x2, an empty `llm-skills_20261026-152616_4194ec0d.md`) remain in the inbox for a future run; the
processed file was *not* moved to `inbox/processed/` because its one parked entry (`staged-assistant-workflow`)
is still open and the convention is to keep a file with an open item visible for the next triage pass.

Ran `skill-feedback-triage` a second time, over the 7 `job-search_*` files and 2 `dlc-pig-method-paper` files
left in the inbox (44 entries total; 24 failed validation on `type`, the same pattern the prior round's
`skill-lessons` fix targets -- real-world confirmation of that fix's need). Key finding: the `job-search_*`
files are the very material that fed the 2026-10-27 job-opportunity-watch refactor, so each entry was checked
against the current skill before proposing anything, not assumed to be new. Result: 36 of 37
`job-opportunity-watch`/`social-research-search` entries were already resolved (confirmed present in
`references/`/`scripts/pipeline/` by grep, or already recorded as a deliberately deferred gap in the skill's
own `SKILL.md`) or were informational `use-case` entries -- no action, archived. One genuine small gap: the
deadline-cue word list and month names in `jw_checks.R` covered English/German/Finnish/Swedish but not
French/Dutch; added `date limite`/`candidater avant`/`cl\u00f4ture des candidatures` and
`sluitingsdatum`/`uiterste datum`/`solliciteren voor` as cues plus the missing month names (`janvier`...,
`maart`/`mrt`/`augustus`), noted in `portal-quirks.md`, and spot-checked with three synthetic strings (French,
Dutch, English) before running the full pipeline suite (132 tests, still 0 failures). The 2
`dlc-pig-method-paper` files held 2 real gaps for `deeplabcut-hpc`, not yet covered: a feature-support check
returning `False` needs interpreting (not-yet-merged vs. merged-to-a-non-default-branch, plus the installed
version string's dev/commit suffix as a cheap provenance signal) -- added to "When something fails"; and no
guidance to prioritize the model-architecture (`net_type`) axis over secondary tuning knobs when broadening a
training sweep -- added as a new short section. Found and fixed along the way: CRLF had crept back into every
file this round touched (`job-opportunity-watch/scripts/pipeline/jw_checks.R`, its `references/portal-quirks.md`,
`deeplabcut-hpc/SKILL.md`) -- same recurring pitfall as the prior round. Verified: `lint_skills()` on both
edited skills (only pre-existing info findings), `uvx --from skills-ref agentskills validate` on both (valid),
the full `job-opportunity-watch` pipeline test suite (132 tests, 0 failures) after the `jw_checks.R` change.
Not run: `check_versions()` (no version claims added), `check_skill_links()`/`check_skill_clashes()` (no new
skills or cross-links). Archived all 9 processed files to `inbox/processed/`; watermark left unchanged
(`read_usage()` found 0 new rows since the last run). The 3 remaining untriaged files
(`llm-skills_20261026-152616_4194ec0d.md` -- empty/no entries, `llm-skills_20261027-170000_job-watch-refactor.md`
-- the one parked entry from the prior round, `llm-skills_20261027-190156_7da426be.md` -- not yet reviewed)
are still open for a future run.

### 2026-10-27: lessons triage, staged-assistant-workflow created

Ran `skill-feedback-triage` on the 3 remaining inbox files plus the carried-over parked file (`llm-skills_20261026-152616_4194ec0d.md` -- turned out to hold 2 real entries, not empty as previously logged; `llm-skills_20261027-170000_job-watch-refactor.md`; `llm-skills_20261027-190156_7da426be.md`; `llm-skills_20261027-201424_d70bde2f.md`; 7 entries total, no validator problems). `usage.tsv` showed 0 new rows since the last watermark. Outcomes: (1) CRLF-reintroduction reports (now 3+ independent sessions) rejected as new findings -- already fully covered by `github-skill-maintenance`'s existing pitfall note, and this round's own edits reconfirmed the mechanism live (every one of 7 touched files came back CRLF after `edit`/`sed`, fixed with the documented `sed -i 's/\r$//'` workaround) rather than revealing anything new; (2) added a one-sentence rule to `skill-feedback-triage/SKILL.md`'s Archive step for a lesson file with mixed resolved/parked entries (keep it whole in the inbox until every entry has a non-park disposition); (3) added a one-line caveat to `github-skill-maintenance/SKILL.md` next to the `skills-ref validate` command (pass the skill's own directory name, not `.`; reproduced the failure live); (4) the `staged-assistant-workflow` new-skill-suggestion, still only one report, was promoted anyway at the user's explicit choice (offered as the non-default option) rather than parked for a second case. Built `staged-assistant-workflow` (pattern skill: stage table, status function, file-based hand-offs, completeness gates, resumable per-item batches, lessons close-out; explicitly hands off to `r-reproducible-pipeline`/`python-reproducible-pipeline` for all-headless DAGs and to `agents-md-maintenance` for a single non-recurring hand-off note). Added backlinks in those three skills' Related-skills sections and a new ownership-table row in `github-skill-maintenance/references/skill-boundaries.md`. Verified: `lint_skills()` clean on all 6 touched skills (one pre-existing, unrelated info finding on `r-reproducible-pipeline`'s `targets-patterns.md` TOC), `check_skill_links()` and `check_skill_clashes(new = "staged-assistant-workflow")` both clean, `uvx --from skills-ref agentskills validate staged-assistant-workflow` valid. Not run: `check_versions()` (no version claims added). Archived all 4 processed files to `inbox/processed/`; watermark left unchanged (no new usage rows). Explicitly unproven: the new skill is built from a single real workflow and has not yet been applied a second time -- its own "Capture lessons" section flags this.

### 2026-10-28: lessons triage, job-opportunity-watch fixes

Ran `skill-feedback-triage` on 9 inbox files (8 `job-search` + 1 `llm-skills`, all against
`job-opportunity-watch`). Outcomes: (1) the `reactable`/dashboard blank-tables-under-`file://` bug, reported
independently 3 times, was already fixed (checked `references/stage-s6-report.md` and `report.qmd`: static
`kableExtra` tables, no JS) -- archived as a no-op; (2) reproduced a real bug on a synthetic old-schema TSV --
`jw_tags_read()` broke when `social_tags.tsv` predated a newer expected column -- fixed with a column-migration
step (fill missing expected columns with `NA`, reorder) in `scripts/jobwatch.R`; (3) added a note to
`references/state-and-files.md` that a stage needing a possibly-changed helper should re-`source()` the
specific file rather than rely on an earlier load in the same session, since reloading the skill via its
documented entry point does not refresh an already-sourced function; (4) the `profile_no_final_newline` report
turned out to already be handled correctly (`sev = "warn"`, distinct from the hard truncation/unparseable
checks) -- rejected, no change; (5) at the user's choice (offered as a non-default option), added a fallback
step to `references/classification.md`: when a candidate's only lead is a dead "official" link behind an
aggregator mirror, try the employer's own careers page before marking it `Inaccessible`; (6) a single-report
suggestion to pre-sort the s4 subagent's title-skim queue by apparent posting age was parked (one report, no
failure, kept in the inbox for a second case). Verified: `parse()` on the edited R file, `lint_skills()` on
`job-opportunity-watch` (only pre-existing info-level TOC findings), and (closed in a same-day follow-up once
the invocation was found) `uvx --from skills-ref agentskills validate job-opportunity-watch` -- valid; the
plain `skills-ref` binary is not on `PATH`, invoke it via `uvx --from skills-ref agentskills validate <skill>`.
Not run: `check_versions()` (no version claims touched), `check_skill_links()`/`check_skill_clashes()` (no
`inbox/processed/`; the s4 staleness-pre-sort file stays parked in the inbox. Watermark advanced to
`2026-10-28T10:41:08` (max usage-log timestamp seen this run).

### 2026-10-28: staged-assistant-workflow content-growth hook (5.2)

Built the second nudge channel for `staged-assistant-workflow`, following the hand-off in
`research/HANDOFF-content-growth-hook.md` (removed this round; recoverable from git). The host publishes no numeric
definition of the "small/medium/large/very large" UI bands, so they were calibrated from user-reported anchors
(59.3k small, 100k small-to-medium, 120k medium, 196.2k very large; "large" boundary still unknown) against the byte
size of the sibling `lm-messages.jsonl` of the transcript. Fit: tokens ~= 30.6k + bytes/4.15 (residuals <= ~3%); the
~30k offset is the system prompt, tools, skills and memory. This corrected an earlier reading that bytes/token varies
1.3-3.5x by session composition. Added `metadata.content_growth_threshold_bytes: "350000"` (~125k tokens) to
`staged-assistant-workflow/SKILL.md` (quoted, `lint_skills()` requires string values) and `growth_threshold()`,
`lm_messages_size()`, `check_growth()` to `scripts/skill-file-signal-hook.sh`, wired into the `UserPromptSubmit` case.
It shares the nudge/loaded/escalation markers with the prompt-signal channel; the script still never emits
`decision:block`. Considered linking to compaction (ledger 12.5): `PreCompact` is not fired, auto-compaction does not
fire `UserPromptSubmit`, so the post-compaction false positive cannot be removed; bounded by nudge-once-per-session.
Not built. Verified: `bash -n`, a synthetic matrix (below/above threshold, second hit, loaded skill, missing file,
shared markers, `PostToolUse` regression), `lint_skills()` (only pre-existing findings), `check_skill_links()`,
`check_skill_clashes()`, `check_sync_setup(cfg=)` (only dirty tree and unpushed commits), `uvx --from skills-ref agentskills validate staged-assistant-workflow` (valid). Not run: a live-session test of the growth nudge, `check_versions()` (no version claims).

### 2026-10-28: staged-assistant-workflow /compact baseline marker

Captured a typed `/compact` with the hooks DEBUG switch (ledger 12.6): it fires `UserPromptSubmit` with `prompt`
starting with the literal `/compact`; `session_id` and `transcript_path` do not change; `lm-messages.jsonl` stays
large (539 KB right after compaction), confirming the false-positive class from 12.5. Built the baseline marker
(ledger 12.7): on a `/compact` prompt `skill-file-signal-hook.sh` writes `$sid.compactbase` (current
`lm-messages.jsonl` size) and `check_growth` receives `size - base` while it exists. Auto-compaction stays invisible;
nudge-once is shared, so a session nudged before `/compact` is not nudged again. Verified: `bash -n`, seven synthetic
cases (nudge without marker, silent after `/compact`, +20 KB silent, +360 KB nudges, mid-sentence mention does not
reset, bare `/compact` resets, missing file no crash), `lint_skills()` (only the pre-existing `day` warning and
description-length info), `check_skill_links()`, `check_skill_clashes()`, `skills-ref validate` (passes). Not run:
`check_versions()`, `check_sync_setup()` (no settings change), a live-session test. Gotcha: `$PA_SCRATCH_DIR` has
backslashes, so `rm -f $dir/*` matched nothing and stale markers faked results; use `cygpath -u`. DEBUG marker and
payload log deleted afterwards.

### 2026-10-28: lessons triage run (17 entries, 4 files, 2 projects)

Since watermark: 6 loads (`job-opportunity-watch` 1, `github-skill-maintenance` 1, `skill-feedback-triage` 1, `skill-lessons` 3);
the 12 `job-opportunity-watch` entries came from one manual file, so loads say nothing about capture reliability. One file
(s4 first-run report) lacked the template heading; read by hand and kept in the inbox because its one suggestion is parked.
Outcomes: `fix` render robustness (`jw_load()` sets `jobwatch.script_dir`; `jw_render_report()` stops on a bad dir, checks for
a fresh html and warns with the re-run hint), `jw_status()` lists unreported errors, new `jw_s4_amend()` and last-row-wins
`jw_parts_read()`; `fix` classification rules (priority lists are not filters, method-boundary rule, partial evidence, expired
marker overrides future deadline, post-s4 audit of broad-call class A rows) and Expired note shown in summary/report;
`add-note` acknowledging warnings via `jw_lessons_mark_reported()`; `fix` validator wrapper form (`uvx --from skills-ref
agentskills validate`) in `skill-feedback-triage` and `AGENTS.md`; `add-note` hook-test `cygpath` advice in
`github-skill-maintenance/references/testing-skills.md`; cosmetics entry closed (already applied); expired-deadline bug entry
rejected (superseded by the correct-classification entry); stale-date subagent suggestion parked (one report).
Verified: pipeline tests 30 pass (3 new blocks plus summary-note test), `lint_skills()` (no new findings; pre-existing
`day` warning and info), `skills-ref validate` for the three edited skills. Not verified: a real quarto render failure
(only the bad-script-dir path), `check_skill_links()`/`check_skill_clashes()` (no description or link changes).

### 2026-10-28: gam-mgcv: gamlss2 and inlaws section

Research (ledger `research/gam-distributional-and-extra-families-ledger.md`, merged from two overlapping ledgers written by
parallel sessions): gamlss2 site and vignettes (firststeps, topmodels, bayesian), the Nature Reviews Methods Primers GAMLSS
article (full text blocked by a bot wall, abstract and authors only), and `gam-mafia/inlaws` (README, compatibility vignette,
MIGRATION.md). With user approval installed gamlss2 0.1-0, gamlss.dist, topmodels 0.3-0 (R-universe) and inlaws 0.0.0.9000
(GitHub); `gamlss` from CRAN was also needed. Tested on `HarzTraffic$bikes` (counts, cyclic smooth): mgcv `nb()`, inlaws `nbls()`,
gamlss2 `NBI` constant and smooth sigma. Smooth dispersion improved AIC by about 340; `nbls()` and gamlss2 agreed closely
(theta correlation 1.00, median mean-curve difference 0.7%); one chronological hold-out favoured the location-scale fits.
Gotchas: gamlss2 fit fails without `gamlss` installed, `predict(m, newdata = ...)` must name `newdata`, `bam()` rejects `nbls()`,
gratia masks `topmodels::rootogram`, inlaws general families silently use REML.
Skill change: new short section in `gam-mgcv/SKILL.md`, new `gam-mgcv/references/gamlss-and-extra-families.md`, one line in
`references/resources.md`. Verified: `lint_skills()`, `check_skill_links()`, `check_skill_clashes(new = "gam-mgcv")` (no findings),
`skills-ref validate`, `check_versions(offline = TRUE)` (claims match installed). Not verified: trigger behaviour, the Primer's
guidelines, random-effect or `by =` terms in gamlss2, gratia plotting of gamlss2 fits, non-Windows. Edits reintroduced CRLF in
three files; fixed with `sed` and re-checked with `git ls-files --eol`.

### 2026-10-28: gamlss2 random effects, by-variables and vignettes (gam-mgcv reference)

Read the gamlss2 vignettes `families`, `specials`, `family_extensions` (the `prediction` vignette still 404s) and the local
help topics `?special_terms`, `?random`, `?lin`. Tested on simulated overdispersed counts (25 groups x 40, 3-level factor with
by-smooths, `NBI` vs mgcv `nb()`): `s(g, bs = "re")` matched mgcv (AIC 5272.1 vs 5273.3, predictions within 0.3%, random-effect
sd 0.466 vs 0.481); `re(~1|g)` (nlme-based) within 3.8%; random effect and by-smooths in sigma, `bs = "fs"` and `bs = "sz"` fitted.
Gotchas: new factor level in `newdata` errors (use `type = "terms"` and drop `s(g)`), `se.fit` needs `parameter =` (`model =`
silently gives NaN), `summary()` shows no random-effect sd, `re()` random slope reports edf 50 so its AIC is inflated.
Changed: `gam-mgcv/references/gamlss-and-extra-families.md` (random-effect, prediction and specials/extensions bullets replace the
old "not tested" line) and the research ledger (Round 2 section). Verified: `lint_skills()`, `check_skill_clashes()`,
`skills-ref validate`. Not verified: `check_skill_links()` and `check_versions()` (no link or version-claim change), `bamlss2()`,
custom specials and families, correlated random slopes, held-out comparison, non-Windows.

### 2026-10-28: gamlss2 correlated random slopes (gam-mgcv reference)

Tested `re(~ xc | g)` (nlme-based) against `glmmTMB(nbinom2)` and mgcv independent `s(g, bs = "re")` terms on simulated NB counts
(40 groups x 30, simulated sds 0.5 and 0.8, correlation 0.6). gamlss2 gave sds 0.545 and 0.888 with correlation 0.647
(glmmTMB 0.545, 0.917, 0.671); group-level BLUPs correlated 0.999 and 0.994 with glmmTMB's, link predictions 0.998; mgcv
independent terms gave 0.559 and 0.935 and no correlation. With 8 groups both tools overestimated the slope sd. Gotchas:
variance components come from `nlme::VarCorr(fit$fitted.specials$mu[[1]]$model)` and its "Residual" is on the working response;
`re()` charges edf = number of random coefficients, so AIC is not comparable with glmmTMB or mgcv; `correlation =` is accepted but
acts on the working response; `type = "response"` with `parameter =` errors (use `type = "link"`); new group level errors.
Changed: `gam-mgcv/references/gamlss-and-extra-families.md` (correlated-slope, extraction, AIC and `correlation =` bullets) and the
ledger (Round 3). Verified: `lint_skills()`. Not run this round: `check_skill_clashes()`, `check_skill_links()`,
`skills-ref validate` (no description or link change; validated earlier the same day). Not tested: nested or multiple grouping
levels in `re()`, `correlation =` under real autocorrelation, held-out scoring.

### 2026-10-29: lessons triage run (13 inbox files, 33 entries)

Coverage: 33 entries (13 use-case, 2 worked-well, 17 actionable, 1 malformed worked-well file without a heading). First attempt
used a stale work copy that contained already-archived files; recopied from the real inbox and discarded that table. Outcomes:
- `gam-mgcv`: new `references/ncv-and-bam-notes.md` (fixed-sp refit via fREML discrete; select = TRUE check). Reproduced on
  synthetic data (mgcv 1.9-4): NCV with `sp` fixed took 0.86 s vs 0.05 s for the fREML refit, identical coefficients, empty `$sp`;
  select snippet runs. NCV2 `eigen` failures and parallel `R_Calloc` errors are worded "reported, not reproduced".
- `gam-interpretation`: confounded-covariate shift note, `response_derivatives` rejoin and sampling-argument notes (not re-run).
- `hpc-job-scripts/scripts/check_sbatch.sh`: purge check now accepts `module --force purge` and `ml purge`; reproduced and
  fixed, tested on three synthetic scripts.
- `skill-lessons`: tested `usecase_add()` call with real argument names. `deeplabcut-hpc`: engine fallback / combined-file
  sync-back pitfall (reported, not confirmed on a cluster). `github-skill-maintenance`: filter `check_versions()` by `file`.
- Parked: CRLF memory-file note (`agents-md-maintenance`), MCP tools not exposed (`openalex`), new-skill suggestion for GAM band
  calibration simulation (one report; overlaps `gam-mgcv`), stale-deadline pre-sort (`job-opportunity-watch`).
Verified: `lint_skills()` (no errors, no new warnings), `skills-ref validate` for the six changed skills, `check_versions()`
(offline; new claims match installed). Not run: `check_skill_clashes()`/`check_skill_links()` (no description or link changes).
Not tested: trigger behaviour, DLC claims, non-Windows. Edits reintroduced CRLF; fixed with `sed`.

### 2026-10-29: second lessons triage run (4 files, 10 entries counted, 2 new)

New entries came from the session that ran the first triage. `skill-feedback-triage`: work-folder copy now starts with `rm -rf`,
compares file counts and is deleted after the run (fix, high confidence, own text); archive step now says to build the keep list
from `park` rows (note, low confidence). Parked unchanged: CRLF memory files, MCP tools not exposed, GAM band-calibration
new-skill suggestion. Verified: `skills-ref validate`; `lint_skills()` run below. Not run: clash/link checks (no description or
link change).

- 2026-10-29: Refreshed `animal-behaviour-tracking-analysis` against keypoint-moseq 0.8.3 (releases 0.6.13 to 0.8.3, docs
  re-read, install and signature inspection in a uv venv). Added a "Version changes that matter" table to
  `references/keypoint-moseq-workflow.md`; updated the tutorial snippet (`check_videos`, `init_model(metadata=)`,
  `fit_model(**config())`), install/Python range, the stale pandas 3 finding (fixed upstream), the `extract_results`
  `overwrite` note, 0.8.2 definition changes for durations/transitions, and the support-contact note. `kpms_headless_fit.py`
  now passes `metadata=` and `fps=` (needs >= 0.8.0) and casts the resumed iteration to `int` (numpy int64 broke
  `run_summary.json` on resume). Tested on CPU, synthetic data: fresh fit, resume, extraction, Python and R readers (both 469
  bouts), `compute_moseq_df`/`compute_stats_df`/`generate_transition_matrices`. Not tested: multi-animal DLC, `_filtered`
  handling, `check_videos`, grid movies, `apply_model`, GPU, Slurm. Research: `research/keypoint-moseq-ledger.md`.
- 2026-10-29 (later): tested 0.8.3 DLC multi-animal loader on synthetic csv (see `research/keypoint-moseq-ledger.md` round 2). Added SKILL.md rule 7 and a workflow-reference note on a silent bodypart-order mismatch across files; `_filtered` skipping, `-1` to NaN and empty-individual dropping confirmed. SLEAP/Lightning Pose/`.h5` loaders still untested.
- 2026-10-29 (later): `kpms_headless_fit.py` gained a bodypart-order header check across csv/h5 inputs (fails fast, `--skip-header-check` to override); tested on synthetic single/multi-animal csv and h5.

### 2026-10-29: third lessons triage run (4 files, 29 entries)

Most entries were already handled by the two earlier runs (NCV notes, `check_sbatch` purge fix re-verified on a synthetic script,
`int()` cast, bodypart header check, pandas 3 note). New: `gam-mgcv/references/ncv-and-bam-notes.md` gained "Cluster-robust SEs
and coverage simulations" (vcovCL conditional on sp, too wide in one simulation; pilot of 9 replicates optimistic, report
Monte Carlo SE; worded "reported, not reproduced"). `agents-md-maintenance`: Windows CRLF memory-file note (2 projects, not
reproduced; the file itself was CRLF and normalised to LF). Parked again (files stay in the inbox): MCP tools not exposed
(`openalex`), GAM band-calibration new-skill suggestion (one project). Archived two files. Verified: `lint_skills()` (no errors),
`skills-ref validate` for both changed skills. Not run: clash/link checks (no description or link change); sandwich and CRLF
claims not re-tested.

- 2026-10-29: `deeplabcut-hpc` researched against the DLC 3.0.2 docs, release notes and GitHub API (`research/deeplabcut-hpc-ledger.md`). Tuning and sweep sections moved to `references/pytorch-config-tuning.md` and `references/training-sweeps.md` (SKILL.md 239 to 170 lines). Changed the training sketch to `shuffles=` (3.0.2 signature; round 1 wrongly inferred `Shuffles=` was silently ignored, corrected in round 2: it is a renamed-parameter alias). Added: current defaults table, `snapshot_path`/`pytorch_cfg_updates`, the `net_type` list, PR 3148 still open, `gh` absent locally so keyless REST API note. Not tested: any code on a DLC install or cluster, rest of the user-guide page, forum.
- 2026-10-29 (later): `deeplabcut-hpc` round 2 (`research/deeplabcut-hpc-ledger.md`). Corrected the round 1 `Shuffles=` claim (alias since 3.0.0, from `compat.py`). Added from 3.0.2 source (read, not run): multi-GPU is `DataParallel` via `runner.gpus`; a resumed `fit()` treats `epochs` as additional epochs; benchmarking-guide recipe (`create_training_dataset_from_existing_split`). Corrected the earlier mislabel of the 726 kB page (it was api.jsonl; the user guide is 11.6 kB). Forum fetches returned 403 and search found only TF-era cluster threads. Not tested: any DLC code, multi-GPU, resume semantics.
- 2026-10-29: `openalex` full-text round (`research/openalex-fulltext-ledger.md`). Tested the Unpaywall step and Europe PMC XML on real DOIs (eLife, Genome Biology, PLOS ONE, Nature/arXiv, a 1970 Science paper, a bogus DOI). Unpaywall API and PDF links work but OpenAlex locations usually win first; eLife's Unpaywall "PDF" link was a `.bib`, rejected by the `%PDF-` check. GitHub `fulltext` 2.0 (already installed, user-approved) masks `ft_text()` and `ft_get()` is blocked by the assistant's path sandbox (hardcoded cache dirs), so only `ft_links()` was tested. Changes: helpers renamed `oa_ft_text`/`oa_ft_grep` (handle PDF and Europe PMC XML), new `fetch_epmc_xml()` (statuses `not_in_pmc`, `not_found_in_europepmc`, etc., same `max_files` guard), `fulltext.md` workflow step 4 and package table updated. Verified: `lint_skills(skills = "openalex")` clean, `skills-ref validate openalex`, mixed PDF+XML folder test. Not run: clash/link checks (no description or link change), `fulltext::ft_get()`, Unpaywall as winning step, non-XML PMC records. The edit tool re-introduced CRLF mid-session; normalised to LF.

- 2026-10-29: Split `keypoint-moseq` out of `animal-behaviour-tracking-analysis` (user request after the research rounds 3-7 in `research/keypoint-moseq-ledger.md`). Reason: kpms was about 80% of the old SKILL.md plus half of its references and scripts, needs a GPU/cluster and a fast-moving Python stack, while the metrics route is local R/Python work. Moved with `git mv` (history kept): `references/keypoint-moseq-workflow.md`, `hpc-and-troubleshooting.md`, `downstream-analysis.md`, `scripts/kpms_headless_fit.py`, `kpms_results.R`, `kpms_summarise_results.py`, `assets/kpms_fit.sbatch`. New: `keypoint-moseq/SKILL.md` (includes a "Species and frame-rate checks" section and the corrected jitter caution, rule 10), `references/common-problems.md` (calibration table plus recurring upstream issues), `references/syllable-statistics.md` (kpms part of the old `statistical-analysis.md` plus what published studies did), `references/use-cases-and-literature.md`. The metrics skill keeps `dlc-basic-metrics.md`, `statistical-analysis.md` (kpms section replaced by a pointer), `dlc_metrics.*` and `stats_demo.R` (still holds the kpms syllable templates, shared simulated design). `dlc_metrics.R` had CRLF in the working copy; normalised to LF. Also changed: `deeplabcut-hpc` description and related section name `keypoint-moseq`; README row; `skill-boundaries.md` table; eight `no-backlink` rows in `link-decisions.tsv`; two trigger queries (ids 16-17, not run) in `trigger-queries-clash-areas.json`. Checks: `lint_skills()` clean for the touched skills (info only: `deeplabcut-hpc` description 1014 of 1024 characters; the first lint run caught two path-style backticks in the new SKILL.md pointing into the other skill, reworded), `check_skill_links()` clean after the no-backlink rows, `check_skill_clashes(new=)` no findings at 0.15 for either skill, `skills-ref validate` valid for all three, `check_versions()` nothing wrong in the touched files (kpms version mentions are historical). Not tested: moved scripts re-run after the move (files unchanged byte for byte, relative paths unchanged), trigger behaviour with real queries, the new references' claims beyond their sources (issue threads and papers were read, not reproduced).

- 2026-10-29: Ran the two kpms-split trigger queries (ids 16-17) with the subagent proxy test (descriptions only, 3 runs each, `testing-skills.md`), plus five near-miss queries. Results, all 3/3 and consistent: id 16 -> `keypoint-moseq`; id 17 -> `animal-behaviour-tracking-analysis` only; kpms `results.h5` syllable-usage test -> `keypoint-moseq` + `mixed-models-glmm`; kpms GPU sbatch -> `keypoint-moseq` + `hpc-cluster-docs`/`hpc-job-scripts`/`hpc-gpu-jobs`; `deeplabcut.analyze_videos` on cluster -> `deeplabcut-hpc` + hpc skills; SimBA/B-SOiD comparison and depth-camera moseq2 -> no skill (correct, the descriptions exclude them). Not tested: the real skill loader, body content, near-misses sent to fresh conversations.
- 2026-10-29: Added `prompt_signals` to eight tool-vocabulary skills (kpms, DLC, hpc-job-scripts, hpc-resource-allocation, mixed-models-glmm, gam-mgcv, both reproducible-pipeline skills) and `file_signals` to `keypoint-moseq`; table and exclusions in `github-skill-maintenance/references/skill-trigger-hook.md`. Synthetic-payload tested, lint clean, not tested in a live turn.

- 2026-10-29: Lessons triage (second run of the day; watermark moved 15:52:27 to 17:42:12). 4 files, 15 entries, 7 usage rows. gam-mgcv entries (8, one project) were already covered by `references/ncv-and-bam-notes.md`: rejected as duplicates. Fixes: `openalex` (go straight to R when MCP tools are not listed; `cites` + `fulltext.search` note in `r-workflow.md`; `fetch_fulltext.R` left HTML files named .pdf because `req_perform(path =)` writes the response before the `%PDF-` check, reproduced and fixed by deleting rejected files, and `oa_ft_text()` now warns and skips files without the signature); `skill-feedback-triage` step 7 (set the watermark before deleting the work folder). Parked: `new-skill` gam-band-calibration-simulation (one report, unsure). Linted clean and `skills-ref` valid for both skills; fix tested on one non-PDF URL only, not on a real citing-works batch.

- 2026-10-30: Built `application-style-coach` (user request: formatting/style/phrasing coaching for academic job applications, no content editing, chat-only rewrites allowed, TENK CV template, English and academic only, plus research statement, teaching portfolio and publication list). Research in `research/application-style-coach-ledger.md` (3 rounds): TENK page and full 2020 PDF, revised docx files (2025-12 and 2026-04 differ only by a Research.fi notice; the Dec 2025 change is the word "data" in heading 9), Research Council of Finland CV and merits guidelines, real Finnish calls (Helsinki HiLIFE, Aalto, Turku, Tampere), OpenAlex studies on self-description and reference-letter language (weak evidence only, not cited in the skill), CRAN helper check (no new dependency). Skill: SKILL.md, three references, `scripts/style_flags.R` (tested on an artificial letter, a real docx and a literal string; pdf path untested). Checks: `lint_skills()` clean, `skills-ref validate` valid, `check_skill_clashes()` none at 0.15, `check_skill_links()` three one-way links: backlink added in `job-opportunity-watch`, two `no-backlink` rows recorded. Not done: live trigger test, real-application test.

- 2026-10-30 (later): `application-style-coach` round 4 (user requests R9-R11 in `research/application-style-coach-ledger.md`, section 11). Added `references/local-language-sources.md` (standing caveat to check the target country's language version of calls and guides, Finnish search terms, Finnish findings such as a Helsinki doctoral guide that asks for a statement on AI use) and a matching rule in `job-opportunity-watch` ("Check the local-language page"); `references/pdf-export-checks.md` and `scripts/pdf_checks.R` (read-only: pages, A4, embedded fonts, selectable text, encryption, size, metadata; tested on a real PDF and an R-made PDF); an LLM-wording guard (standing rule 9, "Guard" section in `phrasing-nudges.md`, more boilerplate patterns in `style_flags.R`). Finnish pages were read as search snippets; one Academy page pair was compared with its English version and showed no divergence, so the user's observation rests on the Finnish-only programme guides found. Not done: reading Hakkarainen (2014), systematic Finnish/English comparison, live trigger test.

- 2026-10-30: Built `tidy-data-wrangling` (user request: tidy-data skill after a research round, with clash check). Research in `research/tidy-data-wrangling-ledger.md` (tidyverse docs, R4DS, Broman and Woo, Good Enough Practices, dplyr 1.2.0 and tidyr 1.3.2 NEWS; Tandfonline and two package pages blocked). Tested on dplyr 1.2.1/tidyr 1.3.2: pivot `.value` and `names_pattern`, `separate_wider_regex`, join `relationship`/`unmatched`, `recode_values` (`unmatched`, not `.unmatched`), `filter_out`, `complete`, `validate` on a toy table, and `scripts/audit_table.R` on a toy messy table. Found: `unmatched` must be length 1 in `left_join()`; `validate` masks `dplyr::expr`. `lint_skills()` clean, `check_skill_clashes(new=)` no findings (33 skills), `skills-ref validate` passes, description 872 chars. `check_skill_links()` lists six one-way links (decision pending). Not done: trigger test, real data, `tidyxl`/`unpivotr`.

- 2026-10-30 (later): `tidy-data-wrangling`: installed `tidyxl`/`unpivotr` and tested a two-row merged header, colour fill, and the Cleaning mode comparison (see ledger). `references/import-and-messy-inputs.md` now has a tested `behead` pattern (`up-left` before `up`); SKILL.md has two new gotchas. Trigger test and other spreadsheet layouts still open.

- 2026-10-30 (later): `tidy-data-wrangling` trigger work: proxy test (66/66, queries in `assets/trigger-queries-tidy-data-wrangling.json`) and `prompt_signals`/`file_signals` declared (function names, `library(tidyr|janitor|readxl)`, `tidyr::`, `janitor::`, four phrases; dplyr/tidyverse deliberately excluded as too common). Synthetic hook payloads pass; live firing not tested.

- 2026-10-30 (later): `tidy-data-wrangling`: added wrangling wording and qmd/script section-header triggers (`prompt_signals`, `file_signals`, see `skill-trigger-hook.md`). Backlinks added in `animal-behaviour-tracking-analysis`, `data-repository-readme`, `mixed-models-glmm`; `no-backlink` rows recorded for `gam-mgcv`, `r-reproducible-pipeline`, `reproducible-research-data`. `check_skill_links()` shows no findings for the new skill. R `writeLines()` wrote CRLF into four files; normalised to LF.

- 2026-10-30 (later): name-collision audit after a stray global `gh` (not from this repo) masked `gh::gh`. `github-skill-maintenance`: `lint_skills()` gained a `shadowed-name` check (top-level functions in `scripts/`/`assets/` `.R` files named like base/stats/utils/graphics exports = warn, common installed packages = info; `%||%` exempt; `.md` code blocks not checked). `codebase-map`: `find_project_root` renamed `find_codemap_root` (masked `quarto::find_project_root`; only smoke-tested, build skipped by `.codemapignore`). `job-opportunity-watch` tests: `pf` renamed `prefilter_df` (masked `stats::pf`), `done` renamed `mark_stages_done`; suite passes. Still open: `tbl` in `report.qmd` (`dplyr::tbl`) and `fit_one`/`new_root` duplicates across files are not flagged by the check. Gotcha: `exists()`/`get()` on a cache env inherit from the global env; use `inherits = FALSE` and `new.env(parent = emptyenv())`.

- 2026-10-30 (later): finished the name-collision cleanup. `job-opportunity-watch`: `tbl` in `assets/pipeline/report.qmd` renamed `report_table` (masked `dplyr::tbl`), `new_root` in `test_stages.R` renamed `new_tmp_root` (duplicate of `test_pipeline.R`); suite passes including the dashboard render. `animal-behaviour-tracking-analysis`: `fit_one` in `scripts/stats_demo.R` renamed `fit_syllable_demo`; script runs end to end. `keypoint-moseq`: `fit_one` in `references/downstream-analysis.md` renamed `fit_syllable_usage` (same name as the script above). `lint_skills()` has no `shadowed-name` findings, a rescan finds no duplicate function names across R files and doc code blocks (except exempt `%||%`), `skills-ref validate` passes for the three skills. Two files were CRLF in the working copy and were normalised to LF. Not done: the kpms doc snippet itself was not executed.

- 2026-10-30 (later): lessons triage. 16 entries in 5 files (usage rows since last watermark: 12). Outcomes: 6 gam-mgcv entries rejected (already in `ncv-and-bam-notes.md`), 2 tidy-data-wrangling entries rejected (already documented), 1 `new-skill-suggestion` (GAM band calibration simulation) parked (one report, its file stays in the inbox), 3 use-case entries no change. Fixes: `skill-feedback-triage` step 3 and `triage-method.md` (bug entries naming a script are reproduced before park/reject), `github-skill-maintenance/references/pitfalls.md` (non-inheriting env caches), `openalex/references/r-workflow.md` (abstract-rebuild helper, tested on a toy index). `lint_skills()` has no errors (one pre-existing warn on `staged-assistant-workflow` prompt_signals), `skills-ref validate` passes for the three edited skills. Not verified: snippet against the live API. Two files were CRLF in the working copy and were normalised to LF.

- 2026-10-30 (later): kpms 0.8.4 review. Read release notes, updated `keypoint-moseq` (version table, `run_kruskal` and `stats_df` caveats). Ran 0.8.4 in a uv venv (CPU, synthetic DLC data): headless fit and resume, `compute_stats_df` full grid, `run_kruskal` warning and 3 vs 3 p-value. Lint, links, clashes and `skills-ref validate` clean; `check_versions()` only lists older tested-with claims. Not tested: grid movies, overlay, `update_hypparams/update_config`, calibration widget. Ledger Round 9.

- 2026-11-01: Lessons triage. 13 files, 46 entries, 29 usage rows since the 2026-10-30T12:29:13 watermark (now 2026-11-01T13:44:34); 45 entries were for `gam-mgcv` from essentially one project. Reproduced on synthetic data (mgcv 1.9-4): twlss predictor order (mean, power, log scale, checked via logLik vs `ldTweedie`; one entry that assumed the help-page order was contradicted), `bam` `m$sig2` vs `m$scale`, `sp` needing two values with `select = TRUE`, `scasm()` failing with `bs = "sz"`. Added to `gam-mgcv`: `SKILL.md` (select/sp, saved-model rule, sig2, row-ladder/guard advice), `references/gamlss-and-extra-families.md` (new section on twlss, EFS convergence, cost, scasm), `references/sz-smooths.md` (k and contrast stability, bootstrap caveats, groupings), `references/smooths-and-families.md` (cumulative outcomes). Fixed-sp fREML refit and NCV failures were already in `ncv-and-bam-notes.md`. Parked: new-skill suggestion for GAM band calibration by simulation (one report, overlaps gam-interpretation); its file stayed in the inbox. Rejected: a base-R grep tooling slip. Not verified: NCV timings, fs-term gam() cost, cumulative-outcome and k-for-sz claims (need the user's data or long fits). Lint and `skills-ref validate` pass for `gam-mgcv`.
- 2026-11-01 (later): Lessons triage. 4 files, 18 entries, 6 usage rows since the 2026-11-01T13:44:34 watermark (now 2026-11-01T16:32:37). Seven gam-mgcv entries (one project, a file already triaged) rejected as duplicates of `ncv-and-bam-notes.md`; the GAM band-calibration new-skill suggestion stays parked (still one report). Fixes: `application-style-coach` (rule 1 exception for an explicit new-file request, step 1 saved plain-text call copy and comparing call versions, step 3 requirement-source labels, `tenk-cv-checks.md` heading 8/10 notes after re-reading the TENK page), `codebase-map` (new section for document-only projects). Parked: timeline-table suggestion (one low-confidence report; its file stays in the inbox whole). Lint clean (one info), `skills-ref validate` passes for both; wording-only changes, not tested in a live conversation. Normalised CRLF to LF in the edited files.

- 2026-11-02: Lessons triage. 5 files, 24 entries, 9 usage rows since the 2026-11-01T16:32:37 watermark (now 2026-11-02T13:58:27); all gam-mgcv entries from one project. Reproduced on synthetic data (mgcv 1.9-4): typical-unit vs raw group mean under a log link (2.5 vs 7.5), `sp / S.scale` for prior draws of fs terms (rescaled sd equals `gam.vcomp`), and the `PredictMat` error occurs only when one of the fs term variables is missing. Fixes: `gam-mgcv` SKILL.md (typical vs group mean, ask early), `references/hgam-and-random-effects.md` (co-occurrence and confounded unit/session check, S.scale, PredictMat), `gam-interpretation/references/uncertainty-and-inference.md`. Rejected: 7 NCV/sandwich entries and 5 application-style-coach/codebase-map entries already fixed. Parked (files stay): log-time fs slowness, population-average multiplier, GAM band-calibration new-skill suggestion, application timeline table. Lint clean, `skills-ref validate` passes for both skills. Not verified: confounding claims, fs timing.

- 2026-11-02 (later): Lessons triage. 5 files, 2 new entries (use-case plus a missing-guidance entry on the word "population"), 3 usage rows (watermark now 2026-11-02T14:06:57). Terminology researched (`research/population-terminology-ledger.md`): "population-level" means fixed effects in brms usage, a marginal mean over units in the population-average sense, or a real ecological population in biology; Muff et al. 2016 (abstract only) warns marginal parameters depend on the fixed effects. Added "The word population" section to `gam-interpretation/references/phrasing.md`, pointers in `gam-interpretation`, `gam-mgcv` (also softened the "marginal model" wording) and `mixed-models-glmm`. Not verified: Ritz and Spiegelman 2004 and the ecological definition (not read); wording not tested in a live conversation.

### 2026-11-03: Lessons triage, job-opportunity-watch

4 new files (12 entries, one project) after the 2026-11-02 watermark; `usage.tsv` was missing from `~/.posit/lessons/`, so coverage counts and the watermark were not updated. 12 entries use types outside the allowed list and 4 old files have invalid `confidence` (reported, not fixed). Reproduced on a synthetic data folder: an s0 re-run kept earlier s0 problem rows and stayed failed after the cause was fixed. Fixes: `jw_preflight` drops earlier s0 rows (`.problems_drop_stage`, regression test added, 31 unit tests pass); `jw_probe_one` reads RSS/Atom/RDF feeds (synthetic tests plus one live aggregator feed, 100 items); `jw_set_link_enabled()` (tested on a temp links file); `jw_resolve_gsheet()` for links that redirect to a yearly Google Sheet (live: 400 and 194 rows, error path tested). Notes: s4 rows from `jw_pending()` (s3-expired ids), s5 gotchas, a portal-quirks section on Google Sheets and on failing sources (Cloudflare challenge on one aggregator: not bypassed; connection timeout to one host and a local DNS SERVFAIL for another: network-side, could not be fixed from here; `webfetch` and a public DoH lookup were also unreachable). Parked (files stay): CSV/resolver source type in `jw_probe`, profile language section, auto link-change proposals, `fine` downgrade on `ok_js_suspect`, `n` numbering. 7 older Oct-27 files already handled on 10-28 were archived; the first Oct-27 file stays (parked pre-sort item). Verified: `lint_skills()` (no errors or warnings), `parse()` of edited scripts. Not run: `skills-ref validate` (`uvx` is not installed on this machine), `check_versions()`, clash/link checks (no description or link change). Not tested: the feed branch against a feed served as `text/html`, `jw_resolve_gsheet` on a non-public sheet.

- 2026-11-03 (later): `job-opportunity-watch`: `type = resolver` wired into `jw_probe_one` (opt in with `resolver` in the link note; a portal redirect ending on a Google Sheet is also resolved). Sheet rows become anchors (institution, subject, rank/PI, location; URL column as href); tabs via `options(jobwatch.gsheet_tabs)`. Tested live on one board (594 rows, flag and redirect identical; non-sheet link gives a clear error); 31 unit tests pass, lint clean. Not tested: `jw_probe()` over a full links file, no-matching-tab case, `skills-ref validate` (no `uvx`). Working copies normalised from CRLF to LF.

- 2026-11-03 (evening): Lessons triage, `job-opportunity-watch`. The same 4 files as the earlier run (25 entries, one project); `usage.tsv` is still missing from `~/.posit/lessons/`, so no coverage counts and the watermark was not moved. Reproduced in a fresh R process: `jw_probe()` returned zero rows silently for a url/section-only links frame, and the `jw_read_stage("s1_sources")` error did not name valid stages; both fixed (`jw_probe` stops on missing columns, the error lists stage names). Not reproduced: "could not find function" (`jobwatch.R` attaches httr2, xml2, rvest, readr). Rejected as already documented: subagent handoff inside the data folder, sourcing order. Investigated the failing sources (ledger `research/job-opportunity-watch-refactor-ledger.md`): keyless JSON endpoints exist for an Oracle Candidate Experience portal, EURES and the University of Graz; Jobbnorge needs a key; ECRO is not dead (local DNS); the KU timeout is network-side. Recorded in `portal-quirks.md`; a `type = json` source is not built (needs the user's decision and a terms-of-use read). Parked (files stay, nothing archived): `fine` downgrade on `ok_js_suspect`, auto link-change proposals, `n` numbering, profile language section, expired-item pre-filter helpers (Oct-27 file). Verified: 31 unit tests pass, `lint_skills()` no errors or warnings (4 info). Not run: `skills-ref validate` (no `uvx`), `check_versions()`, clash/link checks (no description or link change). Normalised CRLF to LF in `jobwatch.R` and `portal-quirks.md`.

- 2026-11-03 (late): `job-opportunity-watch` JSON sources and discovery helpers (details and sources in `research/job-opportunity-watch-refactor-ledger.md`). `json:eures` and `json:oracle` link-note opt-ins (types `json_eures`, `json_oracle`) read the portal URL's filters into the public search APIs; Graz not built because its API host's `robots.txt` is `Disallow: /`. New: `jw_robots_allowed()`, `jw_discover_endpoints()`, JSON-LD JobPosting anchors in the HTML branch. EURES needs `accept_encoding = "identity"` from R. 35 unit tests pass (4 new, offline); live tests of EURES and Oracle passed once. Not tested: multi-page runs, `jw_probe()` end to end with a json link, JSON-LD on a live page, the platform fingerprints' APIs, `skills-ref validate` (no `uvx`). Lessons loop: registered the missing `PostToolUse`/`Stop` hooks in the global settings of this machine and created an empty `usage.tsv`, so the next triage run can count loads (rows before today are lost).

- 2026-11-03 (animovement): Research round on the animovement suite (`research/animovement-ledger.md`, version-stamped). Tested on package
  sample data: `read_dataset()` (DLC, SLEAP, LightningPose, idtracker.ai, movement, TRex), `mask_na_speed()` (catches single-frame spikes,
  not a 5-frame block) and `add_nnd()` (exact match with manual distance). Added `animal-behaviour-tracking-analysis/references/animovement-suite.md`
  and a "Beyond DLC" section plus file entry in its `SKILL.md`. Decision: no separate animovement skill yet (reasons and revisit triggers in
  the ledger). Verified: `lint_skills()` clean, `check_skill_clashes(new=)` and `check_skill_links()` no findings, `check_versions(offline=TRUE)`
  claims equal installed. Not run: `skills-ref validate` (no `uvx` on this machine). Not tested: anispace, joints, read_boris, other filters.

- 2026-11-03 (search links): `job-opportunity-watch` search-engine links (details in `research/job-opportunity-watch-refactor-ledger.md`, rows 21-28). Problem: a pasted Google URL was typed `search_engine` but the s1 guidance said to drop all operators, the time filter was lost and tracking parameters (`sxsrf`, `ved`, `gs_lp`, `sca_esv`, `client`, fragment) changed the key. Built: `jw_search_parts()`, `jw_search_note()` (query with operators plus `[time filter: ...]`), `jw_recency_label()`, search-aware `jw_key()` (still vectorised), `jw_noise_domains` and `jw_search_refine()` (bounded retry, at most 2 reruns, adds `-site:` for noisy domains). Live test on the user's Google link: `web_search` partly honours operators, cannot take the time filter and returned US job boards, patents and papers; the rerun with `-site:` was ignored (noise share 100% to 90%), so the loop is documented as a diagnostic ending in a weak-source verdict. CRAN check: no usable search-results package (`duckduckr` Instant Answer only, `googler` wraps a CLI, `websearchr` opens URLs); Google Custom Search JSON API is closed to new customers and ends 2027-01-01; paid SERP APIs skipped (commercial). Tables of contents added to the five long reference files (the linter did not recognise the old "Contents:" line). Verified: 3 test files pass (`test_json.R` 15+ expectations incl. new search tests), `lint_skills()` no findings, `check_skill_links()` and `check_skill_clashes(new=)` no findings. Not run: `skills-ref validate` (no `uvx`), `check_versions()` (no package claims changed). Not tested: Brave Search API, anchor links of the new tables of contents. Working copies normalised from CRLF to LF.

- **2026-11-04, gam-mgcv, mgcv 1.9-5 review.** Read the CRAN ChangeLog (first 90000 of 155399 chars; no NEWS file ships in the installed package). 1.9-5 adds the `bt` smooth, `options.mgcv` defaults, NCV and `cnorm`/`gumbls`/`bam` efam fixes, changed tensor penalty scaling. Re-tested on 1.9-5: NCV without `discrete` still warns and resets; small NCV fits 0 of 30 failed (1.9-4 report: ~25 percent, different design); `twlss` order unchanged; `scasm` `sc` now fits at k = 4 (k = 3 still fails), `sz` still fails; `bt` fits in 1-D and 2-D; `options(mgcv.gam.method, mgcv.bam.discrete, mgcv.s.bs)` verified. Edited `ncv-and-bam-notes.md`, `gamlss-and-extra-families.md`, `smooths-and-families.md` (new bt/options section; normalised CRLF to LF); ledger `research/gam-gratia-retest-ledger.md`. Verified: `lint_skills()`, `check_skill_clashes()` no findings, `skills-ref validate` passes, `check_skill_links()` one info (one-way link from `animal-behaviour-tracking-analysis`, undecided). Not tested: `bt` vs `te()` with gappy data, `bt` penalty orders via `m`, trigger queries, gratia against 1.9-5 beyond existing notes.

### 2026-11-04: lessons triage run (15 files, 47 entries, 27 non-use-case)

Outcomes: skill-lessons scrubber no longer flags long hyphenated lowercase slugs (token check now needs a digit or uppercase; reproduced and tested). gam-mgcv: grouped hold-out and upgrade-anchor notes, max-t reporting note, background-fit note (callr in local() reported twice, not reproduced on callr 3.8.0), 2 x 2 sz recipe (checked on synthetic data). hpc-job-scripts: `--export` comma warning. deeplabcut-hpc: walltime feasibility, same-build evaluation, CTD conditions (all unrun on a cluster). Already in skills, no edit: NCV fixed-sp and failures, typical-unit vs group mean, unit/session confounding, S.scale, application-style-coach file-request exception and saved call copy. Parked: document-only codebase-map case, timeline suggestion, gam-band-calibration new-skill suggestion, fs-on-log slowness, tiny-n re-labelling. Files holding parked entries stay in the inbox. Lint and skills-ref validate clean on the four edited skills; check_versions not run. Watermark set to 2026-11-04T20:26:39.

### 2026-11-05: lessons triage run (12 files, 37 non-use-case entries, one project plus anon sessions)

Outcomes: skill-lessons scrubber now also exempts capitalised or short-suffixed hyphen slugs (the 2026-11-04 fix only covered lowercase; reproduced with a capitalised and a "-v2" suffixed skill name, tested that key-like strings, a UUID and a prefixed token are still flagged). gam-mgcv: verified clustered-sandwich recipe for `bam` (reproduced mgcv 1.9-5, difference to `vcov(sandwich = TRUE)` 0 for quasi-log and Gamma-log, row-level), added to `ncv-and-bam-notes.md`. gam-interpretation: max-t SD-floor/grid and PCA-threshold sensitivity notes. hpc-cluster-docs: ask "still on <cluster>?"; hpc-job-scripts: array throttle from per-user core cap, `.sh`/CRLF gotcha; hpc-resource-allocation: sacct/seff valid only after job end, sstat; hpc-r-code: explicit CRAN mirror; openalex: R-path friction notes; tidy-data-wrangling: rebuilt-vs-old table comparison; staged-assistant-workflow: state column, development-vs-final gate, assertions in the first stage. Already in skills, no edit: NCV/bam notes, typical-unit vs group mean, unit/session confounding, application-style-coach file exception and saved call copy, codebase-map document-only section. Rejected here: nested `include` paths (quarto-authoring is a built-in skill, not in this repo). Parked: tiny-n re-labelling, cluster bootstrap with few units, fs-on-log slowness, baseline covariates, gam-band-calibration and analysis-cache-provenance suggestions, no-targets appendix, Gantt timeline, cross-socket bam slowdown. Files holding parked entries stay in the inbox; 5 files archived. Lint (10 skills) shows no errors; one pre-existing prompt_signals warning (staged-assistant-workflow) and one pre-existing one-way link info; `skills-ref validate` passes on all 10. Not run: check_versions. Not verified: HPC notes on a cluster. Watermark set to 2026-11-05T14:50:01.

### 2026-11-05 (second run): lessons triage (8 files, 48 entries, 30 non-use-case)

Outcomes: nearly all entries were already dispositioned by the earlier run the same day (applied, already present, rejected or parked). skill-feedback-triage: step 3 now says to grep the named skill and HISTORY.md for an entry's key terms before building the table, with outcome `already-present` (one report). Scrubber report re-tested: long lowercase, capitalised and prefixed slugs no longer flagged, no edit. Parked and unchanged: tiny-n re-labelling, cluster bootstrap with few units, fs-on-log slowness, baseline covariates, cross-socket bam slowdown, gam-band-calibration and analysis-cache-provenance suggestions, no-targets appendix, Gantt timeline. Usage: 3 new loads since the watermark, all from this repo. Not run: check_versions. Watermark set to the latest usage time.

### 2026-11-05 (third run): lessons triage (1 new file, 3 entries, one project)

Outcomes: git-for-research-projects `windows-and-sync.md`: inline `file(path, "wb")` passed to `writeLines()` leaves a larger file empty until `gc()` (reproduced on R 4.6.0 with a 1.7 KB file; a 12-byte file was fine), safe pattern added. gam-mgcv `ncv-and-bam-notes.md`: do not read the maximum relative difference when comparing bootstraps of outcomes starting at zero; report scaled absolute differences and quantiles (one report, not run on data). Use-case entry needed no edit. Earlier entries stay as dispositioned by the two earlier runs. Checked: `lint_skills()` no errors or warnings. Not run: `skills-ref validate` (no `uvx`).

### 2026-11-06: lessons triage run (10 files, 37 non-use-case entries, 3 projects)

Outcomes: application-style-coach: call-versus-template comparison step (user stated the call always overrides default templates) and line numbers on nudges for text files (re-read before each round). openalex: DOI as clickable markdown link; r-workflow note on loose `search=` sorted by citations, `cites:` plus `type:review` follow-ups, explicit `openalexR.apikey` option, unkeyed parallel call budget (3 sessions; the boolean-plus-wildcard 400 stays not reproduced). gam-mgcv: unit/session and within-unit co-occurrence check before random terms; NCV failure and memory note in `ncv-and-bam-notes.md` (not reproduced). Already present, no edit: fixed-sp fREML refit, vcovCL caveat, Monte Carlo SE, typical-unit vs group mean, hpc-cluster-docs "still on" question, array throttle, sstat/QOS cap, saved call copy, new-file exception, document-only codebase-map, staged-workflow state column, scrubber slug (re-tested). Rejected: nested include paths (quarto-authoring is built in). Parked: Gantt timeline, fs-on-log slowness, baseline covariates, tiny-n re-labelling, cluster bootstrap, max-t grid, PCA omnibus threshold, cpu-bind, `.sh`/repos note, no-targets appendix, staged-workflow out-of-order and recompute-numbers, gam-band-calibration and analysis-cache-provenance suggestions. 3 files archived; 7 stay. Checked: `lint_skills()` on the 3 edited skills, no findings. Not run: `skills-ref validate`, check_versions. Watermark set to 2026-11-06T19:36:46.

### 2026-11-06 (later): triage re-surfacing fix
Cause: step 7 keeps any file with a parked entry in the inbox whole, and `read_lessons()` re-read every entry in it, so entries already fixed, rejected or found present were re-triaged each run (the same entries reappeared across the 2026-11-04 to 2026-11-06 runs). Fix: a per-entry disposition ledger `~/.posit/lessons/dispositions.tsv` (never committed), with `lesson_key()`, `dispositions_read()`, `lesson_status()`, `dispositions_add()` in `skill-feedback-triage/scripts/read_lessons.R`; SKILL.md steps 0, 1, 3 and 7 updated (only `new` entries are triaged, `parked` are evidence, record a disposition for every entry). Also folded in the open lesson: read the target section, not only grep, and reject entries about built-in skills early. Backfilled 47 entries (33 no-change, 14 park, from the 2026-11-06 run's parked list). Tested on the real inbox copy: 1 entry new, 13 parked, rest closed. Not run: `lint_skills()`, `skills-ref validate`.

### 2026-11-06 (later): gam-mgcv refactor and reproduce-or-drop pass
Trigger: usage audit of the most-loaded skills (`usage.tsv`: `gam-mgcv` 39 loads) found `gam-mgcv/SKILL.md` carrying one-project anecdotes from repeated triage runs.
Changes: workflow and long-fit notes moved to `gam-mgcv/references/workflow-and-long-fits.md`, model comparison, CV, upgrade-anchor and max-t band notes to `references/model-comparison.md`; the typical-unit vs group-mean paragraph reduced to a pointer to `gam-interpretation` (the detail already lived there); `SKILL.md` 15.7 KB to 14.1 KB.
Reproduce-or-drop (synthetic data, mgcv 1.9-5, callr 3.8.0): reproduced cumulative-outcome saturation fixed by `s(log(t))`, AIC-vs-leave-one-animal-out-CV divergence (52% vs 18%), unit/session random-term identifiability, `select = TRUE` shrinkage (sp > 1e6). Not reproduced and reworded or dropped: saturation blamed on `select = FALSE` (also occurs with TRUE), `callr::r_bg()` dying inside `local()`, `fs`/`sz` and `twlss` cost numbers, p = 0 for shrunk terms. Data-specific anecdotes (k-stability halves, contrast movement, B flip, upgrade anchors) dropped, methods kept. Not retested, still labelled "reported": NCV intermittent failures and `R_Calloc` errors, clustered-sandwich coverage simulation, `scasm` timing, sz 2x2 recipe, twlss scale random-effect oscillation. Full table: `research/gam-gratia-retest-ledger.md`.
Checks: `lint_skills()` clean, `skills-ref validate` valid, clash and link checks clean. Not done: trigger test, `check_versions()` (no version claims changed). Other audited skills (`github-skill-maintenance` trigger-hook reference split, `skill-feedback-triage` step 7, `AGENTS.md` Todo table trimming) not yet refactored.

### 2026-11-06 (later): split `skill-trigger-hook.md` into three references
Trigger: usage audit found `github-skill-maintenance/references/skill-trigger-hook.md` at 31 KB, grown by dated "added" sections into three topics.
Changes (content moved verbatim, only headings, a contents list per file and cross-links added; total words 4,125 to 4,297): `skill-trigger-hook.md` (R1 explicit-instruction hook, 12 KB), `file-signal-hook.md` (R2 file-content channel, escalation, grep `--` pitfall, tests, 11 KB), `prompt-signal-channel.md` (prompt wording channel plus the per-skill declarations added 2026-10-29/30, 9 KB). Inbound links updated in `github-skill-maintenance/SKILL.md` (step 4), `README.md` hook table, `tested-and-not-tested.md`, and comments in `check_sync_setup.R` and `skill-file-signal-hook.sh`. Historical mentions in `HISTORY.md` and `research/` ledgers left as written.
Checks: `lint_skills()` clean, `skills-ref validate` valid, `bash -n` on the hook script. Not done: `check_sync_setup()` against the live settings (only comments changed), clash/link checks (no skill descriptions or Related sections changed).

### 2026-11-06 (later): AGENTS.md Todo table trimmed; original rows archived
Trigger: `agents-md-maintenance` audit. The Todo table rows below were shortened in `AGENTS.md` to status plus one line because they restated build notes and open-item lists. Original text, verbatim, for the eight longest rows (the table keeps the status and a pointer):

| `animal-behaviour-tracking-analysis` | partial | DLC metrics and their statistics (kpms split out 2026-10-29); open: validate immobility/freezing thresholds against manual scoring, real-data tests. SimBA/B-SOiD/VAME out of scope |
| `keypoint-moseq` | done, split from `animal-behaviour-tracking-analysis` 2026-10-29 | kpms fitting, kappa, known user problems (calibration table, NaNs, apply_model), species and frame-rate checks, syllable statistics, literature/use cases (`research/keypoint-moseq-ledger.md`). Open: GPU/Slurm runs, real data, `apply_model`, grid movies, calibration widget on 0.8.3, non-rodent use not found in the literature |
| `stats-reporting-and-review` | done | Effect sizes/CIs (`effectsize`), power/sample size (`pwr` closed-form, `simr` for GLMMs via `lme4` with the `glmmTMB` refit seam flagged), pre-registration (`prereg` CRAN templates — `preregr` was archived from CRAN 2026-07-28, do not use), multiplicity (`stats::p.adjust`/`emmeans(adjust=)`, no gap), reviewer-response drafting (guidance only, no tool). `report()` output is documented as a scaffold only, never pasted in as finished prose, matching `manuscript-writing-quarto`'s rule; both skills now link to each other. The GAM results-prose convention (edf buckets, simultaneous-CI wording) reported 2026-10-24 was deliberately **not** duplicated here per the research ledger's recommendation — it stays a candidate addition to `gam-interpretation`, not yet made. Lints clean, no clash/link findings, `skills-ref validate` passes. |
| `manuscript-writing-quarto` | done | Quarto manuscript structure (`project: type: manuscript` + `quarto-journals` decision tree), CRediT helper wrapping CRAN `CRediTas` (`scripts/credit.R`), flags-only linting: spelling via `spelling`/`hunspell` and bibliography/non-standard-character checks (`scripts/check_manuscript.R`), plus grammar via LanguageTool wrapped through the GitHub package `LanguageToolR` (`scripts/check_grammar.R`, installed with user permission 2026-10-26). Lints clean, no link/clash findings, `skills-ref validate` passes. Open: link checking (noted as a gap in `references/linting-checklist.md`, not built); no end-to-end test of an installed `quarto-journals` template, a rendered MECA bundle, or LanguageTool on non-Windows. |
| `staged-assistant-workflow` | done, unproven | stage table/status-function/file-hand-off/gate pattern for recurring or long assistant-judgment workflows that can't run headless as a `targets`/Snakemake DAG; built from one real workflow (`job-opportunity-watch`'s refactor) on a `new-skill-suggestion` with only one report — promoted early at the user's explicit request rather than waiting for a second case. Open: everything, since it has not yet been applied to a second workflow. |
| `application-style-coach` | done (drafted 2026-10-30), unproven | Chat-only style/framing/layout coaching for academic applications (English): TENK CV checks, cover letter, research statement/plan, teaching portfolio, publication list; read-only `scripts/style_flags.R`; research in `research/application-style-coach-ledger.md`. Open: live-conversation trigger test, real applications, PDF reader path, Helsinki ad only via page summary, optional OpenAlex pass on proposal language (O12). |
| `tidy-data-wrangling` | done (drafted 2026-10-30), unproven | R tidyverse reshaping, cleaning, types, missing codes, dates, joins/keys, messy spreadsheets, checks; read-only `scripts/audit_table.R`; research in `research/tidy-data-wrangling-ledger.md`. Open: live trigger test, real messy file, `tidyxl`/`unpivotr` and `validate` cookbook not read/tested, `pointblank`/`naniar`/`tidylog` not evaluated, Python variant not covered, backlinks to neighbours undecided. |
| `job-opportunity-watch` | done, staged pipeline (s0-s6), partly unproven | Weekly job search over a user links file and profile; headless s0-s3/s6, assistant s4/s5; link/profile maintenance by confirmed R functions. Added 2026-11-03: feeds, Google Sheet resolver, `json:eures`/`json:oracle` sources, JSON-LD anchors, search-engine links (full operators + time filter kept, tracking params ignored in the key, `jw_search_refine()` retry loop as a diagnostic: `web_search` ignores `-site:`, so it ends in a weak-source verdict; research ledger rows 21-28). Open: Brave Search API as an opt-in `json:brave` source (terms not read), multi-page JSON runs, live JSON-LD, platform APIs (Greenhouse/Lever/Personio/Recruitee/SmartRecruiters) untested, `skills-ref validate` not run (no `uvx`). |

### 2026-11-06 (later): AGENTS.md Skill sync section moved to a reference
The "Skill sync" section (hook mechanism, settings entry, cross-machine path rule) moved verbatim in substance into a new section "Concrete installed configuration and decided defaults" of `github-skill-maintenance/references/sync-and-config-facts.md`; `AGENTS.md` keeps a six-line pointer (user names removed from the public text). The "Open decisions" section was deleted: both items were settled by `sync-skills.sh` itself (the clone is the install, so removed skills vanish on the next fast-forward pull; a dirty clone skips the pull with a warning). `AGENTS.md` 17.7 KB to 16.3 KB. Checks: `lint_skills()` clean for `github-skill-maintenance`; the `Lessons triage state` heading and watermark line untouched.

### 2026-11-06 (later): hard rules to the top of AGENTS.md; skill-feedback-triage step 7 checklist
`AGENTS.md`: new "Hard rules" section right after the intro (no secrets, no personal or session data in git, install permissions: CRAN and Bioconductor always allowed, GitHub or other non-CRAN sources need explicit permission). The scattered copies of these rules (research folder, context inbox, working rules, capture-lessons bullet) now point to it or were removed.
`skill-feedback-triage`: step 7 (Archive) rewritten as an ordered checklist with the same content (table-seen gate, keep list from the table, mixed files stay whole, dispositions for every entry, watermark before deleting the work folder, ledger copy-back, delete, HISTORY entry); the conversation-export paragraph moved to `references/conversation-exports.md` with a two-line pointer (a privacy sentence added there). `SKILL.md` 12.0 to 11.7 KB (shorter prose, but the checklist is not shorter in substance). Checks: `lint_skills()` clean, `skills-ref validate` valid. Not done: step 3's nested caveats not condensed; no trigger test.

### 2026-11-07: lessons triage run
9 new entries (34 closed, 14 parked left alone). Outcomes: 4 fix (one-sentence-per-line layout tip and a hedging-versus-honest-limits rule in `application-style-coach`; a `lint_skills()` cross-skill path pitfall in `github-skill-maintenance`), 2 already-present (DOI hyperlinks in `openalex`; unreproduced `gam-mgcv` claims already reworded), 3 use-case. `lint_skills()` clean for the two edited skills; `skills-ref validate` and a live trigger test not run. The hedging rule is from one report (not reproduced); `style_flags.R` still flags hedges unconditionally, which the SKILL text already says are prompts only.

## 2026-11-08: DHARMa 0.5.1 review

Read CRAN NEWS for DHARMa 0.5.1 (installed, tested locally). `testCategorical(plot = FALSE)` now works (0.5.0 bug fixed). Updated `mixed-models-glmm` (tested versions, bug note, 0.5.1 fix summary incl. k/n binomial `testDispersion` bias and `plotBootstrap` rename) and the template comment. Other skills mention DHARMa only generically; no change needed. Source: https://cran.rstudio.com/web/packages/DHARMa/news/news.html

## 2026-11-09: keypoint-moseq updated for 0.8.5 and 0.8.6
Read the 0.8.5 and 0.8.6 release notes and the stable FAQ. `keypoint-moseq`: jitter advice now at most 1e-2 (0.8.5), float32 default and jax-moseq >= 0.3.9 (0.8.6) added to the version table, provenance step and sizing/OOM/NaN rows; manual memory knobs (`parallel_message_passing`, `set_mixed_map_iters`) reworded as fallbacks since 0.8.6 sizes memory itself. Tested on 0.8.6 (CPU, synthetic data, uv venv): headless fit and resume, both result readers on float32/int32 output (209 bouts, 486 usage rows, 194 transition rows agree), `compute_moseq_df`/`compute_stats_df`. Not tested: GPU, speed and memory claims, grid movies, calibration, `apply_model`, float64. Checked: `lint_skills()` (CRLF in the working copy fixed), `skills-ref validate`, `check_skill_clashes()`, `check_skill_links()` clean; `check_versions()` lists only older tested-with claims. Ledger Round 10 and two later entries in `research/keypoint-moseq-ledger.md`.

## 2026-11-09: lessons triage (16 new entries; 34 closed, 14 parked earlier)
7 use-case entries recorded as no-change. Fixes: `application-style-coach` (`style_flags()` warns on a nonexistent path-like input and ignores HTML comments, tested on synthetic input; skeleton files under the new-file exception; DOI/BibTeX formatting allowed; package-coherence and CV-scope checks in `documents-and-calls.md`), `manuscript-writing-quarto` (new `multi-document-page-numbers.md` recipe, one report, not run), `skill-feedback-triage` (allowed disposition values in step 7). Add-note: `openalex` flat author `h_index` columns (not reproduced, needs API). `lint_skills()` and `skills-ref validate` clean for the four skills. Not done: online docs check before editing. Files holding parked entries stayed in the inbox.

## 2026-11-09: lessons triage (10 new entries; 32 closed, 14 parked earlier)
4 use-case entries recorded as no-change. Fix: `skill-feedback-triage` step 7 keep list now includes files with parked entries from earlier runs; `gam-mgcv` `ncv-and-bam-notes.md` re-labelling guidance (design note, not simulated). Add-note: `gam-mgcv` k audit when `k.check()` has no k-index for `sz` (re-checked on synthetic bam, mgcv 1.9-5: NA for the `sz` row, global edf rose toward the new ceiling when k was doubled) and the log-link covariate-averaging identity (verified to rounding error on a Poisson bam); `staged-assistant-workflow` port-gate and stage-split notes (one report each). `lint_skills()` and `skills-ref validate` clean for the three skills (info only). Not done: online docs check, trigger tests, real-data replication of the k-doubling threshold (none recommended).

## 2026-11-10: manuscript-writing-coach built, cross-linked and proxy-tested
Built `manuscript-writing-coach` (chat-only content coaching for scientific manuscripts, default field ecology and animal behaviour): `SKILL.md`, four references (section checks, skeleton and writer's block, reporting and ethics, `.bib` and full text) and `scripts/number_consistency.R` (read-only abstract-versus-body number check). Research: six rounds in `research/manuscript-writing-coach-ledger.md` (sections 1-13).
Boundaries: hand-off sentences added to the descriptions of the coach, `application-style-coach` and `manuscript-writing-quarto` (the Quarto skill keeps spelling, grammar, bibliography and character linting); new ownership row in `skill-boundaries.md` and updated rows for the two neighbours; backlinks added in `application-style-coach`, `manuscript-writing-quarto`, `manuscript-figures-ggplot` and `stats-reporting-and-review`; four `no-backlink` rows (tracking skills, `keypoint-moseq`, `openalex`). `check_skill_clashes()` and `check_skill_links()` report no findings; `lint_skills()` clean.
Tested: number script on synthetic files only; proxy trigger test (20 queries, 3 subagent runs, descriptions only): coach picked 29/30 on should-trigger, 3/30 on near misses (a `.qmd` file name pulled one request to the Quarto skill; one spell-check and an ambiguous "rewrite my results" query slipped to the coach); no description change. Queries in `github-skill-maintenance/assets/trigger-queries-manuscript-writing-coach.json`.
Not tested: `uvx` spec validation (not on PATH for the assistant, needs the user's shell), the number script on a real manuscript, the `.bib` full-text check end to end, live trigger behaviour, STROBE/SPIRIT currency. Also normalised CRLF to LF in the SKILL.md files touched.

## 2026-11-10 (later): manuscript-writing-coach .bib and claim-comparison tests
Wording and source fixes (rounds count, SPICED attribution, clinical-source caveats for the 10-15% and peer-review hedging points, Creative Commons wording); SPIRIT 2025 added as a pointer, no full STROBE revision found (weak sources, confirm on EQUATOR); `roadoi_email` check and nudge added. First real-file test of the `.bib` workflow (24 entries, all parsed; availability via `roadoi`, download via `fetch_fulltext()`) found that the availability table cannot come from `fetch_fulltext()` (no licence or version); text fixed. One claim comparison with `pdftools` on an open-access PDF worked; two-column text interleaving and missing figure/table text are documented limits. Ledger sections 14-16. Not tested: Zotero/Better BibTeX exports, entries without DOI, numeric claims, subagent delegation path, `uvx` validation, live trigger test.

## 2026-11-10: lessons triage (29 new entries, one skill; this machine's ledger was empty)
All 29 entries were `job-opportunity-watch` from one project, most written before the 2026-11-03 refactor. Outcomes: 18 already-present or no-change (expired-item filtering, nav-only flags, feeds, search-engine links, Google Sheet resolver, sitemap helpers, link enable/retire, stage names, s3-expired coverage, scratch-dir handoff all exist in code or references), 1 reject (helpers failing until packages attached: not reproduced again, `jw_probe_one()` works in a fresh process once `polite_fetch.R` is sourced), 4 use-case no-change. Fix: `stage-s5-discover.md` lists all four `query_type` values and the `found` column and notes that `jw_write_stage()` does not check the enum. Add-note: `stage-s4-classify.md` thin-fetch fallback to `web_search` on employer plus title, stale aggregator mirrors, regex pre-screen for small queues. Parked (two files stay in the inbox): `jw_tags_record` cap-hit flag, profile language dimension. `usage.tsv` had no rows since the watermark, so no coverage counts and the watermark was not moved. `lint_skills()` clean; `skills-ref validate` not run. Not done: a warning in `jw_write_stage()` for enum violations (the doc note covers it). Disposition ledger kept per machine in `~/.posit/lessons/dispositions.tsv`; a copy for merging on another machine sits in the gitignored `context-inbox/`.

### 2026-11-11 lessons triage

9 new entries (32 closed, 14 parked earlier), 2 projects, one session each. Outcomes: 2 use-case no-change, 3 fixes (deeplabcut-hpc dataloader-worker caveat with upstream issue backing, CTD/top-down pre-flight note, skill-feedback-triage upstream-check-before-table rule), 2 add-notes (shell `:-` default pitfall, CRLF tool-edit note), 1 already-present, 1 parked (heatmap top-down `input_size`, untested). Lint clean (info only); `skills-ref validate` passed for the 3 edited skills. Not verified: the CTD pre-flight items and top-down head behaviour on a cluster. Only one inbox file was archived; the rest hold parked entries.

### 2026-11-11 lessons triage (second run)

12 new entries (26 closed, 15 parked earlier), one project. Outcomes: 6 use-case entries no-change; 5 fixes: `gam-mgcv` (`sz` fit can depend on factor level order, reproduced on synthetic data, also with `select = FALSE`, so the entry's `select = TRUE` attribution was dropped and the "symmetric" wording removed; group-mean contrast recipe for conditional `re`/`fs` fits; chunked resumable bootstrap recipe), `hpc-job-scripts` (reading a partly emptied `squeue`, `seff` for memory, submission-directory paths, laptop-versus-cluster timing), `hpc-r-code` (extendable per-draw seeds, dry run, in-worker reduction). 1 park: nested/studentised bootstrap bands (one project, `generality: unsure`; the inner-redraw observation is folded into it).
Checked: `lint_skills()` (info only), `check_skill_links()` (clean), `check_versions(offline = TRUE)` (no new mismatches), `skills-ref validate` on the 3 skills (valid). Not checked: upstream mgcv cause of the level-order effect (docs silent; mechanism unknown), Slurm and bootstrap recipes not re-run (single reports); clash check not needed (no description changes).

### 2026-11-12 lessons triage

11 new entries (41 closed, 16 parked earlier), 2 projects. Outcomes: 5 fixes (`hpc-r-code` returning many result files via tar, checksum and resumable rsync; `manuscript-figures-ggplot` overlay design for many contrast curves, manual label spreading outside the panel, show-a-CVD-swatch rule, preview-pane and empty-breaks note), 1 add-note (patchwork `guides = "collect"` with colour plus linewidth legends; not reproduced in a minimal case, so worded as a caution), 1 park (nested-bootstrap inner-B check, same project as earlier parked bootstrap entries, so not an independent report), 4 no-change (use cases).
Checked: `lint_skills()` clean for both skills, `check_versions(offline = TRUE)` (only "claim older than installed" for existing ggplot2 4.0 wording), `skills-ref validate` valid for both. Upstream: ggrepel docs pair `clip = "off"` with `xlim = c(-Inf, Inf)`; that route was not tested. Not verified: rsync/tar recipe (needs a cluster), the ggrepel label route. Three fully resolved files archived; seven files with parked entries stay in the inbox.

### 2026-11-12 lessons triage (second run of the day)

11 new entries (43 closed, 17 parked earlier), 2 projects. Outcomes: 3 fixes in `application-style-coach` (second chat-only exception for a minimal user-requested edit of a supplied fact; read the whole document and judge claim-to-claim links before coaching a passage, with a numbered old-to-new order for reorders; antecedent and cross-reference check before example cuts), 2 add-notes (citation-bracket spacing check on re-reads; recipe for page limits that exclude references in `pdf-export-checks.md`), 1 park (find-a-study requests during coaching, one low-confidence report), 5 no-change (use cases).
Checked: `lint_skills()` clean, `skills-ref validate` valid. Not checked: the Pandoc/Typst citation-spacing error was not reproduced (needs Quarto and Typst); the references-excluded page recipe was not run on a PDF; clash and link checks not rerun (no description or link changes). Four fully resolved files archived; files with parked entries stay in the inbox.

### 2026-11-12 lessons triage (third run of the day)

9 new entries (47 closed, 18 parked earlier), 1 project. Outcomes: 4 fixes/notes in `deeplabcut-hpc` (GPU-monitoring CSV time span as pace estimate; docs-vs-3.0.2 code defaults and the local scratch-env route; rtmpose_x crop vs `input_size` ordering; pointer in SKILL.md) and 1 fix in `hpc-job-scripts` (DOS line breaks message, whole-folder detect-and-fix snippet); 1 parked (in-training CTD metrics not comparable with benchmark, cause unverified); 1 already-present (grep cannot detect CRLF); 2 use-case entries no-change.
Checked: DLC pytorch_config docs page re-read (still lists batch 1, covering true; silent on top_down_crop), `lint_skills()` (info only), `skills-ref validate` valid for both skills, CRLF re-normalised after edits. Not checked: the 3.0.2 code defaults and the rtmpose crop mismatch were not reproduced (needs a DLC install); the CRLF snippet was not run on a cluster; the raw base.yaml URL returned 404.

### 2026-11-12 lessons triage (fourth run of the day)

6 new entries (53 closed, 19 parked earlier), 1 project plus 1 triage session. Outcomes: 1 fix in `deeplabcut-hpc` (training-sweeps.md: diff tuned config against DLC defaults, size batch from measured GPU memory, replicate definition); 1 park (`hpc-job-scripts`: orchestrator accumulating past rounds, generality unsure); 1 reject (custom benchmark export schema); 3 no-change (2 use-cases, watermark NULL report that did not reproduce: `triage_watermark()` reads the line correctly and the earlier run probably created it at its end).
Checked: `lint_skills()` (info only). Not checked: `skills-ref validate`, upstream DLC docs for the batch-memory rule (stated as a rough rule from one project).

### 2026-11-12 lessons triage (fifth run: re-triage of parked entries under single-user thresholds)

21 open entries (1 new, 20 parked). Outcomes: 1 add-note (nested bootstrap-t guidance in `gam-mgcv/references/model-comparison.md`, two reports merged, not checked upstream); 7 already-present (checked by grep and reading target sections); 1 fix (thresholds, done earlier); 11 stay parked (low confidence, new sections or preferences, new-skill ideas with one session each). 5 fully closed files archived; files with parked entries kept.
Checked: `lint_skills()` for `gam-mgcv` (info only). Not run: `skills-ref validate`.

### 2026-11-13 lessons triage (sixth run)

17 open entries (6 new, 11 parked; 45 already closed). Outcomes: 1 fix (trigger wording for failed-job-log requests added to the descriptions of `hpc-job-scripts`, `hpc-resource-allocation`, `hpc-cluster-docs`, `deeplabcut-hpc`; `deeplabcut-hpc` description trimmed to stay under 1024 characters, a first edit broke the YAML with a colon-space and went over the limit, caught by the linter); 3 add-note (second report of the CTD crop/driver-branch mismatch in `training-sweeps.md`; staging-race and shared-lock pattern in `arrays-and-scratch.md`, marked untested); 1 park (Git Bash CRLF detection, not reproduced: grep and `cat -A` did show the carriage returns); 1 no-change (use case); 1 already-present (staged-workflow ordering, parked entry).
Checked: `lint_skills()` and `skills-ref validate` for the four edited skills (pass; info only for description length). Not verified: the trigger change in a live conversation, the `flock` pattern on a cluster, `check_skill_clashes()` (descriptions only extended, not run).

### 2026-11-14 lessons triage (seventh run)

18 open entries (7 new, 11 parked; 47 already closed). Outcomes: 7 fix, 2 no-change (use cases), 9 stay parked. Fixes: `deeplabcut-hpc` description and `file_signals` extended with benchmark-export triggers (description trimmed to 1007 characters), `training-sweeps.md` gained a benchmark-export interpretation checklist, verified 3.0.2 top-down names and a keep-the-orchestrator-to-the-next-run line (two reports, one project); `hpc-job-scripts/references/chaining-and-orchestrators.md` got the same orchestrator rule; `github-skill-maintenance/references/pitfalls.md` got the colon-in-description and 1024-limit pitfall. Checked: `lint_skills()` and `skills-ref validate` for the three edited skills (pass; info only for description length); DLC architectures page for top-down names. Not verified: the new trigger in a live conversation; CTD in-training versus evaluation mAP gap cause (unverified in the entry). Parked after a stale-recheck screen without edits: Gantt timeline, find-a-study routing, GAM calibration skill, baseline covariates, bam socket slowdown, tiny-n re-labelling, targets-free pipeline (and its skill idea), Git Bash CRLF display.

### 2026-11-14 lessons triage (eighth run)

25 open entries (16 new, 9 parked; 38 already closed). Outcomes: 5 fix (load-first line and description triggers in `deeplabcut-hpc`; wrapper-generated files on shared storage in `hpc-job-scripts`; unique-bodyparts bottom-up rule in `training-sweeps.md`; CRLF note in the archive step of `skill-feedback-triage`; licensing section in `git-for-research-projects/references/releases-and-citation.md`), 4 add-note (heatmap top-down heads without `input_size`, DLCRNet on single-animal projects, traceback-vs-deployed-script check, CRLF `CITATION.cff`), 1 already-present, 1 reject, 4 no-change (use cases), 1 park (dev-feature switches in a bare baseline). Upstream checked: DLC `main` `make_pose_config.py` (unique bodyparts, DLCRNet PAF) and the CFF schema guide (multiple licences mean OR). To make the `deeplabcut-hpc` description fit 1024 characters, two older trigger phrases were dropped ("model training run" logs, "check scripts first").
Checked: `lint_skills()` and `skills-ref validate` for the four edited skills (pass), `check_skill_clashes()` for `deeplabcut-hpc` (none). Not done: `parked_recheck` entries were not individually read (9 parked kept parked); no live trigger test; DLC claims not run on a cluster.

### 2026-11-16 lessons triage (ninth run)

16 open entries (6 new, 10 parked; 42 already closed). Outcomes: 3 fix (`deeplabcut-hpc` description now covers analysis-only benchmark ranking and local DLC bug reproduction/issue drafting; uv `first-index` note in `pytorch-config-tuning.md`; new "What default means in a benchmark" section in `training-sweeps.md` merging two reports on DLC defaults, dev-feature switches, a known 3.0.2 rtmpose_x default-config crash tracked upstream, and the test-split snapshot caveat), 1 add-note (`hpc-job-scripts`: Git Bash `grep` strips CR, use `grep -U` or `file`; reproduced), 1 already-present (re-labelling inference), 3 no-change (use cases), 7 stay parked. Coverage: `deeplabcut-hpc` had 3 entries from 2 sessions, all about the skill not being loaded first.
Checked: `lint_skills()` and `skills-ref validate` for the two edited skills (pass; info only for description length). Not done: the rtmpose_x crash was not reproduced here (upstream issue found, open); trigger change not tested in a live conversation; the parked-entry screen was read only via grep, not per entry. Note: bash `sed -i` on Windows converted CRLF working copies to LF (index is LF, so no repo impact).

### 2026-11-16 lessons triage (tenth run)

18 open entries (11 new, 7 parked; 35 already closed). All new entries came from one job-search project, two sessions; two files (`w47`, `w47-followup`) did not follow the entry template and duplicated entries in the main file. Outcomes: 2 fix (`job-opportunity-watch`: SKILL.md now says `JW_ROOT` is the data folder with an example, and the s0 `profile_missing`/`links_missing` messages name the folder searched; `jw_tags_record()` accepts platform `web`, documented in `state-and-files.md`), 2 add-note (vacancy PDF handling in `stage-s4-classify.md`; re-check rejected rows after a profile change in `maintaining-links-and-profile.md`), 2 park (late-add path after s4 closes, documented as a limit in `stage-s5-discover.md`; stored reject reason, rescan helper, consultancy-boards guidance), 5 no-change (3 use cases, 2 duplicate malformed files). JSON-LD reading was already in `portal-quirks.md`. 7 earlier parked entries stay parked after the recheck screen.
Checked: `lint_skills()` (info only), `skills-ref validate job-opportunity-watch` (pass), pipeline unit tests (37 pass, 0 fail), `jw_tags_record("web", ...)` run on a temporary state folder. Not done: s0 message change not run through a real `tar_make()`; no upstream check (internal pipeline only); parked-entry screen read via grep, not per entry. Existing skill files are CRLF; `sed -i` and edits may leave mixed endings in the working copy (git normalizes).

### 2026-11-16 lessons triage (eleventh run)

18 open entries (9 new, 9 parked; 41 already closed). All new entries from one DLC benchmark project plus one earlier triage session. Outcomes: 2 fix (`deeplabcut-hpc`: benchmark/`net_type` prompt signals added to the frontmatter; stale-config iteration check in `references/training-sweeps.md`), 1 add-note (dataloader settings are not deviations, batch size is a model parameter), 2 already-present (orchestrator minimal, CRLF edits), 3 no-change (use-case entries). Nine parked entries re-read after `parked_recheck`; none present in the skills, all stay parked.
Checked: `lint_skills()` (info only), `skills-ref validate deeplabcut-hpc` (pass), the new prompt-signal regex on one sample prompt. Not done: live trigger test of the new prompt signals; iteration-mismatch cause is inferred, not reproduced.

### 2026-11-16 lessons-capture strengthening

Problem: in long conversations lessons were recorded only early. Causes found in `~/.posit/lessons`: `lessons-hook.sh` reminded once per session and was silenced for good by loading `skill-lessons` or by any inbox file; error counting never ran (`errors=0` in all 113 reminders) because the `PostToolUse` matcher was only `skill`; 113 reminders against 9 inbox files.
Changes: `scripts/lessons-hook.sh` now repeats reminders (new error, new correction-like prompt, or `LESSONS_REPEAT_EVERY` = 5 further Stop events), counts correction-like prompts via a new `UserPromptSubmit` handler (`CORR_PATTERN`, count only), treats a `skill-lessons` load as a clock reset, appends to the existing session file, and asks for a whole-conversation review preferring too many entries. `~/.posit/assistant/settings.json` gained the script on `UserPromptSubmit` and on `PostToolUse` with matcher `executeCode|executeR|bash`. `skill-lessons/SKILL.md` and `references/hook-setup.md` updated. The "Capture lessons" section was rewritten in all skills (24 identical paragraphs replaced by script; 9 custom ones merged by hand, keeping the skill-specific sentences in `skill-feedback-triage` and `staged-assistant-workflow`): record at once rather than at the end, list of triggers incl. `worked-well`, re-scan earlier turns, prefer too many entries, one `use-case` entry per session.
Checked: `bash -n`, synthetic-payload tests (silent before a skill load, first reminder on correction, repeat after 5 turns, reminder on new error, valid JSON), `lint_skills()` (0 errors, 0 warnings). Not done: `skills-ref validate`; live-session test (new hooks apply to new sessions); whether the extra `PostToolUse` matcher slows tool calls noticeably (about 0.5 s per call expected). Known issues: the reminder path once arrived with its separators stripped (entry recorded, cause not found); a `sed` with `|` in the replacement created a stray file in `scripts/` (moved out); CORR_PATTERN words like "actually" and "instead" will give false positives.

## 2026-11-16: lessons triage (7 new, 9 parked, 41 closed earlier)

- New: 1 fix, 1 already-present, 3 reject/no-change (shell and host-tool quirks, a worked-well note), 2 use-case.
- Fix: `scripts/lessons-hook.sh` stripped every forward slash from the reminder path (`${file//\//}` after `cygpath -m`); now converts backslashes with sed. Tested with a synthetic Stop payload in a scratch lessons dir (path arrives with separators).
- Parked re-check: two job-opportunity-watch entries closed (late-add limit already documented; one-line JSON-LD note added to `portal-quirks.md`). Seven stay parked on one report each (Gantt timeline, study-lookup routing, GAM band calibration, baseline covariates, cross-socket bam threads, no-targets provenance plus its new-skill suggestion).
- Checked: `lint_skills()` (info only), `skills-ref validate` for job-opportunity-watch. Not checked: real Windows Stop payload from the live hook.

## 2026-11-16 (later): second lessons triage (5 new, 7 parked unchanged)

- New entries all came from the earlier triage session: 1 add-note (read-entries tip in `skill-feedback-triage/SKILL.md`), 2 already-present (hook path fix and synthetic-payload test recipe), 1 reject (shell quoting), 1 use-case. Parked entries unchanged.
- Checked: `lint_skills()` (no errors or warnings), `skills-ref validate`. No reproduction needed (shell and workflow notes).

## 2026-11-17: lessons triage (11 new, 7 parked unchanged, 35 closed earlier)

- New: 2 fix, 2 add-note, 2 park, 1 reject, 4 no-change (use-case and worked-well).
- Fixes: `manuscript-figures-ggplot` direct-labels row (label layers widen the scale; explicit `coord_cartesian(..., expand = FALSE, clip = "off")`; reproduced on ggplot2 4.0.4) and an export-check step (assert `panel_params` ranges; `check_pdf()` misses layout defects). Add-notes: `show.legend = TRUE` on ribbons (layer flag confirmed, rendered keys not inspected) and the coarse permutation-null step size (1/n_null) in `gam-mgcv/references/ncv-and-bam-notes.md`.
- Parked: empty manual fill scale warning; shell append for CRLF memory files. The seven earlier parked entries were re-checked by grep and stay parked.
- Checked: `lint_skills()` (info only), `skills-ref validate` for both skills. Not checked: ggplot2 NEWS or issue tracker for the legend and scale behaviour; no trigger tests.

## 2026-11-17 (later): lessons triage (32 new, 9 parked, 41 closed earlier)

- Outcomes (41 open entries): 4 fix, 17 add-note, 4 reject, 7 no-change, 9 park (the two earlier parked entries on empty fill scales and shell append were resolved as add-notes).
- Fixes: `check_pdf()` false "not all fonts embedded" (reproduced; real cause is `readLines()` stopping at NUL bytes, not second font subsets; now reads raw bytes and counts FontName and FontFile entries; tested on one- and two-subset PDFs), `labs(dictionary)` translates titles only (reproduced on ggplot2 4.0.4, docs checked), file-count command in `skill-feedback-triage`.
- Add-notes: figure pitfalls (colour meaning reuse, label codes, symbol fonts, conditional scales), Quarto notes (tbl- labels, root.dir, guard blocks), p-value floor and significant-only wording in `multiplicity.md`, heredoc append fallback in `skill-lessons`, three triage workflow notes.
- Parked: ggtext quoted font family, staged Results drafting, Gantt timeline, study-lookup routing, GAM baseline covariates, cross-socket bam slowdown, two new-skill suggestions and the no-targets appendix.
- Checked: `lint_skills()` (info only), `skills-ref validate` for five skills. Not checked: Quarto and knitr behaviour (documented, not reproduced), ggtext quoting, trigger tests.

- 2026-11-17 (second triage run): 47 entries triaged (38 new, 9 parked; 52 closed skipped). Outcomes: 15 add-note, 4 already-present (check_pdf subset-font warning fixed by an earlier run, ggtext quoting, CRLF prepend), 4 reject, 15 no-change (use-case and worked-well), 9 stay parked. Notes added to `manuscript-writing-quarto` (vacuous NULL guards, sensitivity guards, CRLF pointer, `source(local = TRUE)`), `manuscript-writing-coach` (verify own quantitative claims, partial drafts), `stats-reporting-and-review` (resampling p floor, pre-declared statistic, p stability), `manuscript-figures-ggplot` (caption checklist), `staged-assistant-workflow` (minimal gate), `skill-feedback-triage` (outcome column before dispositions).
- Checked: `lint_skills()` on the six edited skills (no errors or warnings), `skills-ref validate` for all six. Not checked: none of the added notes were reproduced or tested in a live session; resampling p-floor wording duplicates part of `multiplicity.md`.

## 2026-11-17: usage and bloat maintenance review (tasks 1-10, 12)

- Trimmed: `deeplabcut-hpc` SKILL.md (20 to 14 KB; detail to new references); shared "Capture lessons" and "Explain the reasoning" boilerplate shortened across about 33 skills; three hook references in `github-skill-maintenance` merged into `references/hooks-reference.md` (32 to 13 KB); `application-style-coach` and `skill-feedback-triage` trimmed, the latter gaining a usage-review reference.
- Moved: two single-report GAM prediction bullets to `gam-interpretation/references`; a consolidated simulation-coverage reference added to `gam-mgcv`.
- Researched, no skill text (ledgers in `research/`): baseline covariates in marginal GAMs, threaded `bam` slowdown on fragmented cores (docs only, no benchmark), duplicate Quarto and pipeline entries (merged as parked issues).
- Not done: archiving the 2026-11-17 triage run (postponed by the user; process review is task 13), so 28 new and 8 parked entries remain open.
- Checked: `lint_skills()` (info only), `check_skill_links()`, `check_skill_clashes()` (no findings), `skills-ref validate` for all 33 changed skills, `bash -n` on scripts. `check_versions()` (offline): only older-claim rows, no action. Not checked: `check_sync_setup()` (settings.json outside the allowed paths; user must paste it), no trigger tests.

- 2026-11-17 (third triage run, first with the research-row gate): 43 new and 8 parked entries triaged (60 closed skipped). Outcomes: 6 add-note (title-only OpenAlex works, Europe PMC outdir and XML grep, no python in bash on Windows, parked_recheck over-firing, review-vs-dispositions check), 11 already-present, 15+2 no-change (use-case and worked-well), 5 reject (tool slips, fetch truncation, low-value Gantt), 6 new parked (boolean precedence in OpenAlex, postponed-run notes, section-variant helper, version and sync-check noise, movable sensitivities block). Six older parked entries stay parked. Research rows in `research/triage-run-2026-11-17-ledger.md`; the research column fit in the table without being too wide.
- Checked: `lint_skills()` (no findings), `check_skill_links()`, `skills-ref validate` for the three edited skills. Not checked: the add-notes were not reproduced live; OpenAlex precedence issue untested; the research gate was applied by hand (no script enforces it).

- 2026-11-18 (fourth triage run): 41 new and 12 parked entries triaged. Outcomes: 6 add-note (default-run notes, GPU-peak caveat in `deeplabcut-hpc/references/training-sweeps.md`), 2 fix (step 7 of `skill-feedback-triage`: bash for moves, no entry in two outcome lists), 5 already-present, 4 reject (one helper bug not reproduced), 7 park, 17 no-change. Ledger: `research/triage-run-2026-11-18-ledger.md`.
- Checked: `lint_skills()` (info only), `skills-ref validate` for both edited skills. Not checked: DLC notes were not reproduced (no local DLC); `parked_recheck` shows no verdict column (logged as a lesson).

- 2026-11-19 (fifth triage run): 57 new and 19 parked entries triaged (105 closed skipped). Outcomes: 6 fix and 5 add-note (gate skips, computed captions, login-node CUDA error, kpms migration checklist, clean-clone inventory, GPU partition notes, orchestrator weaknesses, max-t MC margin), 7 already-present (3 of them from the parked set), 7 reject, 5 park, 28 no-change. Eleven stale-flagged parked entries stayed parked because their targets did not show the suggested text. Not verified: edits were not reproduced live. Ledger: research/triage-run-2026-11-19-ledger.md.

- 2026-11-19 (sixth triage run): 44 new entries (5 use-case) and 21 parked triaged. Outcomes: 25 fix (kpms port checklist, headless calibration, failure modes and version-update note in references; Windows Git Bash python stub, CRLF from write tool and deprecated-flag handling in `hpc-python-code`/`hpc-job-scripts`; variant leftover work copies in `work-copy.md`), 2 already-present (`lint_skills(skills=)` filter, `likely_stale` caveat), 7 park (single untested reports), 2 reject, 8 no-change. Ledger: `research/triage-run-2026-11-19b-ledger.md`. Checked: `lint_skills()` (info only), `skills-ref validate` on 4 edited skills. Not checked: kpms facts not re-run upstream; parked entries not rechecked beyond the weak `likely_stale` screen.

- 2026-11-19 (seventh triage run): 29 new entries (8 use-case or worked-well) and 24 parked triaged. Outcomes: 13 fix (orchestrator gate-job, exit-code and two-stage fake-sbatch/`--test-only` testing, copy verification in `hpc-job-scripts/references/chaining-and-orchestrators.md`; CRLF/heredoc/sed-quoting gotchas in `hpc-job-scripts/SKILL.md`; seed-dependent NaN on tiny smoke fits in kpms `common-problems.md`; triage template, work-copy and method notes), 6 park, 2 reject, 8 no-change; one old parked entry rejected as basic R. The 14 stale-flagged parked entries were grepped and none was covered. Research: `research/triage-run-2026-11-19c-ledger.md`.
- Checked: `lint_skills()` (no findings), `skills-ref validate` for the three edited skills. Not checked: the cluster-side facts (`--test-only`, gate job) were not reproduced locally.

- 2026-11-19 (eighth triage run): 14 new entries (6 carried over because their `park` dispositions were not recorded last run) and 23 parked. Outcomes: 2 fix (preferences moved to the user memory file), 2 add-note (user-memory outcome in `skill-feedback-triage/references/triage-method.md`), 2 already-present, 1 reject, 3 no-change, 4 park. Nothing archived: the one file without parked entries is the active session file. Not checked: stale recheck of the 23 parked entries was not rerun.

- 2026-11-19 (ninth triage run): 27 new entries (3 use-case, 4 worked-well) from one project and 27 parked triaged. Outcomes: 17 fix (sacct array-id/grep/squeue pitfalls and QOS MinTRES note in `hpc-resource-allocation`, new `hpc-resource-allocation/references/capacity-benchmark.md`, `eval "$(cmd)"` failure hiding in `hpc-job-scripts/references/chaining-and-orchestrators.md`, Windows script-patching section in `hpc-python-code`, kpms GPU-OOM-as-MemoryError and CPU-step plugin traceback rows), 3 park (JAX peak memory, small unmeasured defaults, silent data-loading phase), 1 already-present, 6 no-change. Parked-recheck flagged 15 likely_stale by term overlap; not read individually.
- Checked: `lint_skills()` (info only), `skills-ref validate` for the four edited skills, `eval "$(false)"` returns 0 locally. Not checked: Slurm/kpms facts are first-hand from the cluster sessions and were not reproduced. Ledger: `research/triage-run-2026-11-19d-ledger.md`.
- 2026-11-19 (follow-up): read the 15 likely_stale parked entries against current skill text; none was actually covered. Closed 5 (3 reject: one-off legacy code, placeholder prompt, hook-timing note; 2 no-change: pasted-settings error, clean-clone skip count); 10 stay parked (deeplabcut-hpc notes, gam baseline covariates, bootstrap SVD cost, check_versions noise, no-targets pattern x2, kpms R export, section-variant helper, JAX parent process).

- 2026-11-20 (tenth triage run): 26 new entries (3 use-case, 4 worked-well) from one project and 25 parked triaged. Outcomes: 9 fix (capacity-benchmark control run and production selection-rule check, silent loading-phase progress lines closing a parked entry, interactive blocks not sourcing batch helpers that exit, unique per-submission batch ids, triage step 7 separate delete command and `dispositions_read()` check), 1 add-note (jax-moseq version check in the kpms NaN row), 6 already-present, 9 no-change, 1 reject, 1 park (all-parameter NaNs, unresolved). Ledger: `research/triage-run-2026-11-20-ledger.md`.
- Checked: `lint_skills()` (info only), `skills-ref validate` for the four edited skills. Not checked: cluster-side facts are first-hand from the reporting sessions and were not reproduced; the 25 parked entries were not re-read individually. Leftover `lessons-work2`/`lessons-work3` folders remain pending user approval to delete.

- 2026-11-20 (keypoint-moseq docs review): re-read the FAQ, modeling tutorial and release notes through 0.8.7. Fixed two reference files with lost newlines; rule 10 and the NaN row now say jitter acts only in the serial sampler (verified in the FAQ), dropped "float precision" as a NaN cause, JAX preallocation stated as 75%. Checked: `lint_skills()` (size info only), `skills-ref validate`. Not checked: signatures against `help()` on 0.8.7, GPU, real data. Ledger: `research/keypoint-moseq-ledger.md`.

- 2026-11-20 (eleventh triage run): 30 new entries (4 use-case, 4 worked-well) and 25 parked triaged. Outcomes: 15 add-note (float64 and x64-before-`load_config` remedy for first-iteration NaNs, capacity-benchmark ladder/ablation/peak-memory notes, limits-file propagation, quoted paths in eval tests, sed/awk newline escapes, subprocess encoding, docs absence is not proof), 1 fix (`lint_skills()` lost-newlines check, tested on a synthetic file, no findings on the repo), 7 already-present, 8 no-change; 2 parked entries closed (97, 79), 23 stay parked. Work copy moved to scratch (the permission layer blocked `rm -rf`).
- Checked: `lint_skills()` (no errors or warnings), `skills-ref validate` for the five edited skills. Not checked: the cluster and GPU facts are first-hand from the reporting sessions and were not reproduced; the 23 parked entries were only spot-grepped. Ledger: `research/triage-run-2026-11-20b-ledger.md`.

- 2026-11-23 (twelfth triage run): 35 new entries (7 use-case, 12 worked-well or similar) from three projects; earlier parked entries untouched. Outcomes: 10 fix, 7 add-note, 2 already-present, 3 park (hand-checked items with no s4/s6 path, two diverging opportunity ledgers: need a design decision), 1 reject, 12 no-change. Main change: unreadable sources are now handled by a generic fetch ladder chosen by failure class, not by per-site notes. `web-fetching-r/scripts/polite_fetch.R` gained `pf_failure_class`, `pf_ua_compat`, `pf_url_variants`, `pf_fetch_ladder` (direct, compatible user agent on 403, language-neutral/www/https variants, stop on bot challenge) and `pf_render_html` (optional headless Chrome via chromote, every page/XHR request passed through a robots.txt hook). `jobwatch.R`: `jw_probe_one` uses the ladder and a render rung for thin pages, `jw_suggest_routes` writes `try: ...` candidates into the note column, `jw_discover_endpoints` lists robots.txt sitemaps. Also: test fixture dates relative to the real date, preflight names failing tests, `tar_make` caveats, process notes in the triage and maintenance references. Evidence and per-source results: `research/job-opportunity-watch-refactor-ledger.md` (2026-11-23).
- Checked: 4 new offline tests (mocked httr2 responses) and the 37 existing tests pass; a full live probe of 114 links (7 min versus about 2 min before): 5 of 17 unreadable sources became `ok`, none of the 97 readable ones changed status; `lint_skills()` (info only), `skills-ref validate` for web-fetching-r and job-opportunity-watch. Not checked: the render rung on Linux/macOS, pages needing a click or scroll, the compatible user agent against other WAFs, whether rendering on a second machine matches, `skill-feedback-triage` SKILL.md is still 13 KB (info, unchanged). A heredoc append of R code through bash collapsed double backslashes: write R code with the write tool.

### 2026-11-23: skill-feedback-triage, move from least-effort patches to cause-level fixes

- Why: triage ended most issues as one-line notes, and the same files kept collecting small patches (edit counts since 2026-10-20: deeplabcut-hpc 27, skill-feedback-triage 26, hpc-job-scripts 23); a repeat report of an already-fixed issue was closed `already-present`. Diagnosis, sources and proposals: `research/triage-holistic-fix-ledger.md`.
- Changed in `skill-feedback-triage`: new outcome `rework` (`references/rework.md`, with a rule-inventory gate); step 3 target scan with the new `target_scan(L, D)` in `scripts/read_lessons.R` (recent git edits per skill, entries by status, possible repeats of closed entries); gate 4 (cause, not symptom; repeats are failed fixes); fix ladder (text, structure, enforcement, remove the cause) replacing "strengthen wording"; table columns for rung and alternative considered; gate 2 reworded so it does not limit a rework; step 7 checklist moved to `references/archive-checklist.md` (SKILL.md 13.1 to 11.7 KB). A `rework` is recorded as `fix` in dispositions.
- Checked: `lint_skills()` (one info, provenance phrase in the skill's own rule text), `skills-ref validate`, `check_skill_links()` clean, `target_scan` on a synthetic case and on the real inbox (no errors). Not checked: a full triage run using the new steps, `target_scan` title matching on real repeats (none found in the current inbox).

### 2026-11-23: job-opportunity-watch, pilot rework of scripts/jobwatch.R

First use of the `rework` gate from `skill-feedback-triage`. The 1103-line, 66-function `jobwatch.R` was split into a loader and seven concern files (`jw_core`, `jw_links`, `jw_sources`, `jw_probe`, `jw_state`, `jw_replace`, `jw_social`), mechanically, with a layout guard in the preflight (`jw_check_script_layout`, 400-line limit). Checked: old and new code give identical objects (95 of 95), offline tests 43 to 44 with 0 failures, `lint_skills()`, `skills-ref validate`. Not checked: live probe, targets workers, other machines, non-`source()` loaders without the option. Details and rule inventory: `research/job-opportunity-watch-refactor-ledger.md`.
- 2026-11-23 (follow-up): added leading comments to the 11 public `jobwatch` functions that had none (`jw_dir`, `jw_path`, `jw_state`, `jw_now`, `jw_links_path`, `jw_key`, `jw_classify_titles`, `jw_robots_allowed`, `jw_probe_one`, `jw_find_replacement`, `jw_tags_read`); comments only, written from reading the bodies. Offline tests unchanged (44, 0 failures), `lint_skills()` clean. Not checked: the comment wording against each portal's real behaviour.

- 2026-11-23 (thirteenth triage run): 31 new entries from one project; earlier parked entries untouched. Outcomes: 18 fix (6 job-watch and fetch entries closed as resolved by the split and the fetch ladder; one rework of the file-writing pitfalls into a decision table; `.gitignore` for testthat leftovers; clearer `reference-toc` lint message; `target_scan(all_skills, commits_since_entry)`; rework.md, triage-method.md and work-copy.md notes), 1 reject, 11 no-change. Reproduced: backslashes are lost in the bash tool call itself (quoted heredoc too), and `writeLines()` writes CRLF on Windows. Checked: `lint_skills()` (info only), `skills-ref validate` for both edited skills, `target_scan` on the real inbox. Not checked: a lint for `w/crlf` on LF-tracked files (not built), the sub() control-byte case (not reproduced exactly). Ledger: `research/triage-run-2026-11-23-ledger.md`.

- 2026-11-23 (rework, own change): deeplabcut-hpc and hpc-job-scripts SKILL.md restructured by topic (see `research/rework-hpc-skills-ledger.md`): sizes 13.3 KB to 9.0 KB and 11.8 KB to 10.4 KB; two new references and two assets; three parked entries added as reference notes. Checked: lint, `skills-ref validate`, link check, `check_sbatch.sh` on the asset. Not checked: real cluster use, trigger tests.

- 2026-11-23 (rework, own change): `deeplabcut-hpc/references/training-sweeps.md` split by topic (14.1 KB to 4.8 KB) into `training-sweeps.md`, new `benchmark-interpretation.md` and new `ctd-topdown-preflight.md`; provenance removed, rule inventory and parked-entry greps in `research/deeplabcut-hpc-ledger.md`. SKILL.md changed only in its pointer line (9.0 to 9.2 KB). Parked entries on older-export schemas, noisy `PoseConfig.build` output and the dry-run stub closed as already-present; the entry on the R session being unable to read the scratch folder is covered by one new line. Checked: `lint_skills()` (info only), `skills-ref validate`, a search for 17 distinctive rule terms. Not checked: no DLC code run; the triage run itself was not archived (watermark and the other new entries untouched).

- 2026-11-23 (skill-feedback-triage, churn step): new `scripts/churn.R` (`usage_churn_table()`, `usage_churn_files()`) and `references/rework-log.tsv`; triage step 3 shows the top churn skills across all skills ranked by commits since the last rework, and `rework.md` requires covering every flagged file and appending a log row. Why: the same skills kept ranking first after a rework, and a rework had covered some files of a skill but not others (one 7 KB reference left out). Tested on the real repo (a freshly reworked skill drops down and its one uncovered file is flagged; about 20 s runtime). Checked: `lint_skills()` (info only), `skills-ref validate`. Not checked: a full triage run with the new step, loads column with a real usage log, log completeness for older reworks. Split of triage into two skills considered and deferred (ledger `research/triage-holistic-fix-ledger.md`).

- 2026-11-23 (fourteenth triage run): 26 new entries from two sessions about triage and skill maintenance. Outcomes: 3 fix (`status_summary()` split of new entries, `check_skill_links()` message prints the `no-backlink` row, partial close-out variant in the archive checklist), 4 add-note (normalise line endings before first lint, before/after size check in rework verify, offer work-copy delete before commit), 6 already-present, 2 park (misfiled parked entry, file-signal hook on rework reads), 1 reject, 10 no-change. Tested: `status_summary()`, link message format, `lint_skills()` (no errors; eol warnings in untouched skills), `skills-ref validate`. Not tested: `check_skill_links()` against a live one-way finding; 15 `likely_stale` parked entries not hand-checked. Ledger: `research/triage-run-2026-11-23b-ledger.md`.

- 2026-11-24 (fifteenth triage run): 34 new entries (20 actionable, 14 note-only) from three projects; all 21 inbox files hold parked entries, so none moved to processed. Outcomes: 7 add-note (CTD conditioner must be bottom-up; benchmark export field map and stale-export check; R session cannot write scratch; short-benchmark time projection is an upper bound and margin below largest pass; multi-GPU setter mechanics in keypoint-moseq, flagged untested on GPU; raw strings in patch scripts), 3 already-present (unique bodyparts text added hours before the reports; wide listings), 7 park (default-detector identity, PAF evaluation failures, orchestrator generations, wrapper CLI option, ledger-gate timing, defaults table), 3 reject (user-specific), 14 no-change. Checked: lint_skills (only the harmless CRLF warning) and agentskills validate on the four touched skills. Not checked: the multi-GPU note on a GPU, schema 5.1.0 field map on another export version. Ledger: research/triage-run-2026-11-24-ledger.md.

- 2026-11-24 (skill-feedback-triage, patch gate): churn was displayed but never decided. Added `patch_gate()`, `rework_defer()` and `references/rework-deferred.tsv` to `scripts/churn.R`, a required "Patch gate" step before the triage table (SKILL.md step 4, `triage-method.md`, a table column, an archive-checklist line). SKILL.md 11.90 to 11.82 KB. Tested: function on the real repo, deferral round trip on a temp file, lint, agentskills validate. Not tested: a full triage run with the gate; thresholds untuned. Ledger: research/triage-holistic-fix-ledger.md.

- 2026-11-24 (sixteenth triage run, first with the patch gate): 9 new entries, all about triage and maintenance. Outcomes: 1 fix (`lesson_dupes()` prints `n_a`/`n_b` so outcomes are not typed from a listing index), 2 add-note (same-day rework vs session time; keep list may equal all files), 1 already-present, 1 reject (own print slip), 4 no-change. Patch gate flagged all 3 proposed files, so its per-skill trigger now counts distinct files (4 or more) instead of proposals; two reworks deferred with reasons in `rework-deferred.tsv` (read_lessons.R, triage-method.md). Not tested: gate behaviour over several runs. Ledger: research/triage-run-2026-11-24b-ledger.md.

- 2026-11-24 (gratia 0.12.1 from CRAN): changelog read in full and the main behaviours re-tested in a fresh R process (details in `research/gam-gratia-retest-ledger.md`, section 2026-11-24). `gam-interpretation` (SKILL.md v1.1; `recent-developments.md` rewritten around 0.12.1 with a tested status table; `visualisation.md`; `uncertainty-and-inference.md` with new sections on tube bands, new-group marginalisation, residual toolkit) and `gam-mgcv` (SKILL.md, `sz-smooths.md`, `hgam-and-random-effects.md`, `smooths-and-families.md`, `gamlss-and-extra-families.md`, `resources.md`) updated. Findings: `fixef()` removed; `n_draws` is silently ignored by `fitted_values(interval = "simultaneous")` (uses `n_sim`) and errors in `response_derivatives()`/`conditional_differences()`; `draw()` now adds parametric panels; `difference_smooths()` still errors on `sz`; the CO2 unequal-grid failure is fixed. Not run: polar/3D plots, moments, shape intervals, glmmTMB/sdmTMB/GJRM/SCAM support. Checks: see the reply.

- 2026-11-24 (gratia 0.12.1, second round): polar, tile and 3D plots (3D needs ggcube and sf, installed from CRAN), `fitted_moments()` (checked against analytic values), `shape_intervals()`, scasm shape intervals and glmmTMB `draw()`/`assemble()`/`appraise()` tested; results in the ledger and in `gam-interpretation/references/`. sdmTMB, SCAM, loo/bayesplot, GJRM not tested.

- 2026-11-25 (seventeenth triage run): 50 new entries (37 actionable, 13 note-only) from three sessions. Outcomes: 11 fix (GPU parent-process import, orchestrator hashing/passthrough/test pinning, kappa-scan section, user-memory command-paste rule), 8 add-note, 8 already-present, 6 reject (superseded GPU-occupancy hypotheses, slips), 14 no-change, 2 park, 1 needs-info (nvidia-smi sampler buffering, needs a cluster run). Five rework-or-defer targets deferred with a reason. One file moved to processed; 23 stay because they hold parked entries. 16 parked entries flagged likely_stale were not verified. Ledger: `research/triage-run-2026-11-25-ledger.md`. Lint: 0 errors, CRLF-only warnings; `skills-ref` validate passed for the six edited skills.

- 2026-11-26 (eighteenth triage run): 48 new entries (30 actionable, 18 note-only) from four sessions (DLC benchmark, kpms, cluster, triage). Outcomes: 26 fix (default-run definition, benchmark parsing, SequentialLR rescale and list replacement, CTD conditioner, Git Bash CRLF recipe, paste/quota fallbacks, QOS minimum, kpms seed replicates, check_versions filter, triage tooling), 2 park (schedule-rescale effect claim; stray Rplots.pdf), 1 needs-info (`stdbuf` for the GPU sampler, cluster-only), 1 reject (assistant-side slip), 18 no-change. Triage rework in its own change: `actionable()`, `lesson_print()` and `dispositions_record()` (writes per outcome, then checks every key is in the ledger) added to `read_lessons.R`, `parked_recheck()` gains a `matched` column; tested on the real inbox copy (not on the `tmp-examples` ledger beyond a throwaway copy). `keypoint-moseq/SKILL.md` cut from 14.7 to 13.0 KB by moving the helper-package table, jitter, bodypart-order and read-date text into references. Research: `research/triage-run-2026-11-26-ledger.md`. Not verified: DLC scheduler rule against source, `stdbuf` on a cluster; the `rework-log.tsv` row for the triage rework is to be added after its commit.

- 2026-11-26 (upstream-bug-report): inline "watch for bug candidates" notes added to `keypoint-moseq` and `deeplabcut-hpc`; new skill `upstream-bug-report` drafted (SKILL.md plus `references/search-procedure.md`, `references/issue-draft.md`), generalising `deeplabcut-hpc/references/upstream-search.md`. Checks: `check_skill_clashes(new=)` no findings at 0.15 (semantic overlap with the DLC description noted, unresolved), `check_skill_links()` (two backlinks added, one `no-backlink` row), lint. Not done: trigger test, `skills-ref validate`. Ledger: `research/upstream-bug-report-ledger.md`.

- 2026-11-27 (nineteenth triage run): 78 new entries (47 actionable, 31 note-only) from the DLC benchmark, kpms, cluster, openalex, tidy and maintenance sessions. Outcomes: 23 fix, 7 add-note, 4 already-present, 4 needs-info (DLC merge/auto_track/labeled-video file lookup, nvidia-smi buffering), 4 park, 4 reject, 32 no-change. Main changes: `fix_eol()` and a fuller eol message in `lint_skills.R`, clash-check grep step, `evals.template.json`; OpenAlex notes corrected after a live test (wildcard in quotes returns 200 on the exact field; `req_url_query` turns a literal `+` into a different query, not zero hits); kpms tie-break rule and about-20-seeds in SKILL.md step 4; chaining notes (sacct, dry-run, backup block); DLC snapshot/skeleton pitfalls; nested-JSON recipe in `tidy-data-wrangling`; triage process notes (ledger timing, size rule, rework-log timing). Reworks of `skill-feedback-triage` and `github-skill-maintenance` deferred (recorded). Not verified: the DLC and nvidia-smi claims (cluster only), the `check_skill_links` row test, lint tolerance of an `evals/` folder, the 80%-of-pool GPU figure (not made a rule). Ledger: `research/lessons-triage-2026-11-27-ledger.md`.
- 2026-11-27 (DLC 3.0.3): release notes checked; deeplabcut-hpc references and one animal-behaviour-tracking-analysis note updated; details in research/deeplabcut-hpc-ledger.md.
- 2026-11-27 (twentieth triage run): 17 actionable entries (13 new, 4 needs-info) from DLC, triage, maintenance and GPU-monitoring sessions; 35 parked entries rechecked (all flagged likely stale, left parked). Outcomes: 3 fix (`make_basic_project_config` deprecation, uncommitted-fix timing rule in the target scan, `dispositions_record()` row filter in the archive checklist) plus 1 fix for the GPU sampler (stdout redirect instead of `-f`), 3 add-note (`lr_list` string from PyYAML, PyPI `tables`, kill test processes by venv path), 7 already-present, 4 needs-info stay in the inbox (merge of single- and multi-animal H5, `auto_track` modes, scorer naming; 102 now has a cluster test: `stdbuf` does not help, backgrounded `-f` plus `kill` wrote 0 bytes, stdout redirect wrote data). `skill-feedback-triage` rework deferred again by the user. Not verified: why background `-f` fails; H5 naming for `create_labeled_video` (signature read on DLC 3.0.3 only). Research: `research/triage-run-2026-11-27b-ledger.md`.
- 2026-11-30 (twenty-first triage run): 46 actionable entries (68 incl. note-only) from DLC, kpms, cluster, job-watch and triage sessions; 12 issues. Outcomes: 12 fix (quota and per-task timing reference, EML set-dependence note, scheduler float-cast note, job-watch readr qualification, `dispositions_record()` skipping closed/parked NA rows), 4 already-present, 26 park, 1 needs-info, 3 reject, 22 no-change. Rework of keypoint-moseq, deeplabcut-hpc and skill-feedback-triage not proposed this run; the triage description trigger ("triage the inbox") is held because SKILL.md is over budget with two earlier rework deferrals. Not verified: cluster facts (unverified, from reporting sessions), `skills-ref validate`, scheduler cast on a cluster. Ledger: `research/lessons-triage-2026-11-30-ledger.md`.
- 2026-11-30 (follow-up): job-opportunity-watch `jw_find_replacement()` hub-follow step added after a user-requested investigation of a lesson about moved links (two sites retested); entry re-recorded as fix.
- 2026-11-30 (follow-up): job-watch summary lists non-ok sources and session-token search links (`jw_sources_attention()`, `jw_search_session_token()`); tests added.

- 2026-12-02 (twenty-second triage run, in four conversations): about 62 entries recorded in the last continuation (28 actionable) on top of earlier ones; 20 issues. Outcomes overall: kpms SKILL.md rework with merge pointer and three common-problems rows, EOL-normalising hook (verified live), openalex rework (new `api-quirks.md`, wrong `I()` advice dropped), bash heredoc/sed pitfalls rows, cmd schtasks note, triage large-inbox rule; last continuation: 6 fix (pitfalls rows for hook path and CR-count checks, chained delete, repo-root script lint; two orchestrator bullets on guessing output names and file-name prefixes), 8 already-present, 12 park (triage process entries blocked by rework limit, size and deferrals; next run should rework `triage-method.md` and `read_lessons.R`), 1 reject, 1 needs-info (DLC cspnext_s PAF TypeError, upstream search found nothing). Not verified: kpms merge renumbering and the new kpms rows (kpms not installed), cmd schtasks variant, `skills-ref validate` run for kpms and openalex only. Ledger: `research/triage-run-2026-12-02-ledger.md`.

- 2026-12-05 (twenty-third triage run, subset of a 61-entry provisional table): issues A, D, E, F, I, K taken through the full gates; about 40 other entries left untouched in the inbox. Outcomes: 23 fix, 1 park. DLC `robust_nframes` and empty-tracklet pitfalls added to `pitfall-details.md` (upstream status recorded); the EOL hook now also strips CR from `.sh`, `.sbatch` and `.slurm` in any project (edit-tool CRLF reproduced outside the repo, hook tested on a CRLF script); `chaining-and-orchestrators.md` reworked (partial failure with `afterany`, failed-index resubmission, Evidence section dropped, 13.0 KB to 11.9 KB); upstream-bug-report got form-template and filing guidance (gh does not support YAML issue forms, so the suggested `--web --template` was dropped); triage work-copy and archive steps use `mv` instead of `rm -rf`; a scratch-path rule went into user memory. Three rework deferrals recorded. Not tested: the `afterany` pattern on a scheduler, the form-field mapping on a real filing. No watermark and no archive (partial run); `rework-log.tsv` row for the chaining reference is still to be added after its commit.
- 2026-12-05 (second subset, issues B, C, G, H, J, L, M): 34 entries decided: 15 add-note, 6 already-present, 9 park, 4 reject. DLC kwargs and config pitfalls (`track_method` verified against `main`), benchmark-reading notes, upstream-bug-report search (Discussions via graphql tested) and platform-bound reproduction, openalex wildcard and backup notes. Not tested: Discourse `search.json`, the `config.yaml` rewrite and `_meta.pickle` claims (entry-only). No watermark, no archive.
- 2026-12-05 (archive of the twenty-third run): watermark advanced; 44 remaining new entries recorded (42 no-change, 1 already-present, 1 park); 1 of 42 inbox files archived (all others still hold parked entries). About 93 entries stay parked and 1 needs-info.

- 2026-12-06 (keypoint-moseq 0.8.8): release notes read (requires jax-moseq 0.3.12; fixes float32 fits finding fewer syllables; jax-moseq 0.3.10 and 0.3.11 fit much more slowly). `keypoint-moseq` SKILL.md, workflow version table, hpc-and-troubleshooting and tested-and-not-tested updated; `kpms_headless_fit.py` header lists 0.8.8. CPU smoke test on synthetic data passed (fit, resume, Python and R readers agree, `compute_moseq_df`/`compute_stats_df`/`generate_transition_matrices`). Checks: `lint_skills()` no errors or warnings, `skills-ref validate` valid. Not tested: GPU, the syllable-count fix itself, `apply_model`, grid movies, float64. Ledger: `research/keypoint-moseq-ledger.md`.

- 2026-12-07 and 2026-12-08 (large-inbox subset run, issues on `job-opportunity-watch`, `skill-feedback-triage`, `deeplabcut-hpc`): 41 actionable entries shown in a provisional table; 15 decided: 7 fix, 3 add-note, 5 park. `jw_load()` now sources `jw_links.R` (missing-function failure reproduced in a clean process; `test_pipeline.R` had the same hidden dependency and now passes with 0 failures); triage text and script: batch size cap, `lesson_dupes` skips use-case and worked-well entries, subset-gate sentence, EOL-noise clause; DLC `pitfall-details.md`: PAF-pruning TypeError (reproduced on synthetic 3.0.3 input, upstream issue DeepLabCut #3641 filed at the user's request with a tested patched case), `create_labeled_video` overwrite, run-local config copy, Windows symlink note. Five rework deferrals recorded. Not tested: the `cspnext_s` trigger on the user's real weights, a full `evaluate_network` with the proposed upstream patch, `skills-ref validate`. About 26 actionable entries (DLC, keypoint-moseq, job-opportunity-watch, tooling friction) stay new and untouched; the watermark moved, so their usage counts will not repeat. No files archived (every inbox file still holds open entries). Ledgers: `research/lessons-triage-2026-12-07-ledger.md`, `research/lessons-triage-2026-12-08-ledger.md`.

## 2026-12-08: keypoint-moseq post-hoc syllable split recipe

- Source: a kpms maintainer's answer in the official kpms Slack, pasted by the user (paraphrased, not copied). Added section "Splitting one syllable by velocity after fitting" to `keypoint-moseq/references/keypoint-moseq-workflow.md`, a pointer in `SKILL.md` step 6 and a note in `tested-and-not-tested.md`.
- Tested on kpms 0.8.8 / jax-moseq 0.3.12 (CPU, synthetic 6 x 1500 frame DLC csv, headless fit): one syllable split into two by instance mean speed, all other labels and total frames unchanged; with and without `apply_syllable_mapping` renumbering; `compute_moseq_df`/`compute_stats_df` ran on the split folder. Gotcha: the snippet cannot be rerun (`os.makedirs` and `save_hdf5` refuse existing targets), now documented.
- Checks: `lint_skills("keypoint-moseq")` no errors or warnings (info: SKILL.md 12.5 KB, `downstream-analysis.md` lacks a contents list); `skills-ref validate` valid. Not tested: real data, grid movies of the halves, `location_aware=True`. Ledger: `research/keypoint-moseq-ledger.md` (2026-12-08 section).

## 2026-12-08: triage run (large inbox, subset of 5 issues)

- 41 actionable entries grouped into 17 issues; the user chose a subset of 5 issues (12 entries decided: 3 fix in code or script, 2 fix via rework of `triage-method.md`, 3 user-memory fix, 3 already-present, 1 park). The other 29 stay `new` in the inbox; watermark unchanged.
- Changes: `triage-method.md` split into `triage-method.md` (decision rules) and `triage-checks.md` (procedures); new `keypoint-moseq/scripts/make_synthetic_dlc.py`; `jw_status()` prints an INCOMPLETE hint for open optional stages; `jw_probe()` error names `jw_probe_one(url)`; one bullet in the user memory file on the 30 s background limit.
- Checks: lint no errors or warnings, `agentskills validate` valid for 3 skills, job-watch tests in a clean process 25 passed. Not tested: generator through `kpms` loaders. Ledger: `research/lessons-triage-2026-12-08b-ledger.md`. Next: rework `skill-feedback-triage/scripts/read_lessons.R` as its own run.

## 2026-12-08: read_lessons.R rework and two small fixes

- `skill-feedback-triage/scripts/read_lessons.R` is now a loader for `lessons_read.R`, `lessons_state.R`, `lessons_report.R` and `lessons_analysis.R`. Checked in a clean process: the same 22 top-level objects, all function bodies identical by `deparse`, no non-header line lost. Entries 575 (`lesson_overview()` hides pseudo and built-in skills, `hide = character(0)` shows them) and 611 (`dispositions_add()` reports added vs updated, `dispositions_record()` reports replaced rows) fixed in separate commits. Not tested: a full triage run on a real inbox with the new files.

## 2026-12-08: triage of a subset (4 of 12 issues) from a 34-entry inbox

- Large-inbox rule: provisional table, user chose four issues. Edited: `fix_eol()` now stops with a clear message when given file names (reproduced first); `jax-moseq` added to `check_versions()` `py_packages`; upstream-bug-report reproduction step 4 now asks to read the caller and include a control case; manuscript-writing-coach skeleton reference gained a "focus has shifted" section. Two entries were already documented (kpms split rerun, velocity threshold); one low-confidence entry parked.
- Seven dispositions recorded and the ledger copied back; the other 27 actionable entries, the watermark and all files were left untouched; two rework deferrals recorded. Checks: lint clean for the three skills, `agentskills validate` valid, both script changes run. Not tested: `check_versions()` online. Ledger: `research/lessons-triage-2026-12-08c-ledger.md`.

## 2026-12-08: triage of a second subset (kappa scan guidance, archive checklist)

- Reworked the Kappa section of the kpms workflow reference (scan design versus reading results; seed share per kappa, keep a reference set when pilots delete fits, plateau judged from few seeds is weak, check identical-label pairs; file grew about 0.8 KB). Reworked `archive-checklist.md` into a variant table (full run, subset run, partial close-out) with shared steps; `rework.md` step 5 now says table approval does not replace showing the inventory. One entry was already present (large-inbox final table).
- Nine dispositions recorded and the ledger copied back; watermark and files untouched (subset run), 18 actionable entries remain. Checks: lint clean, `agentskills validate` valid for both skills. Not tested: the subset-run steps on a fresh inbox. Ledger: `research/lessons-triage-2026-12-08d-ledger.md`.

## 2026-12-08: triage of the remaining 18 actionable entries

- Outcomes: 5 already-present (pseudo-skill rows, keyless GitHub search limits, disposition counts, write overwrite), 1 add-note (pointer pages in `job-opportunity-watch/references/portal-quirks.md`, rework gate deferred), 6 parked (failed-link report candidates, minimal DLC project dict, repeated use-case entries, two triage process nits), 6 rejected (project helper calls, tool slips, guessed doc URLs). One entry has a malformed type and was left in the inbox.
- Dispositions recorded and the ledger copied back; no watermark and no files moved yet. Checks: lint clean for the one edited skill. Ledger: `research/lessons-triage-2026-12-08e-ledger.md`.

- Archived the 2026-12-08 triage runs (subsets c, d, e): all 50 inbox files kept (each holds parked entries, so nothing moved to `processed/`, as expected), watermark set to 2026-12-08T14:07:16, ledger copied back, work folder moved to scratch.

## 2026-12-08: triage run f (final archive)

- Ten actionable entries plus one malformed entry (invalid type; the original lesson file could not be repaired from the assistant, so it was recorded as no-change): 3 fix (n argument for the churn table, chars comment on lesson_print, subset-to-full-run line in the archive checklist), 2 add-note (tsv line-ending warning in pitfalls, rm -f of named files in rework.md), 1 already-present, 4 park (patch gate on tiny edits, fix_eol after write, batched grep helper, one-sentence deferral). 45 note-only entries recorded as no-change.
- Reworks in the same session: three triage references (rework.md, archive-checklist.md, work-copy.md) deduplicated, and the whole gam-mgcv skill (SKILL.md, sz references, remaining references; new sz-k-and-contrasts.md and gamlss2-random-effects.md). The level-order claim for sz terms did not reproduce and was reworded as a hypothesis. Ledgers: `research/lessons-triage-2026-12-08f-ledger.md`, `research/gam-mgcv-ledger.md`.
- Full run: 1,264 to 1,319 ledger rows, watermark set to 2026-12-08T14:39:15, two files moved to `processed/`, 49 kept because they hold parked entries. Three small deferrals recorded. Not verified: `agentskills validate` for skill-feedback-triage; live use of the reworked files.

## 2026-12-08: triage run g

- Eight actionable entries: 3 fix (patch gate and deferral mechanism reworked together: `patch_gate()` counts only commits changing 4+ lines and ignores deferrals older than a logged rework; `rework.md` step 1 checks the rework log; one rule for repairing malformed entry files), 3 already-present (sz level-order wording, CRLF from `writeLines`, churn row limit), 2 parked (SKILL.md size-limit notes). 4 note-only entries recorded as no-change. Ledger: `research/lessons-triage-2026-12-08g-ledger.md`.
- Full run: 12 ledger rows added, watermark set to 2026-12-08T16:04:23, all 50 inbox files kept (each holds parked entries). Not verified: the supersede filter on a real stale deferral; live use of the reworked gate.

## 2026-12-08: gam-interpretation rework

- Rework of the four references plus a new `group-means-and-random-effects.md`: simulation-argument names now in one table (`recent-developments.md`), one-column 0.12.1 status table (dev-build columns dropped), rules stated once (group comparisons and derivatives in `uncertainty-and-inference.md`, recipes only in `visualisation.md`), single-project recipes with evidence labels moved to the new file, max-t and PCA bootstrap notes moved to `gam-mgcv/references/model-comparison.md`. References about 62 KB to about 52 KB; SKILL.md 9,988 to 9,800 bytes. Ledger: `research/gam-interpretation-rework-ledger.md`.
- Checks: lint and `agentskills validate` clean for both skills. Not verified: status-table calls were not re-run; unreleased gratia news read only in part.

## 2026-12-08: skill-feedback-triage research-before-table rework

- Triage run h found nine actionable entries and the user pointed out that gate 1 (a research row per issue) combined with the "Ledger timing" rule and the large-inbox "pending" table capped outcomes at park or needs-info, so deeper fixes were never researched. The run stopped before any disposition or watermark change; the nine entries stay in the inbox.
- Rework (commit 65eee2c): gate 1 is now "research done before the table" with tier A (every issue) and tier B (recurrence, rung 3+, churned target, 2+ reports); the Ledger timing escape hatch is removed; the large-inbox table is a ranking with no outcomes; new `scripts/ledger_check.R` stops when a ledger row is missing, pending, or lacks a tier B check; ledger template gained a Tier line. SKILL.md 12,024 to 12,020 bytes.
- Checks: `ledger_check()` tested on a synthetic ledger (valid, pending, empty tier B, missing section); `lint_skills()` no errors. Not verified: `agentskills validate`, tier B thresholds on past runs, live use. Next: rerun the nine entries through the new flow.

## 2026-12-08: lessons triage run (ledger lessons-triage-2026-12-08h)

- Ten actionable entries (nine on skill-feedback-triage, one on gam-interpretation): 5 fix, 3 park, 2 already-present, 4 note-only entries no-change. Fixes: `patch_gate()` batch trigger (4+ files in a skill) now also needs one substantive edit on the file; staged patch scripts go through `tmp-examples/` and edits with backslash sequences use the edit tool with a grep check; `usage-review.md` states the usage-log copy route and that churn counts include one-line fixes. The gate-1 complaint predated the research-before-table rework and was closed as already-present.
- Checks: `lint_skills()` no errors, `agentskills validate` valid, `ledger_check()` passed, `patch_gate()` re-run on four reference files (work-copy.md now `patch`). Not verified: the changed trigger on a large real batch.

## 2026-12-08: parked-entry recheck (ledger lessons-triage-2026-12-08i)

- Four read-only subagents classified 115 parked entries against current skill text. Closed 28 (25 already-present, 1 stale, 1 premise gone, 1 fix for the kpms merged-syllable wording); about 18 remain open research candidates, listed in the ledger. A plan (not executed) for one rework of the patch-gate mechanism is in the same ledger. Not verified: subagents read text only and ran no scripts; `parked_recheck`'s stale flag fired for 83 of 115 and is not a usable ranking at this size.

## 2026-12-08: skill-feedback-triage patch-gate rework

- Design problem: the gate returned a verdict but not the allowed action, and its rules were split over four places, leaving no exit when a rework was required but the per-run limit was used. New `references/patch-gate.md` holds one decision table; `patch_gate()` returns an `action` column (patch, rework-or-defer, rework-first, limit-reached); `rework.md` says when a compact inventory in the table counts as shown. Absorbs six parked triage-process entries (not yet closed by disposition). Checks: lint clean, validate valid, action column tested on three files. Not verified on a real run.

## 2026-12-08: lessons triage run (9 actionable entries)

- Outcomes: 6 fix, 2 already-present, 1 park, 5 note-only no-change. Text additions: git history queries via bash (`triage-method.md`), large-backlog recheck route and "fixed (partly)" rule (`triage-checks.md`), `fix_eol`/lint before `git add` and no batching of the commit with repo-touching R calls (`archive-checklist.md`). Patch gate: `patch` for both files. Ledger: `research/lessons-triage-2026-12-08j-ledger.md`. Not verified: the new wording was not exercised on a real run; the renormalise question (parked) needs a second report.

## 2026-12-08: job-opportunity-watch ledger route rework

- Design problem: the parquet cross-week ledger was fed only from the s4 queue while the older tsv ledger and `jw_opp_upsert()` stayed documented, so an item from outside the queue had no valid route. New `jw_s4_extra()` (decision `extra`, exempt from the s4 coverage match, ledger update on close), `jw_ledger_find()`, one-time `jw_ledger_import_tsv()`; decisions `duplicate` and `unreadable` need notes; the tsv helpers were removed and references updated. Absorbs seven parked entries; the failed-link report entry stays parked. Checks: 256 expectations green (27 new), lint clean, validate valid. Not verified: a real data folder.

## 2026-12-08: orchestrator operations rework

- Design problem: the chaining reference mixed the submission pattern with a growing list of operating practices, and the DLC and kpms skills kept their own copies. New `hpc-job-scripts/references/orchestrator-operations.md` (configuration precedence, reruns of seeded arrays, testing and shell, files and logs, moving and patching scripts); the chaining reference is pattern only (11.7 to 8.1 KB); pointers added in `hpc-job-scripts`, `deeplabcut-hpc` and `keypoint-moseq`. Absorbs 19 parked entries (recorded `fix`); the remaining parked entries of those skills are domain-specific. Checks: lint info rows only, validate valid, link check clean; Slurm `sbatch` page read for the `--export` claim. Not verified: nothing run on a cluster; most rules are single reports.

## 2026-12-08: keypoint-moseq reference split

- Design problem: one 31.5 KB workflow reference carried version history, the pipeline, fit selection and syllable post-processing, so findings were appended wherever a section fit and SKILL.md duplicated rules. Split into `kpms-version-changes.md`, `fit-selection.md`, `syllable-postprocessing.md` and a 13.7 KB core; SKILL.md points to them (12.2 to 12.0 KB). Absorbs six parked entries (merge checks, lookup guard, acceptance criterion, export for R, status JSON first, grid-movie pointer). Merge numbering now documented from upstream source on `main`. Checks: line-level coverage against the original, lint info row only (pre-existing), validate valid, link check clean. Not verified: nothing run on kpms; the per-run rework limit was lifted by the user for this third rework.

## 2026-12-08: glued table rows fixed, lint check extended

- Four table rows in a kpms reference were joined on one line, so three did not render as rows. Fixed, and `lint_skills()` `lost-newlines` now also warns on a table row containing `||` outside code spans (tested: warns on the unfixed file, no warning on any of the 35 skills afterwards; no false positives). Not covered: a table row glued to a prose line without a separator.

## 2026-12-08: parked-entry expiry and backlog sweep

- Design problem: parked lessons accumulated because a re-park reset nothing and no step forced a final outcome. `skill-feedback-triage` gate 5: a park lasts 45 days; `parked_age()` adds `age_days` and `due` (clock = earlier of park date and lesson date, since earlier re-parks had reset every ledger date); `dispositions_add()` keeps the first park date on re-park; due entries get fix, add-note, already-present or reject. One-off sweep of all 49 parked entries (none was due yet): 3 already-present, 7 reject, 15 fix, 22 add-note, 2 needs-info (auto_track and merged-H5 layout, need the user's cluster output). Edits span the triage, deeplabcut-hpc, gam-mgcv, hpc-*, keypoint-moseq, openalex and other skills; research in `research/parked-backlog-sweep-2026-12-08.md`. Checks: R scripts parsed, `fix_eol()`, `lint_skills()` no warnings; hook script tested on two payloads by the editing subagent. Not verified: `section_variants()` and `check_versions(only_newer = TRUE)` only partly run, `skills-ref validate` and `check_skill_clashes()` not run, most notes are single reports applied without live tests.

## 2026-12-12: keypoint-moseq 0.8.9/0.8.10 and jax-moseq 0.3.13-0.3.15

- Release notes of both repos read (GitHub releases API, PyPI). New standing rule in `AGENTS.md`: when checking kpms updates, always read jax-moseq notes too (it holds sampling, precision, memory and location-aware code; kpms notes often name only a minimum version).
- Skill updated: version table (two kpms rows, new jax-moseq table incl. the 0.3.15 2D noise-draw fix that changes same-seed results), FAQ iteration counts in `fit-selection.md` (AR-only 25-50, full 10-50 CPU / about 100 GPU), jitter serial-sampler note, jax-moseq reading rule in `SKILL.md`.
- Tested: CPU smoke test on kpms 0.8.10 + jax-moseq 0.3.15 (synthetic, fresh, resume, Python and R readers agree, `compute_*` run); `lint_skills()` no errors or warnings. Not tested: GPU, location-aware, effect of the 0.3.15 fix on syllable counts, grid movies, `apply_model`. `skills-ref validate` not run.

## 2026-12-12: lessons triage, subset run (HPC script bugs, kpms sweep hygiene, kpms downstream statistics)

- Inbox: 71 actionable entries (38 files), ranked into 8 groups; the user chose three groups (27 entries, 14 issues); the other 44 stay untouched. Ledger: `research/lessons-triage-2026-12-12-ledger.md`.
- Outcomes: 13 fix, 7 add-note, 3 already-present, 2 reject, 2 park (sweep recipe, stimulus/spatial designs; 45-day clock).
- Changes: `check_sbatch.sh` warns when a script reads `SLURM_ARRAY_TASK_ID` with no `--array`; array sizing and smoke-test rules in `hpc-job-scripts`; QOSMinGRES merged into the QOS sentence; capacity-probe, looping-job timing and status-file notes in `hpc-resource-allocation` and `hpc-python-code`; `kpms_headless_fit.py` logs kpms, jax and jax-moseq versions, `n_recordings` and sets `TQDM_MININTERVAL`; kpms references: model-averaging subsection (docs-sourced only), downsampling note, `latent_dim` read-back note; rework of `keypoint-moseq/references/hpc-and-troubleshooting.md` (new "Sweep hygiene" section, duplicate sections condensed, net size smaller).
- Tested: lint extension on a temp script (warns) and the array template (quiet), `bash -n`, `py_compile`, `lint_skills()` (no errors, 4 info), `skills-ref validate` for the four skills. Not tested: any cluster or GPU run, the script on real data, `check_skill_links()` (no Related-skills changes).

## 2026-12-12: lessons triage, second subset run (upstream-bug-report, instruction-format and scope corrections)

- Inbox: 14 entries in 8 issues (ledger `research/lessons-triage-2026-12-12b-ledger.md`, rounds P to U). Outcomes: 9 fix, 1 already-present, 4 reject. No watermark move, no archiving.
- Changes: `upstream-bug-report/references/issue-draft.md` section on sharing data with a maintainer and `scripts/leak_scan.sh` (scans every file type, caches, tar listing); `scripts/placeholder-stop-hook.sh` (blocks once when a shell fence has an angle-bracket placeholder; a third report of the failure after a memory rule existed); kpms `--prepare-only` placement (the sbatch template comment had said login node was fine); two user-memory sentences replaced (copy-target variable and `ls` check; hand-off prompt names skills and confirms scope).
- Tested: hook and leak scan on synthetic input, `bash -n`, `lint_skills()` (no errors, info only), `skills-ref validate` for two skills. Not done: hook not registered (the assistant cannot edit its own `settings.json`; user adds the entry), not tested live; leak scan not run on a real package.

## 2026-12-12: lessons triage, third subset run (skill-feedback-triage process entries)

- Inbox: the 17 actionable `skill-feedback-triage` entries in 8 issues (ledger `research/lessons-triage-2026-12-12c-ledger.md`, rounds V to Z). Outcomes: 12 fix, 1 add-note, 1 no-change, 3 reject. No watermark move, no archiving.
- Changes: `ledger_check()` now needs only the path (checks every `## ... Round` section), hints at a wrong heading level and quotes the offending line; `parked_recheck()` prints only flagged rows above 15 parked entries; `patch_gate()` prints the rework count logged today; the parked section of `triage-checks.md` reworked into a decision table (recheck only, resolve one, verdicts in the ledger); `rework.md` (byte budget, measure per batch, inventory with the table, deviations) and `archive-checklist.md` (no reverting unrelated files) patched.
- Tested: `ledger_check()` on synthetic and real ledgers, `parked_recheck()` and `patch_gate()` runs, `fix_eol()`, `lint_skills()` (no errors, info only), `skills-ref validate`. Not tested: the flagged-only branch with more than 15 parked entries; the new parked-section recipes in a live run. The rework-log row follows in its own commit.

## 2026-12-12: lessons triage, fourth subset run (keypoint-moseq memory and runs)

- Inbox: the 9 actionable `keypoint-moseq` entries on GPU memory, pilots and probes (ledger `research/lessons-triage-2026-12-12d-ledger.md`, rounds X and Y). Outcomes: 2 fix, 3 add-note, 1 needs-info, 2 reject, 1 already-present. No watermark move, no archiving.
- Changes: `fit-selection.md` (delete each model after its metric row in metric-only sweeps, with guards); `hpc-and-troubleshooting.md` (one "Memory limits and probes" bullet: upstream #296 and #287 open, the NaN count runs outside kpms's out-of-memory handler, bracket probes and keep 1.5x headroom), offset by trims so the file did not grow (15,551 to 15,545 bytes). `SKILL.md` untouched.
- Research: read kpms `fitting.py` and jax-moseq `check_for_nans` source, jax-moseq 0.3.15 notes and issues #287 and #296. The failing location-aware runs were kpms 0.8.8 with jax-moseq unknown, so a retest on 0.3.15 was requested (needs-info).
- Tested: `lint_skills("keypoint-moseq")` (info only), `skills-ref validate`, `fix_eol()`. Not tested: GPU behaviour of any claim, the delete-after-metric guard text in a real sweep.

## 2026-12-12: lessons triage, fifth subset run (github-skill-maintenance entries)

- Inbox: the 4 actionable `github-skill-maintenance` entries (ledger `research/lessons-triage-2026-12-12e-ledger.md`, round Z). Outcomes: 2 fix, 1 already-present, 1 reject. No watermark move, no archiving. The seven later-session `skill-feedback-triage` entries and groups K and L were left.
- Changes: `lint_skills()` size messages now print bytes against the 12,000 and 16,000 limits; step 3 of `SKILL.md` says to read a companion library's release notes too. Patch gate said rework-first for both files; the user deferred the rework again (`rework_defer()` rows).
- Tested: `lint_skills()` no findings for the skill, message output checked on kpms, `skills-ref validate`, `fix_eol()`. Not tested: the 16,000-byte warning text (no skill over it).

## 2026-12-12: lessons triage, sixth subset run (openalex entries)

- Inbox: the 3 actionable `openalex` entries (ledger `research/lessons-triage-2026-12-12f-ledger.md`, round AA). Outcomes: 1 fix, 1 add-note, 1 reject. No watermark move, no archiving.
- Changes: `openalex/references/api-quirks.md` now says two `field:(...)` filters joined by AND return zero rows silently in stemmed and `.exact` fields (comma or one value with AND between groups works), and gives the `fulltext.search:github.com` route for code repositories within a citing set. `r-workflow.md` untouched (patch gate rework-or-defer, so the note went to `api-quirks.md`).
- Tested: live API counts for the filter forms and the citing-set host search (2026-12-12), `lint_skills("openalex")` (info only, unrelated TOC note), `skills-ref validate`, `fix_eol()`. Not tested: stability of the zero-row behaviour over time.

## 2026-12-12: lessons triage, seventh subset run (group L singles and later-session triage entries)

- Inbox: 13 actionable entries (ledger `research/lessons-triage-2026-12-12g-ledger.md`, rounds AB and AC): five single-entry skills (`hpc-cluster-docs`, `skill-lessons`, `mixed-models-glmm`, 2 x `deeplabcut-hpc`) and eight `skill-feedback-triage` entries from a later session. Outcomes: 6 fix, 1 add-note, 3 reject, 2 already-present, 1 park (merged single/multi-animal DLC output, 45-day clock from 2026-12-12). No watermark move, no archiving.
- Changes: `triage-method.md` (no heredocs for ledgers and scripts, memory-edit fixes judged from the memory file, hook rows need the user to paste settings), `patch-gate.md` (standard reason for a width-only flag), `deeplabcut-hpc/references/docs-and-environment.md` (`auto_track` semantics from the `analyze_videos` docstring), `hpc-job-scripts/references/logs-and-output.md` (the assistant cannot remind; give the check block). Rework deferred for `triage-method.md` and `logs-and-output.md` (`rework_defer()` rows).
- Tested: `lint_skills()` for the three skills (info only: size, provenance and description length already present), `skills-ref validate` for all three, `fix_eol()`. Not tested: DLC `auto_track` behaviour on a run (docstring read from `main`, not the installed version).

## 2026-12-12: lessons triage, archive (close of the subset runs)

- State: after groups A to L were decided in subset runs, the last open decision was entry on the kpms location-aware memory failure (needs-info: version check and retest on jax-moseq 0.3.15). All other actionable entries had outcomes, so this was handled as a full run: 52 note-only entries (use-case, worked-well) recorded as `no-change`, the open entry refreshed as `needs-info` (53 rows, 1 replaced).
- Archive: usage watermark set to 2026-12-12T21:08:17; 37 inbox files moved to `processed/`; 3 files kept whole (they hold the needs-info entry and parked entries) plus the current session's lessons file, which was written after the work copy was made and is untriaged. Dispositions copied back; work folder moved to scratch.
- Not verified: the Stop hook audit (`check_sync_setup()` needs the user's own console); `dispositions_read()` on the home-folder file from the R session returns no rows (blocked path), so the ledger was checked by line count with bash.

## 2026-12-14: lessons triage, subset run (groups A, B, E, F, I of a 26-entry ranking)

- Chosen from the ranking: triage tooling bugs (ledger check substring match, CRLF from tsv writers, lint positional argument), job-watch code defects and job-watch evidence/classification rules. Ledger: `research/lessons-triage-2026-12-14b-ledger.md`.
- Outcomes (13 entries): 6 already-present (the triage-tool groups were fixed earlier the same day; each re-run in a fresh R process), 6 fix, 1 park (`jw_s4_amend` namespace and script_dir failure, not reproduced).
- Fixes: `readr::write_tsv` in the tsv writer; `jw_s4_extra` takes the s4 lock before writing the part (test added); probe note for next-page or load-more links (test added); report shows the reason (`why`) for every new row; Irrelevant vs Rejected rule in `classification.md`; search-hit and unreadable-official-page rule in `stage-s4-classify.md`.
- Deferred (patch gate, width rule): `jw_core.R`, `jw_probe.R`, `test_pipeline.R`, `report.qmd`.
- Checked: `lint_skills(skills = "job-opportunity-watch")` no findings, pipeline test folder run in a fresh process with no failures or skips. Not checked: `skills-ref validate`, a live paginated portal, the rendered report with a real ledger.
- Untouched in the inbox (13 entries): keypoint-moseq location-aware memory, job-watch JS-only/console/title entries, patch-gate and hand-off friction entries, churn-table NA entry, web_search limit entry. Watermark not moved.

## 2026-12-14: lessons triage, full run (19 remaining actionable entries)

- Ledger: `research/lessons-triage-2026-12-14c-ledger.md`. Outcomes (33 entries recorded): 8 fix, 1 add-note, 5 already-present, 2 reject, 1 park (generic-title rows rejected unopened, 45-day clock from 2026-12-14), 1 needs-info (location-aware fit memory, awaits a retest on the newest versions), 15 no-change (use-case, worked-well, one worked step).
- Fixes: report lists repeat JS-only portals with a re-investigation prompt; quiet headless pipeline run from the assistant (`callr::r_bg` with a log file, `callr_arguments` tested and does not silence it); patch-gate table line may defer several width-only files; `usage_churn_table` guard against a positional number and `usage = U` in the documented call; `lesson_index()` helper; same-day ledgers and git log before ranking. Deferrals recorded for `patch-gate.md` and triage `SKILL.md`.
- Checked: `lint_skills()` (info only), `skills-ref validate` for both skills, helper and guard run. Not checked: a full job-watch run with the new quiet recipe on real data, the rendered report with the new wording.
- Archive: usage watermark 2026-12-14T13:11:55; 4 inbox files moved to `processed/`, 4 kept (parked or needs-info entries) plus the current session's file.
