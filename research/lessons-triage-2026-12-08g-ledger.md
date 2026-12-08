# Lessons triage 2026-12-08 g (8 actionable entries)

| # | Entry | Check | Outcome |
|---|---|---|---|
| 627 | patch gate flags every small edit | `target_scan` lists a near-identical earlier report; `patch_gate()` counted every commit incl. one-line fixes and deferrals older than a rework | fix (rework of the gate) |
| 632 | stale deferral rows | `rework.md` step 1 had no rework-log check; `patch_gate()` ignored the rework log for deferrals | fix (same rework) |
| 630 | who repairs a malformed entry file | grep triage-method/checks/archive-checklist for "malformed": no rule | fix (one bullet) |
| 629, 635 | SKILL.md at the size limit | one low-confidence report each; gam-mgcv SKILL.md now 11.99 KB, contrary to the entry | park |
| 634 | sz level-order did not reproduce | `gam-mgcv/references/sz-smooths.md` item 10 already says hypothesis, partly reproduced | already-present |
| 636 | writeLines gives CRLF | `github-skill-maintenance/references/pitfalls.md` line 60 gives writeBin | already-present |
| 628 | churn helper row limit | entry says fixed and tested; `usage_churn_table(n =)` exists | already-present |

## Rework of the patch gate and deferral mechanism

Design problem: the gate counted every commit as churn and kept deferrals after a rework, so it flagged every file.

| Rule | Why | Decision |
|---|---|---|
| 3+ edits since rework or in window | churn signal | keep, but count only commits changing 4+ lines of the file (`min_lines`) |
| this run edits file twice / 4+ files in a skill | batching signal | keep |
| earlier deferral -> propose rework first | stop silent re-deferral | keep; approving a table row marked defer is the explicit choice; deferral older than a logged rework is ignored |
| rework.md step 1 reads history | avoid reworking twice | add rework-log and recent-commit check |

Tested: `patch_gate()` on five files after the change (file_edits for triage-method.md, rework.md, work-copy.md now 0; churn.R 4, SKILL.md 2; verdicts remain rework-or-defer only through the "4+ files in one skill" trigger, which was unchanged). `lint_skills()` no errors; `agentskills validate skill-feedback-triage` valid. Not tested: the supersede filter on a real stale deferral.
