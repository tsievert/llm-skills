# Lessons triage 2026-12-08 (second run: subset J, B, H, D, E of a 41-entry provisional table)

Large-inbox run: 41 actionable entries grouped into 17 issues (A to Q); the user chose J, B, H, D, E for full gates. The rest stay untouched in the inbox (no dispositions, no watermark change). Scratch: uv venv with numpy and pandas for the generator test.

## Requirements (user decisions)

| # | Decision | Date |
|---|---|---|
| 1 | Subset J, B, H, D, E; everything else untouched | 2026-12-08 |
| 2 | Approve all outcomes including the `triage-method.md` rework now; `read_lessons.R` rework scheduled as its own later run | 2026-12-08 |

## Research rows

| Issue | Entries | Check | Result | Status |
|---|---|---|---|---|
| E. `sbatch --export` comma values | 182 | Skill text read: `hpc-job-scripts/references/chaining-and-orchestrators.md` line 126 covers it; `git log -S` puts the fix at 4d3c732 (2026-12-05), after the 2026-12-04 session | already-present | done |
| J. `patch_gate` over-flags | 579, 598 | Reproduced: `patch_gate()` on 5 candidate paths; `triage-method.md` has 17 edits in 60 days, 14.5 KB, never reworked, 2 earlier deferrals; small files (`tested-and-not-tested.md`, 4 edits, 3.5 KB) also flag. Churn table read | rework of `triage-method.md`; threshold change for small files parked (both entries from one project) | done |
| B1. no synthetic DLC generator | 586 | Skill text read: `tested-and-not-tested.md`, SKILL.md; no generator in `scripts/`. Generator written and run: header rows and shape read back with pandas, two runs byte-identical | fix: `keypoint-moseq/scripts/make_synthetic_dlc.py`. Not loaded through `kpms` itself | done (partial) |
| B2. `compute_stats_df` signature | 587 | Skill text read: `downstream-analysis.md` line 99 gives the signature and names the failing old call; SKILL.md says not to rely on memory | already-present (assistant did not read it) | done |
| B3. release-check procedure | 589 | Skill text: `keypoint-moseq-workflow.md` line 52 and `hpc-and-troubleshooting.md` line 95 cover the GitHub releases and jax-moseq; only the PyPI JSON is unnamed | park (one report, low confidence) | done |
| H1. `jw_status()` "nothing required" vs INCOMPLETE | 375 | Code read: `jw_status` ignores optional stages; `jw_report.R` line 103 counts s5 as needed for "complete"; `jw_stage_skip` exists and is documented in `stage-s5-discover.md` | fix (rung 3): `jw_status()` prints the INCOMPLETE hint; test added to `test_pipeline.R` | done |
| H2. `jw_probe()` needs the links frame | 380 | Code read: `jw_probe()` already errors on missing columns; `jw_probe_one(url)` exists but is documented only in references | fix (rung 3): error text names `jw_probe_one(url)` | done |
| H3. tests need `jw_load` in a clean process | 595 | Commit e8da80f fixed it in the reporting session; tests run in `callr` (25 tests, 0 failed, 0 skipped) | already-present | done |
| D. 30 s background limit | 592, 600, 618 | Three sessions, three skills, same tool behaviour; environment guidance, not skill-specific | user-memory outcome: bullet in `~/.posit/assistant/AGENTS.md` under the uv section | done |

## Rework of `skill-feedback-triage/references/triage-method.md`

Design problem: one file mixed per-run decision rules with occasional procedures and took one sentence per run. New shape: `triage-method.md` (evidence thresholds, target scan, large inbox, patch gate, where a change goes, fix ladder; 14.5 KB to 10.5 KB) and `triage-checks.md` (research checklist, new-skill suggestions, reproducing, upstream checks, no-matching-load, measuring the loop, re-checking parked; 5.2 KB). Rule inventory: every rule kept or moved; reworded lines are the contents blurbs, two pointers to the fix ladder and the thresholds, and the merged "first-hand observations" and "user memory outcome" bullets (now inside "Where a change goes"). Added: the subset needs its own final table and approval before any edit (entry 594); keyless GitHub search tips (`per_page`, unquoted keywords with `in:body`, no code search; entries 578, 599). Before/after line comparison: no rule line missing. SKILL.md 12030 to 12024 bytes (three pointers repointed).

Deferred in the same run: `archive-checklist.md` (small checklist), `work-copy.md` (small), `scripts/read_lessons.R` (needs a function-level inventory; scheduled as its own run).

## Verification

`lint_skills()` on the three changed skills: no errors or warnings after `fix_eol()`; `agentskills validate` valid for all three. Job-watch tests in `callr`: 25 passed. Not tested: generator output through `kpms` loaders, GPU, real data.

## Log

- 2026-12-08: run done. Untouched entries stay `new` in the inbox.
