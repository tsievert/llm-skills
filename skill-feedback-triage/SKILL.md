---
name: skill-feedback-triage
description: 'Reads the lessons-learned inbox written by the skill-lessons skill (generic entries from real projects), groups and deduplicates them per skill, reproduces and researches each issue, and proposes fixes to the skills in the llm-skills repo. Use when the user asks to process or triage the lessons inbox, or to review or harvest lessons or feedback from skill use, to improve skills from real-world problems, to see which skills are actually used, or to check whether the lessons hook and inbox work. Runs in the llm-skills working directory, never edits skills without approval.'
---

# Triage lessons from real use into skill fixes

Runs in the llm-skills repo (the working directory). Input: the inbox and usage log written
by the `skill-lessons` skill and the repo-root hook script `lessons-hook.sh`. Output: a triage table, then
approved edits to skills. The working rules in `AGENTS.md` apply (online docs lookup, CRAN check, install permissions).

## Inputs

| What | Where | Note |
|---|---|---|
| Lesson files | `~/.posit/lessons/inbox/*.md` (also on other machines: collect them into one folder) | one file per session, named `<project>_<timestamp>_<session8>.md` |
| Usage log | `~/.posit/lessons/usage.tsv` | `time, session, project, skill`, hook-written, append-only; a watermark line in `AGENTS.md` marks what earlier runs counted |
| Format | the `skill-lessons` skill | headings `## <skill>: <title>` then `- field: value` |

Copy the inbox, usage log and dispositions into the git-ignored `.posit/assistant/lessons-work` with bash
(the R session cannot read the home folder), check the file counts match, and delete the copy once the run is
archived: [references/work-copy.md](references/work-copy.md). A leftover copy re-triages archived files.

Files from other machines go into the same `inbox` copy (names do not collide).

**Conversation exports.** Read the lesson files first; use an export only to verify a claim ([recipe](references/conversation-exports.md)).

## Gates (the table is not shown without these; five)

1. **Research done before the table.** Every issue has a finished ledger row (tier A or B plus result, never
   "pending") under `research/`; tier B for recurrences, rung 3+, churned targets or 2+ reports
   ([triage-checks.md](references/triage-checks.md)). `park` or `needs-info` needs a recorded finding.
2. **Placement.** A fix carries no provenance ("reported once", dates), a one-project finding goes to a
   `references/` file, and a small fix replaces or merges with existing text. This keeps routine fixes small; it
   does not limit a `rework` (gate 4).
3. **Size.** Compare the target SKILL.md size before and after; above about 12 KB, move something out in the
   same change. Details: [references/triage-method.md](references/triage-method.md).
4. **Cause, not symptom.** Before the table, run the target scan (step 3) and place each fix on the fix ladder
   (text, structure, enforcement, remove the cause), stating why a higher rung was or was not chosen. A repeat
   report of something already fixed is a failed fix, never `already-present`. The patch gate (step 4) decides patch or `rework`.
5. **Parked entries expire.** `park` is a wait of at most 45 days, not a shelf. Every `due` entry from
   `parked_age()` gets a final outcome in the table (fix, add-note, already-present, or `reject` as expired);
   no re-parking. Rules: [triage-checks.md](references/triage-checks.md).

## Workflow

1. **Read and validate.**
   ```r
   source("skill-feedback-triage/scripts/read_lessons.R")
   L <- read_lessons(".posit/assistant/lessons-work/inbox", repo = getwd())
   W <- triage_watermark()   # NULL on the first run, else the cutoff of the last run
   U <- read_usage(".posit/assistant/lessons-work/usage.tsv", since = W)
   D <- dispositions_read(".posit/assistant/lessons-work/dispositions.tsv")
   L <- lesson_status(L, D)   # adds `status`: new / parked / needs-info / closed
   status_summary(L)       # triage "new (actionable)"; note-only: no-change; others are context
   A <- actionable(L)      # the entries to decide (new or needs-info, no use-case/worked-well)
   lesson_print(A, from = 1)  # 12 entries per call; repeat with from = 13, 25, ...
   lesson_problems(L)      # malformed entries, unknown skill folders (skips closed and built-in-skill entries)
   lesson_overview(L, U)   # per skill: loads, sessions, projects, entries by type
   lesson_dupes(A)         # candidate duplicates among actionable entries (heuristic, check by reading)
   ```
   Put the load statements in one `executeCode` block (each statement echoes "(no output)") and print in separate calls, with `options(width = 200)` set first. Give `L` a numbered key (`L$n <- seq_len(nrow(L))`) before `actionable()`; print at most about 35 rows per call. Above about 20 actionable
   entries use the large-inbox rule in [references/triage-method.md](references/triage-method.md). Report coverage first
   (skills never loaded; loaded often with no entries). Fix or
   report malformed entries rather than dropping them; `closed` entries stay out of the table. Every run, run
   `parked_recheck(L)` before the table (`likely_stale` flag: [references/triage-checks.md](references/triage-checks.md));
   then `L <- parked_age(L, D)`: every `due` entry (parked 45+ days) is resolved in this run (gate 5).
2. **Group.** Merge duplicates into one issue and count independent projects and sessions
   per issue. Keep `generality: likely-user-specific` entries out of skill edits unless a
   second project shows the same thing. Read later entries of the same session for a resolution that
   supersedes an earlier unresolved one (outcome `reject`, reason superseded).
