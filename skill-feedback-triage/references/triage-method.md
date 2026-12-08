# Triage method

## Contents

Decision rules: evidence thresholds, target scan, large inbox, patch gate, where a change goes (size and
provenance gates), classifying the cause and the fix ladder. Research, reproduction, upstream checks and
re-checks: [triage-checks.md](triage-checks.md). Restructuring a section or file (`rework`): [rework.md](rework.md).

## Evidence thresholds (starting point, adjust with experience)

| Situation | Outcome |
|---|---|
| Reproduced on synthetic data, or error text clearly names a skill claim as wrong | `fix`, even from one report |
| Same issue in 2 or more projects, not reproduced | `fix` or `add-note`; say "not reproduced" only if it changes how the reader should act |
| One report, `generality: general`, `confidence` medium or higher, change is a cheap additive note (a bullet or sentence, no behaviour change) | `add-note`, placed in a `references/` file (see "Where a change goes") |
| One report, `confidence: low`, `generality: unsure`, or the change alters behaviour or adds bulk | `park` (but a `bug` or `missing-guidance` entry naming a failing script, link or URL is reproduced first: one cheap live test, not code reading) |
| `generality: likely-user-specific` and no second report | `reject` or `park` |
| Needs a cluster, GPU or the user's data to check | `needs-info`: give the exact command and ask for the pasted output |
| `use-case` | not a defect: count per skill, list friction notes, compare with `usage.tsv` and `reminders.tsv` to judge whether capture triggers reliably (loads vs. reminders vs. entries) |
| `worked-well` | note in the skill's "tested" statement only if it adds real-data evidence |

There is one user (multiple users are not planned), so every report comes from the same
person's habits. "Independent" therefore means different project folders and sessions of
that user, not different people; two files from the same project count once. Because a
second reporter will never exist, a one-report gate alone would stall most guidance gaps:
weigh the cost and generality of the change (see the cheap-note row) instead of waiting
for repetition.

## Target scan (required before the table)

Issues are grouped by cause, but fixes land in files, and a file that keeps getting small patches is the real
problem. `target_scan(L, D)` lists per skill: edits in the last 60 days, the busiest file and its edit count,
files with 3 or more edits, entries by status, and new entries that look like a repeat of an entry the ledger
already closed. Then read each target file whole (not only the section named in the entry) and note how many
patches from earlier runs it carries (`git log -p -- <file>`). Results go in the ledger and the table.

- **Recurrence.** A new entry that repeats an issue closed earlier as `fix`, `add-note` or `already-present`
  is evidence that the earlier fix failed, so it is not `already-present`. Find why it failed (text not seen,
  wrong place, rule too weak, no enforcement) and move up the fix ladder. The title match is a screen: read
  both entries. Record the outcome as `fix`. An entry filed on the day of the fix is a failed fix only if its
  session started after the fix commit (`git log -S"<phrase>"` gives the time); otherwise the session saw the old text. If the fix is still uncommitted (`git status`), compare the entry file time with the edited file's modification time instead.
- **Same failure class on several sites** (several entries, different sites or inputs): propose a code-level
  fix keyed by failure class (a ladder in the script) before any per-site documentation note.
- **Rework trigger.** Propose `rework` when a target file has 3 or more edits in the window and at least 2 entries
  point at it, when a recurrence exists, or when the same topic needs a third bullet. At most one or two reworks
  per run, picked by churn; the user decides which.

## Large inbox (more than about 20 actionable entries)

The target scan, research and patch gate per issue do not fit in one turn. Group the entries into issues and show
a **ranking, not a decision**: one row per issue with reports, recurrence, target churn and a proposed tier, no
outcomes. Let the user pick a subset (the `AskUser` tool suits this); run the full research (tier B where it applies),
`ledger_check()` and the gates for those issues, show their **final table and get approval before any edit** (a
patch-gate result alone is not the table), and leave the rest untouched in the inbox (no dispositions, no watermark)
for a later run. Key the ranking rows by `L$key` (file, skill, title). `parked_recheck`, `target_scan` and
`patch_gate` run only for the chosen subset.

## Patch gate (required before the table)

The target scan shows pressure; the patch gate forces a decision. After outcomes are chosen, list one path per
proposed edit and run `patch_gate()` (`scripts/churn.R`). A row is `rework-or-defer` when the file has 3 or more
substantive edits (commits changing 4 or more lines of it) since its last rework (or in the window if never
reworked), when this run edits it twice, or when this run edits 4 or more files in the same skill and the file has at least one substantive edit. One-line
fixes do not count as churn. Thresholds count all commits, not only triage ones: read them as a prompt to
look, then judge.

- For each such row choose: propose a `rework` (scope it with `usage_churn_files(skill)`), or defer with a
  one-sentence reason shown in the table. "Cheap note, one report" is a reason only if the file is not also
  contradictory or overlapping; read the file to say so.
