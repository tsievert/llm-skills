# Lessons triage 2026-12-14 research ledger

Generic wording only (public repo). Created 2026-12-14. Full run over 17 actionable entries (16 new, 1 needs-info);
2 parked entries not due (parked under 45 days); watermark was 2026-12-12T21:08:17.

## Section index

1. Requirements
2. Round A: CRLF written by tsv writers (3 entries)
3. Round B: ledger_check substring match (1 entry)
4. Round C: lint_skills positional argument (1 entry)
5. Round D: size budget helper and patch-gate friction (2 entries)
6. Round E: hand-off group keys and dispositions message (3 entries)
7. Round F: job-opportunity-watch code defects (2 entries)
8. Round G: job-opportunity-watch tar_make console flood (1 entry)
9. Round H: job-opportunity-watch JS-only portals and generic titles (3 entries)
10. Round I: keypoint-moseq location-aware OOM (needs-info, unchanged)
11. Open research items
12. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Research recorded before the table; user approves before any edit | standing |
| R2 | A rework-first verdict is deferred only by the user's explicit choice | standing |

## 2. Round A: CRLF written by tsv writers

Entries covered: rework_defer wrote CRLF into the tracked deferral table; an unrelated tracked file showed as modified through the whole run; R writeLines on Windows rewrote edited reference files with CRLF. Outcome proposed: fix (code), already-present for the editing-habit entry.
Tier: B (3 reports of one cause, rung 3, targets flagged by the patch gate).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Read the code: `rework_defer()` appends with `cat(..., append = TRUE)` to a text-mode connection, `dispositions_add()` uses `write.table(file)`, `lessons_state.R` uses `writeLines`. On Windows all three translate `\n` to CRLF. `.gitattributes` has `eol=lf` for md, R, sh, py, qmd but not tsv, so tsv files show as modified with an LF to CRLF warning |
| Upstream (NEWS, docs, issues) | done | R documentation of `file()`: text-mode connections translate newlines on Windows; a `"wb"` connection does not. Base R behaviour, no tracker to search |
| CRAN or Bioconductor | not applicable | a base R connection mode, no package needed |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `triage-method.md` already says to prefer the edit tool and run `fix_eol()` before linting (covers the editing-habit entry); the archive checklist does not mention the tsv writers |

### Facts supported / claims with no source

Supported: the three writers and the missing tsv rule. The cause behind the symptom: each writer relies on text-mode newline translation, so every future writer has the same risk. Fix class: one LF-safe write helper used by all tsv writers, plus a `.gitattributes` rule so git stops warning (rung 3).

### Proposal

`churn.R` (`rework_defer`), `lessons_state.R` (`dispositions_add`, `writeLines` for AGENTS.md watermark): write through a `"wb"` connection. `.gitattributes`: add `*.tsv text eol=lf`. The editing-habit entry: already-present.

## 3. Round B: ledger_check substring match

Entries covered: ledger_check rejects ordinary words that contain the banned word. Outcome proposed: fix.
Tier: B (target flagged by the patch gate, edited recently).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Read the grep on the banned word in `ledger_check.R`: it is a case-insensitive substring match, so longer words that contain it trip it |
| Upstream (NEWS, docs, issues) | not applicable | own script |
| CRAN or Bioconductor | not applicable | own script |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `triage-checks.md` says the check stops on the banned word; it does not say substrings count |

### Proposal

Match the whole word with word boundaries and print the matched word. Rung 3, a one-line change.

## 4. Round C: lint_skills positional argument

Entries covered: lint_skills called with a positional skill name lints nothing. Outcome proposed: fix.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Read the code: signature is `lint_skills(repo, skills)`, so a positional name becomes `repo`; `list.dirs` of a missing path gives nothing and the table is empty |
| Upstream (NEWS, docs, issues) | not applicable | own script |
| CRAN or Bioconductor | not applicable | own script |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | SKILL.md shows both `lint_skills()` and `lint_skills(skills = ...)`; the failure is silent |

### Proposal

Stop with a message pointing to `skills =` when `repo` is not an existing directory, and when no skill folder is found. Rung 3.

## 5. Round D: size budget helper and patch-gate friction

Entries covered: keeping a file size-neutral took four trim passes; patch gate returns rework-first for a two-string message change. Outcome proposed: fix for the first (new helper); park for the second.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | process friction, nothing to run |
| Upstream (NEWS, docs, issues) | not applicable | own scripts |
| CRAN or Bioconductor | not applicable | no package fits |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `patch-gate.md` already lets a trivial note in a file with no contradiction be a valid deferral reason, and the user decides on rework-first; the gate works as designed. No byte-delta helper exists |

### Proposal