3. **Scan the targets, then treat every entry as a hypothesis.** For each target file run `target_scan(L, D)` (`read_lessons.R`) as in
   [references/triage-method.md](references/triage-method.md) (recent edits, other entries naming it, recurring
   closures) and read the whole file. Every run also show the top five of `usage_churn_table()`
   (`scripts/churn.R`, ranked by commits since the last rework in `references/rework-log.tsv`).
   Treat every entry as a hypothesis: run the tiered research (`triage-checks.md`) per issue, record it in the
   ledger ([template](assets/research-ledger-template.md)) and pass `ledger_check()` (`scripts/ledger_check.R`). Reproduce a `bug` or `missing-guidance` entry
   naming a failing script, link or URL with one cheap test before parking or rejecting it. Grep the named skill and `HISTORY.md` for the entry's
   key terms, then read the target section: an already-applied `suggested-change` is `already-present`; an entry
   about a built-in skill with no folder here (for example `quarto-authoring`) is `reject`.
   `new-skill-suggestion` entries have nothing to reproduce: check overlap and scope (`triage-checks.md`).
4. **Decide per issue.** Outcomes: `fix` (skill text, script or reference changes),
   `add-note` (caveat or "verified on" line), `needs-info` (ask the user to rerun a
   command and paste the output), `reject` (user-specific, or the skill was right), `park`
   (one low-confidence report; stays in the inbox up to 45 days, see gate 5),
   `new-skill` (`create-skill`, after the user approves in step 5), or
   `rework` (restructure a section, file or mechanism in its own change: [references/rework.md](references/rework.md)).
   Thresholds: `triage-method.md`.
   **Patch gate (before the table, required).** Decide placement first (SKILL.md or `references/`), then run
   `patch_gate(<one path per file to be edited>)` (`scripts/churn.R`; call the churn helpers on their own with the code
   tool's `timeout` raised to about 120000 ms). Each `rework-or-defer` row needs a `rework` proposal in the table (use
   `usage_churn_files(skill)` to scope it) or a stated reason to defer (`rework_defer()` at archive time). A
   target deferred before gets the `rework` first; deferring again is the user's explicit choice (`patch-gate.md`).
5. **Show the triage table and ask.** One row per issue, not per entry, listing its entry numbers
   (`L$n`) so the outcome column can be built from them. Columns: issue, entries, skills, reports
   (projects), research (tier, result), proposed outcome and change, fix-ladder rung,
   alternative considered (one broader option and why not), patch-gate verdict, target file and
   size after the change. Wait for the user's choice
   before editing any skill. If the run is postponed, save the proposed outcomes
   keyed by `L$key` (file, skill, title), not by entry number, and leave dispositions and the watermark untouched.
6. **Edit, then verify.** After approval, change the skills under the placement and size gates (for a `new-skill` outcome, load
   `create-skill` and build the new skill folder, including the standing sections this repo
   requires: subagent-delegation note where it fits, "Related skills", "Explain the
   reasoning", "Capture lessons"), then load and follow `github-skill-maintenance`
   (`lint_skills()`, `uvx --from skills-ref agentskills validate <dir>` (bare `skills-ref` is not on PATH) , `check_versions()` when versions are named,
   `check_skill_clashes()` and `check_skill_links()` for a new skill), run any changed
   script or snippet, and state what was and was not tested. Do not call anything ready
   while errors remain.
7. **Archive.** Work through [references/archive-checklist.md](references/archive-checklist.md) in order (keep list,
   `mv` to `processed/`, one disposition per entry, watermark, ledger copy-back, delete the work folder,
   `HISTORY.md` entry). No archiving or watermark before the user has seen the table.

## Usage and maintenance review (no triage)

When the user asks which skills are used or edited most, or whether skills are bloated, do not archive,
move the watermark or write dispositions. Follow [references/usage-review.md](references/usage-review.md).

## What the data can and cannot say

Entries are written by an assistant that may misjudge what generalises, and a quiet inbox
does not mean a skill works: uncaptured corrections and silent errors leave no trace. The usage log is the reliable part. With few
projects, one report is an anecdote; say so rather than generalising.

## Privacy

If an entry still contains identifiers, paths or data values, do not copy it into skills,
`AGENTS.md`, commits or search queries; reword it and tell the user.

## Related skills

- `skill-lessons`: writes the inbox this skill reads. The entry format, privacy rules and the
  new-skill-suggestion convention live there, not here.
- `agents-md-maintenance`: one source of new-skill-suggestion entries triaged here — when it
  finds a procedure that has outgrown a project's memory file, it logs the suggestion via
  skill-lessons instead of building the skill itself.
- `github-skill-maintenance`: the step after a fix or new-skill outcome is approved — lints,
  tests and verifies the edited or newly built skill before it's called ready.

## Capture lessons (self-improvement rule)

Load the `skill-lessons` skill and append a generic, anonymised entry (no project data, IDs or paths) as soon as something unanticipated happens: an error or warning, advice or code that failed, a user correction, a version or API mismatch, missing guidance, or a recommendation that held up (`worked-well`). Also write one `use-case` entry per session. When unsure, record it with `generality: unsure`. Entries are hypotheses for `skill-feedback-triage`.

Specific to this skill: also record a failing workflow step, a misbehaving script, or a user correction of the triage process itself.

## Explain the reasoning (teaching rule)

The aim is to teach the user long-term, not to replace their own thinking. When using this skill, say briefly why each issue got its outcome (what evidence counted, why one report was parked, why a fix was or was not proposed), what could not be checked, and which decisions are the user's (accepting a change, treating a pattern as a skill problem or a data problem). Keep each explanation to a sentence or two and point to a reference for depth.
