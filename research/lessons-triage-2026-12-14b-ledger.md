# Lessons triage 2026-12-14b research ledger (groups A, B, E, F, I of the ranking)

Generic wording only (public repo). Created 2026-12-14. Follows `lessons-triage-2026-12-14-ledger.md`, which covered
earlier entries of the same day; its rounds A to C were implemented in commit 72062f7 (12:27). This run covers the
ranking groups the user chose from 26 actionable entries.

## Section index

1. Requirements
2. Round A: ledger_check substring match (2 entries)
3. Round B: CRLF written by tsv writers and edit habits (3 entries)
4. Round I: lint_skills positional argument (1 entry)
5. Round E: job-opportunity-watch code defects (3 entries)
6. Round F: job-opportunity-watch evidence and classification rules (4 entries)
7. Open research items
8. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Research recorded before the table; user approves before any edit | standing |
| R2 | A rework-first or rework-or-defer verdict is deferred only by the user's explicit choice | standing |
| R3 | User picked groups A, B, E, F and I from the ranking of 26 entries | 2026-12-14 |

## 2. Round A: ledger_check substring match

Entries covered: ledger_check rejects the word "depending" as a substring of the banned word; ledger_check hit the same substring bug while writing the ledger. Outcome proposed: already-present.
Tier: B (recurrence of a closed issue, rung 3, flagged target).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Fresh R process on the current script: a section with "depending" and "spending" passes; a section with the banned word as a whole word fails with a count and the first line |
| Upstream (NEWS, docs, issues) | not applicable | own script |
| CRAN or Bioconductor | not applicable | own script |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `ledger_check.R` header and `triage-checks.md` read; the script matches `\b...\b` since commit 72062f7 |

### Facts supported / claims with no source

Both entries come from a session that started at 12:15, before the fix commit at 12:27, so the session saw the old code: not a failed fix. Residual asks (print every matching line, template note) are not needed: the message gives the count and the first line, and only the whole word trips the check now.

### Proposal

already-present, no edit.

## 3. Round B: CRLF written by tsv writers and edit habits

Entries covered: rework_defer wrote CRLF into the tracked deferral table; an unrelated tracked file showed as modified through the whole run; R writeLines on Windows rewrote edited reference files with CRLF. Outcome proposed: already-present for all three.
Tier: B (3 reports of one cause, rung 3).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Fresh process on the current scripts: two `rework_defer()` calls give a table with 0 carriage-return bytes (writer goes through `write_lf()`, a binary connection) |
| Upstream (NEWS, docs, issues) | done | already recorded in the earlier ledger of the same day: text-mode connections translate newlines on Windows, binary ones do not |
| CRAN or Bioconductor | not applicable | base R connection mode |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `triage-method.md` already says to prefer the edit tool, run `fix_eol()` and `size_delta()`; `lessons_state.R` and `churn.R` use `write_lf()` |

### Facts supported / claims with no source

The unexplained modified file is explained by the deferral table writer. All three sessions started before commit 72062f7 or are the earlier-day report that the earlier ledger already closed. The suggested "fix_eol() after rework_defer()" archive step is unnecessary now that the writer is LF-safe.

### Proposal

already-present, no edit.

## 4. Round I: lint_skills positional argument

Entries covered: lint_skills called with a positional skill name lints nothing. Outcome proposed: already-present.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Fresh process on the current script: `lint_skills("keypoint-moseq")` now stops with a message that names `skills =` |
| Upstream (NEWS, docs, issues) | not applicable | own script |
| CRAN or Bioconductor | not applicable | own script |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | guard added in commit 72062f7 |

### Proposal

already-present, no edit.

## 5. Round E: job-opportunity-watch code defects

