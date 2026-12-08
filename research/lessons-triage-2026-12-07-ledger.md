# Lessons triage 2026-12-07 (large inbox, subset run)

41 actionable entries; user chose issues 10 and 12 of a provisional 14-issue table. The other 12 issues stay untouched in the inbox.

## Research rows

| Issue | Entries | Reproduction | Upstream/CRAN | Skill text read | Cause / ladder rung | Outcome |
|---|---|---|---|---|---|---|
| jw_render_report fails after documented start block | 366, 371 | Done (clean `callr` process): `jw_load()` leaves `jw_search_session_token` undefined; `test_pipeline.R` tests "summary says INCOMPLETE" and "dashboard renders" failed in a clean process for the same reason | n/a (own code) | SKILL.md start block, stage-s4 start, jw_report.R | Report code depends on `scripts/jw_links.R`, loaded only by `jobwatch.R`; rung 3 (enforced in `jw_load()`), plus test now uses `jw_load()` | fix |
| Output overflow when listing (third report) | 572 | n/a (observed this run: batches of 12 fine, other listings overflow) | n/a | SKILL.md step 1 | Text said "batches" with no size; rung 1 numeric cap | fix |
| lesson_dupes floods with use-case entries | 573 | Done: 1 pair on actionable vs 160+ lines on all | n/a | read_lessons.R | Rung 3: function skips use-case/worked-well by default | fix |
| Large-inbox wording on which gates are deferred | 574 | n/a | n/a | triage-method.md | Rung 1, one sentence | fix |
| EOL noise in git status | 583 | n/a (known) | n/a | archive-checklist.md | Rung 1, one clause | fix |
| Other 572-series (575, 578, 579, 580, 582) | | not researched | | | | park (580 already in user memory: reject) |

Patch gate: all triage targets `rework-or-defer` (deferral recorded earlier; user deferred rework previously). Proposed deferral again: edits are one line each, no contradiction. A rework of `read_lessons.R` (23 KB) remains the open item.

## Tests

- Clean-process check of `jw_load()` plus `jw_sources_attention()`: pass.
- `test_pipeline.R` in a clean process: 0 failures after fix.
- `lint_skills()`: no errors or warnings. `skills-ref validate` not run.
