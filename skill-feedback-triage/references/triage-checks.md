# Triage checks: research, reproduction, upstream, re-checks

## Contents

Research checklist, new-skill suggestions, reproducing, upstream checks, an entry with no matching
load, measuring the loop, parked entries (expiry, screen, recheck only, resolve one). The decision rules (evidence thresholds, target scan,
patch gate, fix ladder, where a change goes) are in [triage-method.md](triage-method.md).

## Research (required per issue before the table)

Every issue needs a finished research row in the ledger (`research/<skill-or-topic>-ledger.md`; start from
`assets/research-ledger-template.md`), shown as the table's "research" column (tier and result). Research
comes first and the outcome follows from it: `park` or `needs-info` is valid only with a recorded finding
(what was checked, what it showed), never "pending". `ledger_check()` (`scripts/ledger_check.R`) stops when a
section is missing, says pending, or lacks a tier or a tier B check. Call `ledger_check(ledger)` (checks every `## ... Round` section) or `ledger_check(ledger, c("heading text"))`; run it again after any round added later.

- **Tier A (every issue):** items 5 and 6 below, one cheap reproduction when the entry names a failing script,
  link or URL, and the recurrence check from the target scan.
- **Tier B (full checklist, items 1 to 6):** an issue that recurs after an earlier fix, lands on fix-ladder rung 3
  or higher, targets a file flagged by `usage_churn_table()` or `patch_gate()`, or has 2 or more reports.
  Items 3 and 4 may be marked not applicable with a reason.

A row records, each with a status (done, not applicable with a reason, not possible with a reason):

1. Reproduction on a small synthetic example, or why not (needs data, cluster, GPU).
2. Upstream: package NEWS or docs, issue tracker, for any claim about a package's behaviour.
3. CRAN or Bioconductor: a package that removes the problem.
4. OpenAlex, for a claim about a scientific method (user standing rule); read the source, not the title.
5. The named skill's own text read (not only grepped), including references.
6. The cause behind the symptom: why the skill or assistant allowed it, and what design would stop the whole
   class (see the fix ladder in `triage-method.md`), not only this instance.

A compact one-table ledger is allowed when most items are not applicable; write each row as its check is done, not in one batch afterwards. An upstream claim must be found and read before it goes into a skill; one not found is recorded as "not found" and kept out. A fetched page summary counts only as "summary-read", not source read.

Split what the sources support from claims with no source; only the supported part can become a fix.
Research is recorded in the same turn it is done, not summarised afterwards.

## New-skill suggestions

Nothing to reproduce. Check overlap with existing territory (`github-skill-maintenance/references/skill-boundaries.md`),
whether a second independent report backs it, and whether the scope fits one skill `description`.

## Reproducing

Use a small synthetic example in the scratch directory, with the package versions named in
the entry (`environment` in the front matter lists R, OS and packages). If installed
versions differ, say so: a bug may exist only in a newer or older version, which is a
version caveat in the skill, not a rewrite. Do not install from GitHub or R-universe
without asking. CRAN and Bioconductor installs are allowed.

## Upstream checks

- Package NEWS and reference pages (`utils::news()`, pkgdown sites, CRAN "NEWS").
- GitHub issues: the search API works keyless
  (`https://api.github.com/search/issues?q=<terms>+repo:<owner>/<repo>`), `gh` may not be on
  PATH. Read the issue; a title match is not evidence. Add `&per_page=5` or a narrower query, because a long
  response is truncated and the hit count then looks smaller than it is. Quoted phrases and code search
  return nothing keyless (code search needs authentication): use unquoted keywords with `in:body`, then read the
  source file and its commit list.
- The skill's own references and prior Log entries in `AGENTS.md`, which record what was
  already verified.
- OpenAlex only for literature questions (user standing rule).

## An entry with no matching load

A skill named in an inbox entry can show 0 loads in `usage.tsv` since the watermark. This is not
necessarily a gap: the skill may have been loaded before the watermark cutoff, the entry may be
manually written (`session` ending in a non-hash suffix such as `manual`) rather than captured live,
or the usage log may not cover that machine or session. Check the
entry's own `date`/`session` against the watermark and against `usage.tsv` directly before
treating it as evidence that capture is unreliable; only a load recorded *after* the watermark
with no entry (or vice versa, within the same session) is a real mismatch worth reporting.

## Measuring the loop itself

From `usage.tsv` and the inbox: loads per skill, sessions with at least one repo skill,
sessions with an entry, entries per session. If many sessions loaded skills but no entry
exists, either nothing went wrong or the reminder fails; test by looking at
`state/*.reminded` flags (reminder fired) against inbox files (reminder followed). A
persistent gap means the turn limit or wording needs changing (see
`../skill-lessons/references/hook-setup.md`).

## Parked entries

A park lasts 45 days from the first `park` date in the ledger (gate 5). Pick the row that matches the request:

| Situation | Steps | What is recorded |
|---|---|---|
| Due entries (`parked_age(L, D)` adds `age_days` and `due`) | List them first. Per entry: grep and read the target for a later fix, check for a newer entry (`lesson_dupes`), then choose `already-present`, `fix`/`add-note` (a recurrence appeared) or `reject` ("expired: no second report in N days"). Name the rejected count in the table summary. | final outcome via `dispositions_add` |
| Screen (`parked_recheck(L)`) | Scores each entry's distinctive words against the named skill's files; `all_skills = TRUE, flag_share = 0.6` also searches neighbours (slow: raise the tool timeout above 100 entries). With more than 15 parked it prints only `likely_stale` rows (`show = "all"` for everything). A screen, not a verdict: `likely_stale` over-fires after a review that wrote new text, so grep two or three distinctive terms and read the target section before `already-present`. | nothing yet |
| Recheck only (no triage run) | Fresh work copy, then dump the parked entries to `tmp-examples/`. For a large backlog give one subagent per skill group the entries and the skill text and ask for a verdict table (fixed, stale, open); a "fixed (partly)" row is not closed without reading the cited text. | verdicts in a ledger table; a recheck with no closure changes no dispositions (`dispositions_add(..., "park")` only refreshes rows). Record outcomes only after the user approves |
| Resolve one parked entry | Research round in the ledger, run `ledger_check()`, make the edit, `dispositions_add` with the final outcome, copy the ledger back (`work-copy.md`). | final outcome |
| Backlog at first use | Resolve the oldest 20 per run and say how many remain. | as above |

A later recurrence arrives as a new entry and is judged on its own, with the rejected one as context.