Entries covered: jw_tags_record fails with write_tsv not found; jw_s4_extra blocked by open s5 lock but registers the row; jw_s4_amend needs arrow, jsonlite and script_dir in a fresh R session. Outcome proposed: fix for the first two; park for the third.
Tier: B (rung 3, three reports of related causes, flagged targets).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Fresh process, `jw_core.R` loaded normally: `write_tsv` is visible (readr is attached by the file), but with readr detached `.tsv_write()` fails with "could not find function". `jw_s4_extra()` with s4 done and an s5 lock open: the call errors on the lock, the part row is already written (`jw_parts_read` shows it), and a second call says the id is already decided. After `jw_load()` in a fresh process `schema`, `fromJSON` are visible and the script_dir option is absolute, so the `jw_s4_amend` entry did not reproduce |
| Upstream (NEWS, docs, issues) | not applicable | own scripts |
| CRAN or Bioconductor | not applicable | own scripts |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `stage-s4-classify.md` Start block calls `jw_load()`; `jw_report.R` already normalises the script_dir option (since the 2026-10-28 run) |

### Facts supported / claims with no source

Supported: the unqualified `write_tsv` call and the write-before-lock order in `jw_s4_extra`. Not supported: the `jw_s4_amend` failures, which need a session where the packages were not attached or `jw_load()` had not sourced the pipeline files; the files attach arrow and jsonlite themselves when sourced. Cause behind the symptom: both fixed items depend on a side effect (attached package, lock taken after the write), so each fails only in an unusual session or order.

### Proposal

`jw_core.R`: `readr::write_tsv`. `jw_pipeline.R`: `jw_s4_extra` takes the s4 lock (re-opening a closed s4) before the part is written, restores the lock and status if the write fails. Test added to `test_pipeline.R`. The `jw_s4_amend` entry: park, 45 days, recheck if it recurs with the session's load steps recorded.

## 6. Round F: job-opportunity-watch evidence and classification rules

Entries covered: paginated JS listing probed as fine but showed only the first page; webfetch snippets of a JS portal are not evidence; user correction of a downgraded verdict; Irrelevant status used for an eligibility rejection. Outcome proposed: fix (text for three, probe note plus report column for two).
Tier: B (recurrence: `classification.md` already carries a "wrong Irrelevant verdict" section from earlier corrections; rung 3; 4 reports, one project).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs the user's portal and a live paginated listing; the code path was read: no pagination or load-more detection exists in `jw_probe.R` (grep finds none in scripts or references) |
| Upstream (NEWS, docs, issues) | not applicable | own text and scripts |
| CRAN or Bioconductor | not applicable | `chromote` already used for the render rung |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `classification.md` "Reading eligibility wording" covers wrong Irrelevant verdicts but never defines Irrelevant against Rejected; `stage-s4-classify.md` says "never claim verification when access failed" and to use the official page a search returns, but not that a search hit with another offer id or past deadline is a different posting, nor what to do with the verdict when the official page stays unreadable; the s6 report table of new items shows class, status and notes, not the reason |

### Facts supported / claims with no source

Supported: the missing definition, the missing verdict rule, the missing pagination hint. The earlier text-only fix for wrong Irrelevant verdicts did not prevent this one (a hard-eligibility rejection filed as Irrelevant), so the next rung is a visible reason in the report, not louder wording. Not supported: the suggestion that summary.md list class A rows from curated boards: the s4 rows carry no source id, so it would need a join through s2; one report, left out.

### Proposal

`classification.md`: merge one decision-rule sentence into the "Reading eligibility wording" list (Irrelevant = central duties unrelated; Rejected = hard rule such as qualification, FTE, language, contract). `stage-s4-classify.md`: merge into the existing fetch paragraph that a search hit is a lead to the official page, to name offer id and dates seen, to treat another id or a past deadline as a different posting, and to keep the original verdict with partial evidence when the official page stays unreadable. `report.qmd`: add the `why` column to the new-opportunities table so every class A row shows its reason. `jw_probe.R`: note a next-page or load-more link on the read page in the source note; unit test in `test_fetch_ladder.R`.

## 7. Open research items

| # | Item | Status |
|---|---|---|
| 1 | `jw_s4_amend` namespace and script_dir failures: not reproduced; recheck if it recurs | open until due |
| 2 | Curated-board class A listing in summary.md needs a source join | not started, one report |

## 8. Log

- 2026-12-14: read the 10 entries of the five groups, grepped the named skills, found that groups A, B and I were fixed at 12:27 the same day (commit 72062f7) and verified each in fresh R processes, reproduced the two job-watch defects, ran the patch gate.
