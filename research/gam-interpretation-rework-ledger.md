# gam-interpretation rework ledger

## Requirements

| # | Requirement | Date |
|---|---|---|
| 1 | Rework `gam-interpretation` references: rule inventory and proposed new shape shown before any edit; research instead of guessing | 2026-12-08 |

## Why (churn evidence)

Never reworked; 17 commits in the 60-day window; references total about 62 KB (`uncertainty-and-inference.md` 21.4, `recent-developments.md` 16.4, `visualisation.md` 16.0, `phrasing.md` 8.3), SKILL.md 9.8 KB.

## Live checks (2026-12-08)

| Item | Status | Result |
|---|---|---|
| CRAN gratia | read (gratia news page) | 0.12.1 (2026-11-23) is the latest release; installed 0.12.1, mgcv 1.9-5, ggplot2 4.0.5, patchwork 1.3.2. Source: https://gavinsimpson.github.io/gratia/news/index.html |
| Development version after 0.12.1 | read | Tube bands extended to `bs = "bs"`, `cc` and `cp` for `smooth_estimates()`, `derivatives()`, `difference_smooths()`; `draw()` 3D interval fill and `contour_labels = TRUE`. Not in the skill. Unreleased: note only. Second half of the page (offset 90000) not read |
| Exports in installed gratia 0.12.1 | run | `conditional_differences`, `conditional_values`, `response_derivatives`, `ale`, `compare_smooths`, `random_effect_samples`, `fixed_effects`, `gratia_theme_set`, `variance_comp`, `shape_intervals`, `fitted_moments`, `dharma_residuals` present; `fixef` absent; `evaluate_smooth` still exported (defunct) |
| marginaleffects | run | installed 1.0.0; `predictions`, `avg_predictions`, `comparisons`, `slopes`, `plot_*` still exported; the skill's "not run" remark stays true for behaviour |
| Other skills pointing into this skill | grep | `gam-mgcv/SKILL.md` (typical vs group mean, "explanation, wording and group-mean contrast recipes"), `phrasing.md` anchor "The word population" cited from SKILL.md, `manuscript-figures-ggplot` principles file, `skill-boundaries.md`. No other file cites a section anchor of the references |

## Design problems

1. Same facts restated per file: sampling-argument names (`n_draws` vs `n_sim`) in 8 places, 0.12 `draw()` parametric panels in 6, new-group `marginalise` in 4, pointwise-derivative caveat in 3, "band overlap is not a test" in 5.
2. Version history is mixed into advice: the dev-build columns (0.11.2.x) and "verified in 0.11.2-64, 0.11.2.73 and 0.12.1" strings are obsolete now 0.12.1 is the CRAN release.
3. Provenance in rules ("one project", "reported once", synthetic counts, bootstrap anecdotes) inside `uncertainty-and-inference.md`.
4. The max-t / PCA bootstrap bullets (about 13 lines) belong with `gam-mgcv/references/model-comparison.md` ("Bootstrap simultaneous (max-t) bands").
5. Tested-status information lives in four files and in the changelog list; only one place should hold it.

## Rule inventory

Group-level inventory (about 70 rules). Decision: keep / merge / move / drop. "Unknown" rationale means keep or move.

### SKILL.md

| ID | Rule | Why | Decision |
|---|---|---|---|
| S1 | Core stance: penalized estimate, say less | design | keep |
| S2 | Step 0: version check, exports test, read changelog, silent-ignore warning | gratia churn; 0.12.1 retest | keep 1 to 4, move 5 to the status reference, shorten |
| S3 | Workflow: diagnostics first, decide the question (table), support, interval type, write | design | keep |
| S4 | Question table (8 rows) | design | keep; only place with function-to-question map |
| S5 | Visualization rules (scale, rug, labels, parametric panels) | design, 0.12 retest | keep; parametric-panel line merges into V3 |
| S6 | Interpretation rules (9 bullets) | design | keep as the single short list; deeper files stop repeating the bullets |
| S7 | Reporting checklist; definitive-statement rule | design | keep |

### uncertainty-and-inference.md

