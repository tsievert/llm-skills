# Patch gate: verdicts and allowed actions

## Contents

When the gate runs, what the `action` column means, one decision table, deferral records, limits.

## When it runs

After outcomes are chosen and before the table, list one path per proposed edit and run
`patch_gate(paths, reworks_this_run = <reworks already proposed in this run>)` (`scripts/churn.R`).
The `verdict` is `rework-or-defer` when the file has 3 or more substantive edits (commits changing 4 or more
lines) since its last rework (or in the window if never reworked), when this run edits it twice, or when this
run edits 4 or more files in the same skill and the file has at least one substantive edit. One-line fixes do
not count as churn. Counts include all commits, not only triage ones: read them as a prompt to look, then judge.

## Decision table (the `action` column)

| `action` | State | What to do |
|---|---|---|
| `patch` | low churn, single change | make the fix; a one-line fix on a healthy target is the right answer |
| `rework-or-defer` | flagged, no earlier deferral | propose a `rework` (scope it with `usage_churn_files(skill)`) or defer with a one-sentence reason shown in the table; a trivial note in a file with no contradiction or overlap is a valid reason ("cheap note, one report" is not, if the file contradicts itself) |
| `rework-first` | flagged, earlier deferral still counts | propose the rework; deferring again is the user's explicit choice, and approving a table row that says `defer` is that choice |
| `limit-reached` | needs a rework but this run already has the limit | place the fix in a file that is not flagged; otherwise park the entry with the finding recorded in the ledger, or ask the user to lift the limit; list the rework as the first item of the next run; a file deferred repeatedly is scheduled as its own rework task before the next run |

A deferral older than a logged rework of the same file no longer counts. Several `add-note` outcomes on one
skill in one run are one topic: ask whether a restructure of that reference would absorb them.

Standard reason for a flag that comes only from the width rule (4 or more files in one skill): "small edits in a
recently reworked file, no contradiction or overlap". Several files of one skill with only this flag get one
table line giving that reason; approving the table is the explicit choice for all of them.

## Records

- Record each deferral with `rework_defer(target, reason)` at archive time, and only for files the table marked
  `defer`; there is no undo function, so a mistaken row means editing the tsv.
- An approved rework gets its `rework-log.tsv` row in its own commit (see `rework.md`).

## Limits

At most one or two reworks per triage run (`reworks_this_run` and `rework_limit` in `patch_gate()`): a rework
costs far more than a patch. Choose by churn and recurrence; the user decides which.
