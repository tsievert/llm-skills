# Lessons triage 2026-12-12 (third subset run: group H, triage process) research ledger

Generic wording only (public repo). Created 2026-12-12. Continues `lessons-triage-2026-12-12-ledger.md` and `lessons-triage-2026-12-12b-ledger.md`.
Subset run: no watermark move, no archiving. Group H = the 17 actionable `skill-feedback-triage` entries.

## Round 2026-12-12 V: ledger_check usability (signature, heading level, the word in ordinary text, later rounds)

Entries covered: ledger_check call shown without its signature; ledger_check needs level-2 headings and rejects one particular word; ledger_check rows in a follow-up round were not run. Outcome proposed: fix (script default, clearer messages, one sentence in `triage-checks.md`).
Tier: B (three reports in two sessions, rung 3, target flagged by the patch gate).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | synthetic ledgers in `tmp-examples/`: calling with only the path stops with "argument issues is missing"; a level-3 round heading gives "no ledger section heading matches" with no hint about the level; a section that contains the rejected word in ordinary prose gives "section still says ..." without the offending line. All three reproduced |
| Upstream (NEWS, docs, issues) | not applicable | own script, no third-party claim |
| CRAN or Bioconductor | not applicable | a 40-line text check; no package fits |
| Skill text read | done | `triage-checks.md` names `ledger_check()` without a call form and says it runs before the table; the ledger template already shows `## ` headings but nothing states that the check needs them; no text says it also covers rounds added after the table |

### Sources

| Source | Status | Facts |
|---|---|---|
| `scripts/ledger_check.R` | read | header comment shows the signature; the function stops on first missing argument, matches headings only at level 2, scans each section for the rejected word |
| `assets/research-ledger-template.md` | read | `## 2. Round` form |
| the three entries | read | high confidence for two |

### Facts supported / claims with no source

All three symptoms reproduced. The cause is that the check demands knowledge (the second argument, the heading level) that only the script header holds. Fix class: make the check forgiving and self-explaining rather than adding prose.

### Proposal

`ledger_check(ledger, issues = NULL)`: with no `issues`, check every level-2 section whose heading contains "Round" (so a round added later is covered by one call). Level-3 or deeper match: message names the heading level. The rejected-word message quotes the first offending line. `triage-checks.md`: one sentence giving the call form and that it is re-run after any round added later. Rung 3 plus 1. Broader option: a lint of the ledger inside `lint_skills()`. Not taken: ledgers are outside skill folders.

## Round 2026-12-12 W: parked entries (recheck-only run, long output, verdict storage, resolving one entry)

Entries covered: a very long parked_recheck table for a small run; no step for a recheck-only request; dispositions_add on already-parked entries only refreshes rows; a follow-up research request on a parked entry has no documented path. Outcome proposed: rework of the parked section of `triage-checks.md` plus a small script change.
Tier: B (four entries on one topic, target flagged by the patch gate; the section already carries a third paragraph of caveats).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `parked_recheck()` returns and prints all parked rows sorted by share, with a message line of counts only; with many parked entries the table is long. `dispositions_add()` with `park` on entries already parked reports updated rows only (reported count; code path read) |
| Upstream (NEWS, docs, issues) | not applicable | own scripts |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | `triage-checks.md` "Re-checking parked entries": expiry paragraph, a screen paragraph with run-specific statistics, a large-backlog subagent paragraph; no recheck-only variant, no resolve-one recipe, no statement of where verdicts go |

### Sources

| Source | Status | Facts |
|---|---|---|
| `triage-checks.md` | read whole | 7.2 KB; parked section is the longest block |
| `scripts/lessons_analysis.R` | read | `parked_recheck` ends with `out[order(-out$share), ]` after one message line |
| `archive-checklist.md` | read | variants table covers "partial close-out"; no recheck-only row |
| the four entries | read | confidence low or medium, all one project |

### Facts supported / claims with no source

Supported by reading: no documented path for the two missing procedures; the printed table length. Not supported: exact line counts (taken from the entry). The recheck-only and resolve-one recipes follow existing practice (work copy, dump, subagent verdict table, ledger table, `dispositions_add`) and need no new mechanism.

### Proposal (rework, inventory in the reply)