| ID | Rule | Why | Decision |
|---|---|---|---|
| U1 | Interval basis: Bayesian, across-the-function coverage (Marra and Wood 2012) | literature | keep |
| U2 | Pointwise vs across-the-function vs simultaneous table | literature | keep |
| U3 | Simultaneous coverage on grid only; argument names; stability across seeds | 0.12.1 test | keep, merge argument-name detail into one sampling-arguments table (T1) |
| U4 | Tube method (Gaussian, conservative, conditional on smoothing parameters) | 0.12 changelog | keep, move version detail to status |
| U5 | `shape_intervals()` and `scasm()` handling | 0.12.1 test | keep, shorten to 3 lines; detail to status |
| U6 | Conditional vs unconditional; `frequentist = TRUE` | mgcv | keep |
| U7 | Link vs response scale (5 bullets) | design | keep |
| U8 | Partial effect vs prediction; parametric intercept uncertainty | 0.12 | keep; merge with V3 |
| U9 | New-group tools `random_effect_samples()`, `marginalise` | 0.12.1 test | keep here; delete copy in visualisation |
| U10 | Typical group (zero random effects) differs from group mean | synthetic test, one project | keep rule; move numbers and recipes (U11 to U13) to a new `group-means-and-random-effects.md` |
| U11 | Group-mean contrast by predicting every unit | one project | move |
| U12 | Additive-covariate multiplier shortcut (verified 2026-11-09) | tested | move |
| U13 | Zeroing a collinear covariate smooth shifts groups unequally | algebra, one project | move |
| U14 | Prediction bands exclude noise; `data_slice` defaults; absent-level warning | design | keep (3 lines) |
| U15 | Group comparisons: whole response vs centred shape; overlap not a test; direction; pairs vs any pair | gratia articles | keep as the one home of the rules; visualisation keeps code only |
| U16 | Derivatives: function list; pointwise; `eps`; link vs response; chain rule | 0.12 | keep; pointwise caveat stated here only |
| U17 | Posterior simulation table (which function answers which question) | gratia articles | keep |
| U18 | Sampler notes (Gaussian vs MH, draws, 0.12 renames, moments, chains) | 0.12 | keep; renames go to T1 |
| U19 | p-values, edf, `variance_comp` version quirks | tests | keep; version quirks to status |
| U20 | Concurvity; `ti()` fragility | mgcv | keep |
| U21 | Residual toolkit paragraph | changelog, mostly not run | keep, shorten; belongs to `gam-mgcv` diagnostics, point there |
| U22 | Dependence | gratia article | keep |
| U23 | Sensitivity checks list (k, basis, select, parametric, unconditional, leave-block-out, discrete) | design | keep |
| U24 | Max-t SD-floor, Monte Carlo SE, PCA-threshold bullets | one project, low confidence | move to `gam-mgcv/references/model-comparison.md`, merging with its max-t section |

### visualisation.md

| ID | Rule | Why | Decision |
|---|---|---|---|
| V1 | Quick start; `draw()` returns patchwork; `&` for themes | design | keep |
| V2 | Partial residuals; rug | design | keep |
| V3 | Parametric panels default in 0.12 | retest | keep here, remove from U8/S5 duplicates |
| V4 | Custom ggplot2 code, `back_transform`, `envir` | retest | keep |
| V5 | Simultaneous band code | retest | keep, drop re-statement of tube text (points to U4) |
| V6 | Response-scale predictions code; `n_draws` ignored | retest | keep code; argument trap to T1 |
| V7 | Random effects in predictions (typical vs `marginalise`) | retest | replace by a pointer to U9/U10 |
| V8 | Surfaces, tile, 3D, polar, spatial smooths | retest, partly not inspected | keep |
| V9 | Factor smooths and groups (`grouped`, `show_ci`) | retest | keep |
| V10 | Group differences code (`conditional_differences`, `ale`, `difference_smooths`, `compare_smooths`) | retest | keep code and one-line scope; rules to U15 |
| V11 | `response_derivatives` rejoin recipe | one project, two sessions | keep as a 2-line note |
| V12 | Distribution-parameter models, glmmTMB fits | retest | keep |
| V13 | Rate-of-change code and caveat | retest | keep code; caveat to U16 |
| V14 | Posterior draws paragraph | retest | keep code; stream/seed note to T1 |
| V15 | Theming API, palettes | retest | keep |
| V16 | Common pitfalls (11 bullets) | design | merge: drop bullets already in S6 |

### phrasing.md

