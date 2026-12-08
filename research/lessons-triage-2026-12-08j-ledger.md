# Lessons triage 2026-12-08 j (9 actionable entries)

Generic wording only (public repo). Created 2026-12-08. Eight entries on `skill-feedback-triage`, one on `github-skill-maintenance`, all from one earlier triage session.

## Section index

1. Requirements
2. Round: per-issue research
3. Open research items
4. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Research rows before the triage table (gate 1) | 2026-12-08 |

## 2. Round: per-issue research

Tier: A for each issue (one-report, small text notes in reference files); `patch_gate()` on `triage-checks.md` and `archive-checklist.md` gives `patch` for both. The skill was reworked earlier today (rework-log), churn table rank 1 with 23 commits since; nothing in these issues needs a restructure.

| Issue (entries by title) | Check | Status | Finding | Outcome |
|---|---|---|---|---|
| git log with format string through `system2` failed | grep `references/` for git history guidance | done | `triage-method.md` and `rework.md` name `git log` commands but not how to run them; bash is the path used elsewhere | fix (one sentence in `triage-method.md`) |
| archive keep list leaves almost whole inbox in place | read `archive-checklist.md` | done | Checklist already says that a keep list keeping every file is expected, not an error | already-present |
| `lint_skills` output long for a bounded change | read `github-skill-maintenance/SKILL.md` line 26 and `lint_skills()` signature | done | `lint_skills(skills = "<name>")` exists and is documented | already-present |
| `parked_recheck(all_skills = TRUE)` timed out | read `triage-checks.md` "Re-checking parked entries" | done | Text mentions `all_skills = TRUE` without the cost; not re-run (needs a large parked set) | fix (merge into recheck paragraph) |
| `likely_stale` fired for most of a large backlog; subagent route | same section | done | No text on the large-backlog route (subagent per skill group, report table each) | fix (same paragraph) |
| subagent verdicts "FIXED (partly)" need a human check | same section | done | Merged with the previous row: one sentence that partly-covered rows are not closed without reading the cited text | fix (same paragraph) |
| `git status` noise makes "commit everything" ambiguous | `git status --short`, `git diff --stat --ignore-cr-at-eol`, `.gitattributes` | done | 32 changed paths now; `core.autocrlf=true` and `.gitattributes` sets `eol=lf` only for listed types; the warnings concern LICENSE, `.Rproj` and similar. Checklist already says the warnings are harmless and gives the `--ignore-cr-at-eol` diff. Renormalising changes the user's git setup on one machine only | park (one report, low confidence) |
| git index lock when commit ran beside an R lint | read `archive-checklist.md` last items | done | No text on ordering commit versus repo-touching R calls | fix (merge with next row) |
| `fix_eol()` normalised files after commit was prepared | same | done | The checklist does not put `fix_eol()` and lint before `git add` | fix (one sentence in the commit item) |

## 3. Open research items

- Whether `core.autocrlf` noise recurs across machines (park row above).

## 4. Log

- 2026-12-08: research rows written before the table; `patch_gate()` verdict `patch` on both target files.
