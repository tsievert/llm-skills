# Triage checks: research, reproduction, upstream, re-checks

## Contents

Research checklist (per issue), new-skill suggestions, reproducing, upstream checks, an entry with no matching
load, measuring the loop, re-checking parked entries. The decision rules (evidence thresholds, target scan,
patch gate, fix ladder, where a change goes) are in [triage-method.md](triage-method.md).

## Research (required per issue before the table)

Every issue needs a finished research row in the ledger (`research/<skill-or-topic>-ledger.md`; start from
`assets/research-ledger-template.md`), shown as the table's "research" column (tier and result). Research
comes first and the outcome follows from it: `park` or `needs-info` is valid only with a recorded finding
(what was checked, what it showed), never "pending". `ledger_check()` (`scripts/ledger_check.R`) stops when a
row is missing, says pending, or lacks a tier or a tier B check.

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

A compact one-table ledger is allowed when most items are not applicable; write each row as its check is done, not in one batch afterwards. An upstream claim in an entry must be found and read before it goes into a skill; one not found is recorded as "not found" and kept out.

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
necessarily a gap: the skill may have been loaded before the watermark cutoff (loads are
append-only and never double-counted after a watermark is set), the entry may be a manually
written one (`session` ending in a non-hash suffix such as `manual` or a free label) rather than
one captured live, or the usage log may simply not cover that machine or session. Check the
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

## Re-checking parked entries

**Expiry (gate 5).** A park lasts 45 days from the first `park` date in the ledger. `parked_age(L, D)` adds
`age_days` and `due`; list the due entries first, since they must leave the parked state this run. Per due entry:
grep and read the target for a later fix; look for a newer entry of the same thing (`lesson_dupes`); then choose
`already-present`, `fix`/`add-note` (if a recurrence appeared), or `reject` with the reason "expired: no second
report in N days". Mention the rejected count in the table summary so the user can overturn it. A large backlog
at first use: resolve the oldest 20 per run and say how many remain, instead of skipping the gate. If a
recurrence comes later it arrives as a new entry and is judged on its own, with the rejected one as context.

Parked entries go stale: later edits often cover them (one run: about a third of 20 were already
present). `parked_recheck(L)` scores each entry's distinctive words against the named skill's files;
add `all_skills = TRUE, flag_share = 0.6` to also search neighbouring skills. It is a screen, not a
verdict; the `matched` column lists the terms found in the best file, so read it before grepping. `likely_stale` over-fires right after a review that wrote new reference text, and is often a false positive for broad topics (one run: 6 of 7 flagged, guidance
absent for most), so grep two or three distinctive terms first, then read the target section. Give a
confirmed one `already-present` (or `add-note`/`fix` under the thresholds in `triage-method.md`) or keep it parked.
Grep misses paraphrased guidance, so read the section for every proposed fix.
`all_skills = TRUE` is slow on a large parked set (over 100 entries exceeded the 120 s tool timeout): raise the timeout.
For a backlog that large `likely_stale` flags most entries and cannot rank them; dump the parked entries to
`tmp-examples/`, give one subagent per skill group the entries and the skill text, and ask for a verdict table
(fixed, stale, open). A subagent's "fixed (partly)" row is not closed without reading the cited text.