Add `size_delta(paths)` to `churn.R`: bytes now against HEAD. The gate friction entry has one report with low confidence: park, recheck in 45 days.

## 6. Round E: hand-off group keys and dispositions message

Entries covered: group labels from a hand-off brief did not map onto the entries; hand-off count differed from the list; dispositions_add reported updated rows without naming them. Outcome proposed: fix (merge into existing text and code).
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `dispositions_add` prints only counts (line with "added, updated"); `triage-method.md` large-inbox section says to key ranking rows by `L$key` but does not say the hand-off brief stores keys or that later entries are a new batch |
| Upstream (NEWS, docs, issues) | not applicable | own scripts |
| CRAN or Bioconductor | not applicable | own scripts |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `archive-checklist.md` already says a hand-off lists issues by title; the large-inbox section does not mention the first step of comparing counts |

### Proposal

One sentence replaced in the large-inbox section: hand-off stores group membership as `L$key` and the first step compares the brief's count with the filtered list; later entries are a new batch. `dispositions_add` prints the keys of updated rows.

## 7. Round F: job-opportunity-watch code defects

Entries covered: jw_tags_record fails with write_tsv not found; jw_s4_extra blocked by an open s5 lock but registers the row. Outcome proposed: fix (both).
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `jw_core.R` line 42 calls `write_tsv` unqualified; the `library(readr)` sits in a loader function, so a session that did not run it fails. `jw_s4_extra` calls `jw_part_write` before `jw_stage_begin` takes the lock, so a lock error leaves the part written and the next call sees the id as known |
| Upstream (NEWS, docs, issues) | not applicable | own scripts |
| CRAN or Bioconductor | not applicable | own scripts |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `state-and-files.md` and `stage-s5-discover.md` name both functions; neither documents an ordering |

### Proposal

`readr::write_tsv`. In `jw_s4_extra`, check the lock (and take it when s4 is closed) before the part is written, so the call is all or nothing. Rung 3.

## 8. Round G: job-opportunity-watch tar_make console flood

Entries covered: tar_make console output floods the conversation. Outcome proposed: fix (wording).
Tier: B (recurrence of text that already exists: SKILL.md says run as a background process "or from the console").

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs the user's links and a full probe run |
| Upstream (NEWS, docs, issues) | not applicable | own text |
| CRAN or Bioconductor | not applicable | `callr` already default in targets |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `pipeline.md` says a fresh background callr process; SKILL.md says "background R process or from the console". The assistant read "from the console" as allowed; the callr default still streams progress into the tool output |

### Proposal

Replace the SKILL.md clause: from the assistant, start `assets/pipeline/run_weekly.R` as a background task and read its log; do not call `tar_make()` through the R code tool. Rung 2, same size.

## 9. Round H: job-opportunity-watch JS-only portals and generic titles

Entries covered: JS-rendered portals return no vacancies; user asked to record JS-only portals as lessons to revisit; title-only skim misses generic titles. Outcome proposed: fix (report wording) for the first two, park for the third.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs the user's source list and weekly state |
| Upstream (NEWS, docs, issues) | not applicable | own scripts |
| CRAN or Bioconductor | not applicable | `chromote` already optional in the fetch ladder |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | `stage-s6-report.md` step 6 already lists repeat JS-only sources once under manual check; `portal-quirks.md` has the ladder and `jw_suggest_routes()`. Missing: the list does not carry a prompt to re-investigate with those tools. The title-skim entry is low confidence |

### Proposal

Extend step 6 of `stage-s6-report.md`: each repeat JS-only source gets a "re-investigate" line naming `jw_suggest_routes(url)`. No new code. Generic-title batch fetch: park.

## 10. Round I: keypoint-moseq location-aware OOM (unchanged)

Entries covered: location_aware=True ran out of GPU memory in count_transitions. Outcome proposed: needs-info (kept).
Tier: A (no new information since the 2026-12-12 round; see `lessons-triage-2026-12-12d-ledger.md`).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs an 80 GB GPU and the user's data |
| Upstream (NEWS, docs, issues) | done | recorded in the 2026-12-12d ledger: jax-moseq 0.3.15 cut location-aware peak memory; version in the failing fit unknown |
| CRAN or Bioconductor | not applicable | JAX |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text | done | unchanged since that round |

### Proposal

Leave as needs-info; the asked retest has not been reported.

## 11. Open research items

| # | Item | Status |
|---|---|---|
| 1 | Parked: kappa x seed sweep (kpms) and single-animal/multi-animal merge (DLC) are flagged likely stale by the screen; neither is due. Terms matched by the screen are not a recipe or a merge procedure in the target files | open until due |

## 12. Log

- 2026-12-14: read all 17 actionable entries, ran target scan, churn and patch gate, read the target code for rounds A to H.
