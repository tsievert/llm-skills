# Lessons triage 2026-12-08c (subset of a 34-entry inbox)

## Requirements

| # | Requirement | Date |
|---|---|---|
| 1 | Large inbox: provisional table, user picked issues H, I, C, B for full gates; others stay untouched in the inbox | 2026-12-08 |

## Research rows (checklist per issue)

| Issue | Entries | Checked | Result |
|---|---|---|---|
| B. kpms split snippet rerun, velocity threshold | 614, 615 | read keypoint-moseq/references/keypoint-moseq-workflow.md lines 191-220 | both points already in the text (rerun needs clean folder or exist_ok; histogram-first threshold, px/s calibration): already-present, entries were filed as resolutions |
| C. manuscript-writing-coach | 326, 327 | read SKILL.md rule 1 and references/skeleton-and-writers-block.md | 326: rule 1 forbids editing the manuscript; one report, low confidence, would change behaviour: park. 327: no recipe for a changed focus: cheap additive note, medium confidence, general: add-note in the reference file |
| H1. fix_eol takes the repo root | 620 | reproduced: fix_eol(c("a.md","b.md")) ran git with status 128 and normalised 0 files | confirmed; cause is the first argument being `repo`; fix on the enforcement rung: stop with a clear message when `repo` is not a directory |
| H2. check_versions empty for PyPI names | 590 | reproduced offline: kpms gives 11 rows in keypoint-moseq/, `jax-moseq` is not in `py_packages` | partly confirmed: jax-moseq claims are invisible; add `jax-moseq` to `py_packages` |
| I. repro calls internal function without the caller's setup | 607 | read issue-draft.md steps 1-5 | no step covers it; add a clause to step 4 (read the caller, run a control that must pass) |

## Patch gate

| File | Verdict | Decision |
|---|---|---|
| github-skill-maintenance/scripts/check_versions.R | patch | edit |
| manuscript-writing-coach/references/skeleton-and-writers-block.md | patch | edit |
| github-skill-maintenance/scripts/lint_skills.R | rework-or-defer (13 edits) | pending user |
| upstream-bug-report/references/issue-draft.md | rework-or-defer (3 edits) | pending user |

## Log

- 2026-12-08: work copy made (50 files), 34 actionable, provisional table shown, subset chosen, research rows and patch gate done.
