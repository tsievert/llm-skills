# Lessons triage 2026-12-14c research ledger (full run of the 19 remaining actionable entries)

Generic wording only (public repo). Created 2026-12-14. Follows `lessons-triage-2026-12-14b-ledger.md`, whose subset run left
these entries untouched. Entries are keyed by file, skill and title in the dispositions ledger; numbers here are valid for this run only.

## Section index

1. Requirements
2. Round A: location-aware fit out of GPU memory (1 entry)
3. Round B: JS-only portals recorded for re-investigation (2 entries)
4. Round C: console flood from the headless pipeline (1 entry)
5. Round D: generic titles rejected unopened (1 entry)
6. Round E: web_search per-turn limit (1 entry)
7. Round F: patch-gate friction on small edits (2 entries)
8. Round G: usage_churn_table calls (2 entries)
9. Round H: numbered entry index helper (1 entry)
10. Round I: repeat work already done the same day (1 entry)
11. Round J: already-present, no-change and reject singles (7 entries)
12. Open research items
13. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Research recorded before the table; user approves before any edit | standing |
| R2 | A rework-first or rework-or-defer verdict is deferred only by the user's explicit choice | standing |
| R3 | All 19 remaining actionable entries handled in one run (below the 20-entry large-inbox threshold) | 2026-12-14 |

## 2. Round A: location-aware fit out of GPU memory

Entries covered: location_aware=True ran out of GPU memory in count_transitions (keypoint-moseq). Outcome proposed: needs-info (unchanged).
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | needs 300 recordings and an 80 GB GPU |
| Upstream (NEWS, docs, issues) | done | jax-moseq 0.3.15 notes (read via the releases API, 2026-12-14) cut location-aware peak memory (syllable step, `stateseq_marginals`, state statistics); `count_transitions` is not named in them. The failing fits predate 0.3.15 |
| CRAN or Bioconductor | not applicable | Python package |
| OpenAlex (method claims) | not applicable | no method claim |
| Skill text read | done | `kpms-version-changes.md` carries the 0.3.14 and 0.3.15 location-aware rows; `hpc-job-scripts/SKILL.md` step 5 already asks for one task before an array on a never-run GPU path |

### Facts supported / claims with no source

