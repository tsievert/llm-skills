# Archive checklist (step 7)

Contents: which variant, full run steps, subset steps, steps all variants share.

The user has seen the triage table first: no archiving, dispositions or watermark before that. Work in the real
inbox (not the copy).

## Which variant

| Situation | Dispositions | Watermark | Files |
|---|---|---|---|
| Full run (every actionable entry decided) | one per entry (`dispositions_record`) | `triage_watermark_set(max(U$time))` | move to `processed/` per the keep list |
| Subset run (large inbox: only the chosen issues decided) | `dispositions_add(sel, sel$outcome, ...)` for the decided entries only; untouched entries stay `new` | leave it: moving it would drop the usage counts of untouched entries | keep all files; the work folder stays until the remaining entries are done |
| Last subset (it closes every actionable entry) | as a subset run | treat as a full run | treat as a full run |
| Partial close-out (a few entries closed, for example parked ones) | `dispositions_add()` for the closed entries | leave it | keep all files; leave the work folder for the next step and say so |

A subset run or partial close-out still does the shared steps below that apply (ledger copy-back, deferrals,
`HISTORY.md`).

## Full run, in order

- [ ] Build the keep list from the triage table: every file that contains a `park` row of this run **and** every file with a parked-status entry from earlier runs (`unique(L$file[L$status == "parked"])`). Do not build it from memory.
- [ ] Move all other processed files with bash `mv ... inbox/processed/` in one command (the R session cannot write to the home folder), naming files directly (strip CRLF with `tr -d '\r'`), before deleting the work folder. A file that mixes resolved and parked entries stays in the inbox whole until every entry in it has a disposition other than `park`. If that keeps every file, nothing moves; that is expected, not an error.
- [ ] Key outcomes by entry number (`L$n`), never by row position of a re-filtered table, and build them on the same `L` that was printed. Build one outcome column on the entry table (one value per row) and check that every row got exactly one value (`table(L$outcome, useNA = "ifany")`, and no entry number in two outcome lists) before recording.
- [ ] Record a disposition for **every** entry of this run (`NA` is allowed only for `closed` and earlier `parked` rows, which `dispositions_record()` leaves untouched), including use-case entries and entries in files you archive, so mixed files stay quiet next time. One call: `dispositions_record(L, L$outcome, ".posit/assistant/lessons-work/dispositions.tsv")`; it stops before writing if any outcome is missing or disallowed and after writing if any key is absent from the ledger (a hand-written loop once recorded 2 of 50). Do the watermark only after it succeeds. `park` and `needs-info` keep an entry open. Allowed values: `fix`, `add-note`, `already-present`, `reject`, `no-change`, `new-skill`, `park`, `needs-info`; use-case entries get `no-change` (`use-case` is not a value and errors).
- [ ] Record the watermark with `triage_watermark_set(max(U$time))` before deleting the work folder (skip if `U` is empty; if the folder is gone, take the last timestamp from the real `usage.tsv`). Never truncate or edit `usage.tsv`.

## Subset run, in order

- [ ] Build the outcome vector keyed by `L$n` for the decided entries only, subset `L` to those rows, and call `dispositions_add(sel, sel$outcome, ".posit/assistant/lessons-work/dispositions.tsv")`; its message gives added versus updated counts (a key already in the ledger is replaced).

## All variants

- [ ] Copy the ledger back with bash (command in `work-copy.md`). The ledger is never committed or truncated. Check dispositions with `dispositions_read()`, not `read.delim`.
- [ ] Full run only: move the work folder to the scratch directory in its own last command, as in `work-copy.md`.
- [ ] Record each deferred rework from the patch gate with `rework_defer(target, reason)` (`scripts/churn.R`); an approved rework gets its `rework-log.tsv` row in its own commit instead.
- [ ] A hand-off note to another conversation lists issues by title (letters and entry numbers shift between runs), with the commands first.
- [ ] Add a generic-wording Log entry to `HISTORY.md` (counts, outcomes, what was not verified). Run `fix_eol()` and `lint_skills()` before `git add`, and do not batch the commit with R calls that touch the repo (an index lock failed one commit); chain cleanup after the commit with `&&`. Never `git checkout` or revert unrelated modified files (blocked, and it cancels the whole chain); keep `HISTORY.md` and ledger appends in their own commands. Commit skill edits by file name, never lesson files (`git diff --stat --ignore-cr-at-eol` separates real edits from line-ending noise; after `fix_eol()` run `git update-index --refresh`; if many files still show as modified, run `git add --renormalize .` once, commit it separately); the `AGENTS.md` watermark line (full run) and the `HISTORY.md` entry go in the same commit.