Restructure the section into a short decision table (situation, steps, what is recorded) covering: due entries, the screen, recheck only, resolve one, large backlog. Remove run-specific statistics. `parked_recheck(L, show = "flagged")` prints only likely_stale rows when there are more than 15 parked entries (rung 3). Net size of `triage-checks.md` must not grow. Broader option: fold into the archive checklist variants table. Not taken: it is a research procedure, not an archiving step.

## Round 2026-12-12 X: rework and archive steps (inventory placement, deviations, byte-driven trims, per-run limit, unrelated files)

Entries covered: rework inventory for a large reference needs separate confirmation after table approval; rework inventory deviation recorded in the ledger; edit mistake from byte-saving trims; second rework in one run did not hit the per-run limit text; git checkout of an unrelated modified file was blocked. Outcome proposed: fix (five small edits).
Tier: A (single reports, rung 1, one script line at rung 3).

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | `rework.md` step 4 names the net-size rule without the lint threshold or a measuring cadence; step 5 requires a separate inventory for files over 5 KB with no way to combine it with the table question; nothing on deviations from a confirmed inventory. `patch_gate()` takes `reworks_this_run` from the caller and prints nothing about reworks already logged on the day. `archive-checklist.md` has no line on unrelated modified files |
| Reproduction | not possible | process behaviour; the per-run count can be read from the rework log (code read) |

Facts: lint warns above 12,000 bytes (the lint output states KB in decimal). Rework log rows carry dates, so "reworks logged today" is one count. The permission layer blocks reverting a modified file the assistant did not change.

Proposal: `rework.md` step 4 (threshold in bytes, measure after each edit batch, reread each changed line), step 5 (the inventory may be shown together with the final table question when both are approved in one answer), one clause on deviations (only to keep a rule, stated in the reply and ledger); `patch_gate()` prints how many reworks the log holds for today; `archive-checklist.md` one sentence in the HISTORY bullet (never revert unrelated modified files, keep appends in their own commands). Rung 1, one rung 3 line. Broader option: a rework checklist script. Not taken: five reports in total, none repeated.

## Round 2026-12-12 Y: tool quirks and one-offs

Entries covered: bash heredoc into the home inbox worked where R write is blocked; Rscript via bash with an empty scratch variable failed; grep tool glob argument needs a JSON array; second webfetch summary cannot show source verbatim; entry claimed a usage comment omitted an argument that was already shown. Outcome proposed: no-change, reject, reject, add-note, reject.
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | the home-inbox bash route is already described in `work-copy.md`; the scratch variable and glob quirks are tool or environment behaviour with no skill claim; `triage-checks.md` demands reading upstream source but not how to label a summarised fetch; the ledger entry fields already ask for the exact error text, so the "quote the failing call" suggestion is covered |

Facts: the fetch tool returns a model summary for long pages, so a claim from it is not a source read. One sentence replacing wording in the research item on upstream claims. The rest has no target file or repeats text already present.

## Open research items

| # | Item | Status |
|---|---|---|
| 1 | Test the new `ledger_check` default and messages on the synthetic ledgers | after approval |
| 2 | Test `parked_recheck(show = "flagged")` on the real parked set | after approval |

## Log

- 2026-12-12: read the 17 entries, `triage-checks.md`, `rework.md`, `archive-checklist.md`, `ledger_check.R`, `parked_recheck`, `patch_gate`; reproduced the ledger_check symptoms; wrote rounds V to Y.

## Round 2026-12-12 Z: outcome of the approved edits

Tier: A. Approved: all rows, the rework inventory and the deferrals. Applied: `ledger_check()` (optional `issues`, level-2 hint, offending line quoted; tested on the three synthetic ledgers and on the two real ledgers of this day); `parked_recheck(show = "flagged")` and a `patch_gate()` message with the rework count (both run; the flagged-only branch is untested because only one entry is parked); `triage-checks.md` parked section reworked into a decision table (net size 11 bytes smaller), ledger_check call form, a summary-read label; `rework.md` and `archive-checklist.md` patched (net +51 and +86 bytes, within the file-size budget, none is a SKILL.md). Deferrals of the gate flag on `rework.md`, `archive-checklist.md`, `ledger_check.R`, `lessons_analysis.R` and `churn.R`: small edits in files reworked four days earlier, none contradicting itself. A tool-call quirk worth noting: backslash sequences in a shell heredoc written through the bash tool lost a backslash and broke an R regex; the edit tool kept them intact (the same advice as in the method file).