Supported: upstream reduced location-aware memory two days after the report. Not supported: whether `count_transitions` is still the failing step on 0.3.15; no new report or retest exists. Proposal: stays needs-info, no edit (two days old, a retest is the user's).

## 3. Round B: JS-only portals recorded for re-investigation

Entries covered: JS-rendered portals return no vacancies, revisit; user asked to record JS-only portals as lessons to revisit (job-opportunity-watch). Outcome proposed: fix.
Tier: B (2 reports, same session; target `pipeline.md` flagged by the gate, so the fix goes elsewhere).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `jw_source_health()` (read, `jw_state.R`) already returns every `ok_js_suspect` or `blocked` source with `consec_fail` and note, but `consec_fail` is 0 for `ok_js_suspect`, so the number of weeks in that state is not available |
| Upstream (NEWS, docs, issues) | not applicable | own scripts |
| CRAN or Bioconductor | not applicable | no package removes the problem |
| Skill text read | done | `stage-s1-probe.md` ("several weeks" is a replacement candidate), `portal-quirks.md` fetch ladder and `jw_suggest_routes()` notes, `stage-s6-report.md` item 6 (list repeat JS-only sources once under manual check), `maintaining-links-and-profile.md`. The probe ladder already tries render, feeds, sitemaps and APIs |

### Facts supported / claims with no source

Supported: the report lists repeat JS-only sources but says nothing about how long they have been unreadable or what was tried. Cause: the state table counts only failures, so a JS-only source looks healthy to the weeks counter. Proposal (rung 1, text): in `stage-s6-report.md` item 6, take the manual-check list from `jw_source_health()`, quote the `try:` routes already in the probe note, and end the line with a re-investigation prompt. Broader option (a js-weeks counter in `jw_state.R`): not taken, the first-seen date can be read from earlier run folders and nothing shows that the count changes a decision.

## 4. Round C: console flood from the headless pipeline

Entries covered: tar_make console output floods the conversation (job-opportunity-watch). Outcome proposed: fix.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | Toy targets pipeline in `tmp-examples/`: `tar_make(callr_arguments = list(stdout = log, stderr = "2>&1"), reporter = "silent")` still printed 7 console lines (targets relays the child output). `callr::r_bg(function() targets::tar_make(reporter = "silent"), stdout = log, stderr = "2>&1", wd = <root>)` printed nothing, exit status 0, all 6 lines in the log file |
| Upstream (NEWS, docs, issues) | not applicable | behaviour measured locally |
| CRAN or Bioconductor | not applicable | callr and targets already used |
| Skill text read | done | `pipeline.md` says "fresh background R process (callr default)" but a default `tar_make()` still relays progress to the console; `SKILL.md` says "run as a background R process or from the console" |

### Facts supported / claims with no source

Supported: the default callr route is not quiet. Proposal: one sentence in `job-opportunity-watch/SKILL.md` (not flagged) giving the `callr::r_bg` call with a log file and telling the assistant to read only the log tail. `pipeline.md` is flagged and keeps its text.

## 5. Round D: generic titles rejected unopened

Entries covered: title-only skim misses generic titles (job-opportunity-watch). Outcome proposed: park (45 days).
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | depends on a live aggregator queue |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | `classification.md` says opening a handful of generic-titled tier-2 rows is the cost of an aggregator; `stage-s4-classify.md` allows `rejected_title` with nothing else |

### Facts supported / claims with no source

One report, low confidence, accepted risk of about 8 rows. The existing text already tells the assistant to open some; the entry asks for a batch first-lines fetch, which is a feature with no second report. Park for 45 days from 2026-12-14; a second report decides a helper.

## 6. Round E: web_search per-turn limit

Entries covered: web_search per-turn limit hit during source hunt (social-research-search). Outcome proposed: reject.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | a property of the host assistant, not of a script |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | `social-research-search` uses the Bluesky and Mastodon helper, not `web_search`; the entry arose in a job-search session |

### Facts supported / claims with no source

The limit is a platform behaviour and the entry named the right workaround. No skill text would prevent it. Reject as environment-specific.

## 7. Round F: patch-gate friction on small edits

Entries covered: patch gate returns rework-first for a two-string message change; patch gate rework-first for every small edit to recently reworked files (skill-feedback-triage). Outcome proposed: fix.
Tier: B (2 reports, target flagged by the gate).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `patch_gate()` run today on 7 files: two verdicts `rework-or-defer` (`patch-gate.md`, SKILL.md) from the width rule alone, one per file, each needing its own decision |
| Upstream (NEWS, docs, issues) | not applicable | own script |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | `patch-gate.md` has a standard reason for a width-only flag but no way to approve several files with one decision; `rework_defer()` takes one target per call |

### Facts supported / claims with no source

Supported by two reports and today's run. Proposal (rung 1): in `patch-gate.md`, one table line may defer several files of one skill that carry only the width-only flag, with the standard reason; approving the table is the explicit choice. File flagged (6 minor edits recorded, 2.7 KB); a rework would not remove the friction, which comes from the rule, so defer with the reason "small edit, no contradiction or overlap". Broader option (relax the gate in code): not taken, the gate's recorded purpose is to make deferral an explicit choice.

## 8. Round G: usage_churn_table calls

Entries covered: usage_churn_table shows NA loads and uncovered for skills with no recent loads; usage_churn_table called with a positional number failed (skill-feedback-triage). Outcome proposed: fix.
Tier: B (2 reports, target flagged).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `usage_churn_table(usage = U)` prints loads 0 for skills with no loads; without `usage` the column is NA (the cause of the NA report). `uncovered` is NA by design for a skill never reworked. A positional number goes to `repo` and errors |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | SKILL.md step 3 says `usage_churn_table()` with no arguments, so `usage` is never passed |

### Facts supported / claims with no source

Cause: the documented call omits `usage`, and the first argument invites a number. Proposal (rung 2, enforcement): a guard in `churn.R` that stops with a message when `repo` is numeric (as `lint_skills` now does), and SKILL.md step 3 shows `usage_churn_table(usage = U)` (size-neutral, trimmed elsewhere). A comment names what `uncovered` NA means.

## 9. Round H: numbered entry index helper

Entries covered: print of a numbered index failed after the entry print (skill-feedback-triage). Outcome proposed: fix.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `print(df[, cols], n = 30)` on a plain data frame errors (the same ad hoc print was needed again in this run); no `lesson_index()` exists in `read_lessons.R` |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | `read_lessons.R` and the large-inbox rule in `triage-method.md` |

### Facts supported / claims with no source

Supported by this run. Proposal: `lesson_index(L)` (number, skill, type, title), mentioned in the large-inbox paragraph of `triage-method.md` (not flagged).

## 10. Round I: repeat work already done the same day

Entries covered: ranking repeated work already researched and fixed earlier the same day (skill-feedback-triage). Outcome proposed: add-note.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | this run: the 13 untouched entries named in the earlier ledger plus 6 newer ones; `git log --since` and the ledger list showed the earlier run before any ranking |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | `triage-method.md` Recurrence bullet compares session start with the fix commit time, but no step says to list same-day ledgers and commits before the ranking |

### Facts supported / claims with no source

Proposal: one clause in the large-inbox paragraph (rung 1). A helper that lists same-day fixes (rung 2) is not taken: one report, and the git log plus ledger list takes one command.

## 11. Round J: already-present, no-change and reject singles

Entries covered: keeping a file size-neutral took four trim passes; group labels from a hand-off brief did not map; hand-off count differed from the list; dispositions_add reported "updated" rows; entry printing truncates above about 12 entries; leftover work copy existed; pipeline test helpers could not be sourced from outside the tests folder. Outcomes: already-present (109, 114, 118, 119, 127), no-change (128), reject (133).
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `size_delta()` in `churn.R` (commit 72062f7, 12:27) prints byte deltas against HEAD; `dispositions_add()` prints the updated keys (same commit); `triage-method.md` large-inbox paragraph already says to key groups by `L$key` and compare a brief's count with the filtered list. The sessions of 109, 114, 118 and 119 started on 2026-12-12 before those changes |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | SKILL.md step 1 says "12 entries per call" for `lesson_print` and to print in separate calls; the work-copy recipe moved the leftover copy as designed (entry 128 says the step held up) |

### Facts supported / claims with no source

The pipeline test entry ran non-test top-level code of a test file from another directory; the documented route is the test runner from its folder, and the helpers still defined, so it is a use outside the documented path: reject.

## 12. Open research items

| # | Item | Status |
|---|---|---|
| 1 | Location-aware fit on kpms 0.8.10 with jax-moseq 0.3.15 at the original data size | waiting for the user's retest |
| 2 | Second report of generic-title misses (park, due 2027-01-28) | waiting |

## 13. Log

- 2026-12-14: read the inbox (19 actionable, 3 parked-looking older entries covered by `parked_age`), read 2026-12-14 and 14b ledgers, fetched jax-moseq releases (0.3.12 to 0.3.15), tested quiet pipeline runs (callr_arguments fails, `callr::r_bg` with a log works), ran `patch_gate()` and `usage_churn_table(usage = U)`.