| ID | Rule | Why | Decision |
|---|---|---|---|
| P1 | Principles; words to avoid; templates; region statements | design | keep unchanged |
| P2 | Group comparison and derivative wording | design | keep; remove the rule restatements, keep the wording |
| P3 | Model-level statements | design | keep |
| P4 | "Population" table, Muff et al. 2016 | `research/population-terminology-ledger.md` | keep; abstract-only status stays |
| P5 | Limitations paragraph; pre-send checklist | design | keep; checklist partly duplicates S7, merge into one list in S7's file |

### recent-developments.md

| ID | Rule | Why | Decision |
|---|---|---|---|
| R1 | Re-check protocol (8 steps) | design | keep, merge with S2 and cut to 5 steps |
| R2 | 0.12.1 changelog grouped list | changelog | shrink to a link plus the items that change code (breaking changes) |
| R3 | Feature status table, two version columns | tests | one column (0.12.1); delete the 0.11.2.73 column and rows that only record dev-build absence |
| R4 | Breaking changes | changelog | keep, becomes the one home of argument names (T1) |
| R5 | Installing gratia, historical dev-build note | project history | keep 3 lines, drop the dev-build story |
| R6 | Other tools (marginaleffects, ggeffects, mgcViz, DHARMa), articles list | links | keep |
| R7 | Where to look for new work | links | keep, drop profile trivia (course materials, `naboer`) |
| R8 | Dev version adds tube bands for `bs`, `cc`, `cp` | 2026-12-08 check | add one line, labelled unreleased |

## Proposed new shape

| File | Content after rework | Rules |
|---|---|---|
| `SKILL.md` | Unchanged role; Step 0 shortened (points to `recent-developments.md` for exports test and re-check); one interpretation list; Reporting checklist merged with the pre-send checklist from phrasing | S1 to S7, P5 |
| `references/uncertainty-and-inference.md` | Concepts only: intervals, scales, partial vs prediction, new-group question, comparisons, derivatives, simulation, p/edf, concurvity, dependence, sensitivity. About 13 KB | U1 to U10, U14 to U23 |
| `references/group-means-and-random-effects.md` (new) | Typical group vs group mean, the three recipes, collinear-covariate shift, with provenance moved to the ledger | U10 detail, U11 to U13 |
| `references/visualisation.md` | Code recipes only; rules by pointer. About 12 KB | V1 to V16 |
| `references/phrasing.md` | Wording only plus "population" and one pre-send list. About 8 KB | P1 to P5 |
| `references/recent-developments.md` | Re-check protocol, one-column status table, breaking changes with the single sampling-arguments table (T1), other tools. About 9 KB | R1 to R8 |
| `gam-mgcv/references/model-comparison.md` | Receives U24 | U24 |

T1 (single sampling-arguments table): function, argument name for simulation count, what happens with the wrong name (error / silently ignored), verified on 0.12.1.

Expected effect: references about 62 KB to about 50 KB, SKILL.md not larger (record `file.size` before and after: 9988 bytes before).

## Open items / not verified

- Dev-version changes beyond the first half of the gratia news page.
- Status-table rows say "ran" for many items whose output was never inspected; the rework keeps that wording, it does not re-run them. A re-run of the 0.12.1 table is a separate task.
- Muff et al. 2016: abstract only (existing note).

## Log

- 2026-12-08: inventory written, no edits yet; awaiting user confirmation of shape.
- 2026-12-08 (later): shape approved by the user (including the max-t move and the new file); edits made. Sizes before/after (bytes): SKILL.md 9988 to 9800; uncertainty-and-inference 21952 to 15312; visualisation 16355 to 14340; recent-developments 16820 to 11489; phrasing 8531 to 8269; new group-means-and-random-effects.md 2824; gam-mgcv model-comparison 3219 to 4492. References total about 62 KB to about 52 KB (target was about 50 KB).
- Deviations from the plan: the pre-send checklist stays in `phrasing.md` (SKILL.md now points to it) instead of being merged into the SKILL.md checklist, to avoid growing SKILL.md; U5 (shape intervals) kept at 4 lines, not 3; dev-version tube-band note added to `recent-developments.md` (R8).
- Checks: `lint_skills()` no findings for gam-interpretation and gam-mgcv; `agentskills validate` valid for both; keyword spot-check (20 terms from the inventory) all still found. Not done: `check_versions()` (no new version claims), re-run of the status table, a read-through for broken cross-references by a second reader.