- A deferral is recorded with `rework_defer(target, reason)` at archive time. A target with an earlier deferral
  shows `deferred_n` above 0: propose the rework first; deferring again is the user's explicit choice, and the
  user approving a table row that says `defer` is that choice. A deferral older than a logged rework of the
  same file no longer counts.
- `patch` rows (low churn, single change) go ahead as small fixes. A one-line fix is the right answer when the
  target is healthy; the gate only prevents it from being the default regardless of the target's state.
- Several `add-note` outcomes on one skill in one run are one topic: ask whether a restructure of that reference
  would absorb them.

## Where a change goes (size and provenance gates)

- **Replace or merge, never append.** Find the existing sentence or bullet on the topic and rewrite it. A new
  bullet is allowed only when nothing in the file covers the topic.
- **These rules keep routine fixes small; they do not forbid a `rework`.** A rework may change more than one line
  and may restructure, as long as net size does not grow and its own gate in [rework.md](rework.md) is met.
- **One-project findings go to a `references/` file** (or are parked). SKILL.md gets a fix only when the issue
  was reproduced or seen in two or more projects, and then at most one line plus a pointer.
- **No provenance in skill text.** Phrases such as "reported once", "two sessions", "one project", dates and
  entry stories belong in the ledger or `HISTORY.md`. The skill states the rule, not who found it.
- **Size budget.** Before and after editing a SKILL.md, compare `file.size()`; above about 12 KB new detail
  goes to a reference by default, and `lint_skills()` warns above 16 KB. A fix that grows a SKILL.md past
  the budget moves something else out in the same change. A file already over 12 KB must shrink by at least
  what the change adds; if it is still over after one round of moving text out, propose a `rework` of that file
  instead of trimming again.
- **Ledger timing.** Ledger rows are written in the same turn as the research, before the table; the table never
  shows "pending". A real reproduction goes in its own row.
- **Malformed entry files.** Correct the `type` (or other field) in the work copy and in the original under
  `~/.posit/lessons/inbox/` with bash, before archiving, so the archived file is valid; state it in the table.
- **Normalise line endings before linting.** After edit-tool or `sed` changes, run `fix_eol()` (from
  `github-skill-maintenance/scripts/lint_skills.R`) and then `lint_skills()`. When an entry's fix text contains
  backslash sequences (such as `\r` or an R lambda `\(`) or is a long multi-line replacement, apply it with the edit
  tool, not `sed` or an R string, and grep that each edit applied before linting (`grep -cU $'\r'` for CRLF).
- **Shared boilerplate has one canonical text** (the "Capture lessons" and "Explain the reasoning" sections);
  change it by script across all skills in one commit, never by editing one copy.
- **First-hand observations.** A version-specific or cluster-only fact that cannot be reproduced locally gets a
  research row "unverified, source: reporting session" plus the skill-text check; it can support an `add-note` in
  a `references/` file but not a SKILL.md change.
- **User memory outcome.** A one-user formatting preference, or environment guidance that recurs across sessions,
  is proposed for the user's memory file (`~/.posit/assistant/AGENTS.md`) instead of a skill edit; record the
  entry as `fix` once written there. Read the current memory text first: if later entries show an existing rule
  failing, propose replacing it, not adding a second one.

## Classifying the cause and the fix ladder

| Cause | Typical fix |
|---|---|
| Skill claim wrong or outdated | correct the text, add "verified with <version>" |
| Skill silent on a real case | short section or reference file; if the topic already has two bullets, restructure instead |
| Skill right, assistant did not follow it | next rung up the ladder (below), not louder wording |
| Package changed | version caveat, re-test snippets, update `check_versions()` claims |
| Environment (Windows paths, permissions, cluster) | add an environment note, keep generic |
| Data problem, not a skill problem | reject, tell the user why |

**Fix ladder.** Pick the lowest rung that removes the cause, and say in the table why a higher rung was or was
not chosen (an unreproduced one-project finding usually stays on rung 1 or 2).

1. **Text:** a correct sentence in the right place.
2. **Structure:** move the rule earlier, merge duplicates, turn prose into a checklist, decision table or
   template, split a file by topic.
3. **Enforcement:** a `lint_skills()` check, a script, a template, a hook, so the rule no longer depends on the
   assistant remembering it. Preferred for anything reported again after a text fix.
4. **Remove the cause:** delete the step, change the default, merge or retire the skill.

Keep each fix in the right file: SKILL.md stays short, detail goes to `references/`. Do not add a lesson's
story, only the rule it supports. For every table row also name one broader option (a higher rung or a
`rework`) and why it was not proposed (cost, evidence, risk); if the honest answer is "no good reason", propose it.
