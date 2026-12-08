# Lessons triage 2026-12-08f

Inbox: 51 files, 10 actionable (entries 628-639 subset; one malformed). Watermark 2026-12-08T14:07:16.

## Research rows

| Issue | Entries | Checks done | Result |
|---|---|---|---|
| usage_churn_table prints all rows | 628 | read churn.R: signature `(repo, days, usage, log)`, no `n` argument | confirmed, no top-n option |
| patch gate flags tiny edits / compact inventory counts | 629, 639 | read rework.md steps 5 (inventory shown and confirmed), gate behaviour per entry | step 5 already allows inventory in the table for a rework; one-sentence deferral is working as designed (low confidence) |
| dispositions_add subset example | 632 | entry says example added | already-present |
| fix_eol after write tool | 633 | no reproduction; hook coverage not verified | park |
| tsv LF to CRLF warning | 634 | read .gitattributes: eol rules cover sh, sbatch, py, md, R, qmd only; pitfalls.md has no tsv mention | confirmed, harmless |
| rm -f of named files in tmp-examples | 635 | grep rework.md for rm -f: no match | confirmed gap, one line |
| lesson_print truncation | 636 | grep read_lessons.R for width: no match | confirmed, no width argument |
| batched grep helper | 637 | grep triage-method.md for helper/batched grep: no match | one report, park |
| subset run becomes full run | 638 | archive-checklist variant table read: no rule | one-line gap |
| malformed entry (type new-pattern) | job-search file | type not in allowed list; content is a use-case-like report, suggested-change none | reclassify as use-case, no skill change |

## Rework of skill-feedback-triage references (2026-12-08)

Design problem: files grew by appending; the same rule sat in a table, a checklist and a trailing paragraph.
`read_lessons.R` was already reworked into a loader plus concern files (commit ad1b3e5); no edit, stale deferral rows superseded.

| # | File | Rule | Rationale | Decision |
|---|---|---|---|---|
| R1-R3, R9, R10 | rework.md | own commit; gate; steps; unknown rationale keeps; 1-2 reworks per run | unknown | keep |
| R4 | rework.md | script inventory rules (top-level objects, lookaround counting) | unknown | move to "Scripts" |
| R5 | rework.md | original copy in tmp-examples, rm -f cleanup | entry 635 | merge into step 2 |
| R6 | rework.md | cover whole skill via usage_churn_files | unknown | keep as step 7 |
| R7 | rework.md | net-size check stated twice | unknown | merge into step 4 |
| R8 | rework.md | rework-log row in follow-up commit | unknown | keep (Verify) |
| A1, A3, A5 | archive-checklist.md | variant table; full-run steps; all-variants steps | unknown | keep |
| A2 | archive-checklist.md | last subset counts as full run | entry 638 | table row |
| A4 | archive-checklist.md | subset checklist repeated table cells | unknown | merged into table |
| A6/W4 | archive-checklist.md | copy-back command duplicated | unknown | point to work-copy.md |
| W1, W3, W5 | work-copy.md | copy commands; tmp-examples; hand-off rule | unknown | keep |
| W2 | work-copy.md | no rm -rf, stated twice | unknown | merged |

Not tested: wording against a live triage run.
