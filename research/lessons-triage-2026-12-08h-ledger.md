# Lessons triage 2026-12-08 h (10 actionable entries)

Generic wording only (public repo). Created 2026-12-08. Nine entries come from one session that ran the triage and reworked
`skill-feedback-triage`; one from the gam-interpretation currency check; one manual entry from an earlier triage run.
The triage skill was reworked today (rework-log), so patches there are judged against that rework.

## Section index

1. Requirements
2. Rounds (one section per issue)
3. Open research items
4. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Research and ledger rows before the triage table (gate 1) | 2026-12-08 |

## 2. Round 2026-12-08: patch gate batch trigger

Entries covered: 639 (triage, missing-guidance). Outcome proposed: fix (rung 3, code).
Tier: B (target flagged by patch_gate and churn table).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `scripts/churn.R` line 138: `skill_files >= 4` alone yields `rework-or-defer`, so a batch of reference-only edits is always flagged |
| Upstream (NEWS, docs, issues) | not applicable | own script |
| CRAN | not applicable | own script |
| Skill text read | done | triage-method.md "Patch gate" describes the batch trigger as a prompt to look, not as churn |

### Proposal

Rung 3: require `file_edits >= 1` as well for the batch trigger (one-line change in `patch_gate()`), and say so in the Patch gate paragraph (replace, not append). Broader option: drop the batch trigger; not chosen, it still catches many-file sweeps over churned files.

## 2. Round 2026-12-08: scripted edits staged from R

Entries covered: 642 (env-difference), 648 (bug). Outcome proposed: fix (merge into existing sentences). 2 reports, same session.
Tier: B (2 reports).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | the failed parse was in a one-off script; the R error ("'\(' is an unrecognized escape") is standard R behaviour for `\(` in a normal string |
| Upstream (NEWS, docs, issues) | not applicable | R string escapes are documented behaviour |
| CRAN | not applicable | |
| Skill text read | done | work-copy.md line 19 covers only copies for comparison; triage-method.md line 100 covers `\r` only |

### Proposal

Merge into work-copy.md line 19 ("any file R must read or source, including a staged patch script") and triage-method.md line 100 (backslash sequences such as `\r` or `\(`, long replacements; check each edit applied with grep before linting). Rung 1; no enforcement is possible.

## 2. Round 2026-12-08: usage log copy and churn counts

Entries covered: 646 (missing-guidance), 647 (missing-guidance). Outcome proposed: fix (merge into usage-review.md step 1 and 2).
Tier: B (churned target, `patch_gate` rework-or-defer).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | usage-review.md step 1 gives `read_usage(path)` with no mention of the home-folder block; `usage_churn_table()` counts all commits (churn.R), unlike `patch_gate()` |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN | not applicable | |
| Skill text read | done | usage-review.md is 1.6 KB, 6 steps |

### Proposal

Step 1: copy the log with bash into `tmp-examples/` (same route as work-copy.md), delete afterwards. Step 2: one clause that counts include one-line fixes. Not chosen: a `min_lines` argument in `usage_churn_table()` (rung 3), since the table is a ranking aid and one report is low confidence.

## 2. Round 2026-12-08: confirm-first rule for small reworks

Entries covered: 641 (user-correction, low). Outcome proposed: park.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not applicable | process question |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN | not applicable | |
| Skill text read | done | rework.md step 5 says table approval covers the decision and inventory is confirmed before editing; the table row can carry a compact inventory. No objection from the user in the session; the rule is not contradictory, it was skipped |

### Proposal

Park: one low-confidence report, the user raised no objection, and loosening a safety gate on one report is the wrong direction.

## 2. Round 2026-12-08: undo for a mistaken deferral row

Entries covered: 640 (missing-guidance, low). Outcome proposed: park.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not applicable | |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN | not applicable | |
| Skill text read | done | archive-checklist.md already says deferrals are logged at archive time for defer rows; the mistake was a user-of-script error, a one-off |

### Proposal

Park.

## 2. Round 2026-12-08: git status line-ending noise

Entries covered: 644 (env-difference, low). Outcome proposed: already-present.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `git status --short` lists 32 modified files; the `LF will be replaced by CRLF` warnings appear (autocrlf=true) |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN | not applicable | |
| Skill text read | done | archive-checklist.md line 38 already names `git diff --stat --ignore-cr-at-eol` and the harmless warnings |

### Proposal

already-present.

## 2. Round 2026-12-08: gate 1 forces low-risk outcomes

Entries covered: 651 (manual, user-correction, high). Outcome proposed: already-present (fixed by commit 65eee2c).
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not applicable | process rule |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN | not applicable | |
| Skill text read | done | The entry (16:51) predates the rework commit 65eee2c (17:11) that introduced tiers A/B, "research comes first" and `ledger_check()`; SKILL.md gate 1 now says research is done before the table. The entry does not postdate the fix, so it is not a failed fix |

### Proposal

already-present. Re-check after the next run whether the table still defaults to park.

## 2. Round 2026-12-08: gratia news page length

Entries covered: 650 (gam-interpretation, env-difference, low). Outcome proposed: park.
Tier: A.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | the page changes over time; not re-fetched |
| Upstream (NEWS, docs, issues) | not applicable | |
| CRAN | not applicable | |
| Skill text read | done | recent-developments.md (11.2 KB) is a reference file; the fact (newest entries at the top) is plausible but unverified |

### Proposal

Park: one low-confidence report, recent-developments.md is already large.

## 3. Open research items

| # | Item | Status |
|---|---|---|
| 1 | Test the changed batch trigger on a reference-only batch | open until edited |

## 4. Log

- 2026-12-08: read the inbox (10 actionable), patch gate and churn table run, rows above written before the table.
