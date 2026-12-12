# Lessons triage 2026-12-12 (fifth subset run: group J, github-skill-maintenance entries) research ledger

Generic wording only (public repo). Created 2026-12-12. Continues `lessons-triage-2026-12-12d-ledger.md`.
Subset run: no watermark move, no archiving. Group J = the 4 actionable `github-skill-maintenance` entries.
Not in scope and left for later: 7 `skill-feedback-triage` entries from a later session of the same day (process and environment notes), and groups K and L.

## Round 2026-12-12 Z: lint messages, lint coverage and the version-bump step

Entries covered: glued table rows not flagged; size threshold unit unclear; no step to read a companion package's release notes; "Contents:" sentence not accepted as a table of contents. Outcome proposed: already-present, fix, fix, reject.
Tier: B (target flagged by the patch gate: both `lint_skills.R` and `SKILL.md` return `rework-or-defer`, one earlier deferral each).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | read `lint_skills.R` lines 282-283 and 310-326: the size check uses `n_bytes / 1000` and prints "%.1f KB", so 12,034 bytes prints "12.0 KB" while the cut is `> 12000` bytes (reproduced by reading; matches the entry). The `reference-toc` check requires a `#` contents heading or an anchor-link list in the first 25 lines. The glued-row check (`||` in a table line outside code spans) exists |
| Upstream (NEWS, docs, issues) | not applicable | own script; the Agent Skills spec states no size limit unit for this soft budget |
| CRAN or Bioconductor | not applicable | |
| OpenAlex | not applicable | |
| Skill text read | done | `SKILL.md` step 3 (version claims) compares claimed versions to latest only; the only mention of release notes is in `references/pitfalls.md` (a fetched docs page is weak evidence of absence; use release notes). The kpms skill and the project `AGENTS.md` already carry a kpms-specific rule to read the companion library's notes; no generic text |
| Cause behind the symptom | done | the glued-row report predates the fix recorded in `HISTORY.md` the same day (extension to `||` rows). The size message prints a rounded decimal KB although the cut is in bytes, so the reader cannot compare it with `wc -c`. Step 3 treats a skill as relying on one package; skills that wrap a package built on a companion library have no prompt to read that library's notes |

### Sources

| Source | Status | Facts |
|---|---|---|
| `github-skill-maintenance/scripts/lint_skills.R` | read | lines above |
| `github-skill-maintenance/SKILL.md`, `references/pitfalls.md` | read | step 3 text; no companion-notes line |
| `HISTORY.md` (lint extension entry) | read | `||` check added and tested on a synthetic file the day of the report |
| `skill-feedback-triage` patch gate output | run | `lint_skills.R`: 13 edits, one deferral (2026-11-27), "one 3-line guard in a healthy script; no overlap"; `SKILL.md`: 22 edits, one deferral; `pitfalls.md`: 3 edits, two deferrals (last 2026-12-08). All `rework-or-defer` / `rework-first`. Two reworks already logged today |
| the four entries | read | one project each, mostly `unsure` |

### Facts supported / claims with no source

Supported: the byte cut (`> 12000`, decimal not 12 KiB); the `||` check exists; "Contents:" is deliberately excluded by the message text; step 3 lacks the companion-notes step. Not retested here: the `||` check on a fresh synthetic file (the earlier entry records a test). Claims with no source: that other skills beyond kpms would benefit from the generic step (one report).

### Proposal

- Glued table rows (531): already-present. The `||` check was added after the report.
- Size unit (537): fix, rung 1. Print the bytes: "SKILL.md is 12,034 bytes; above the 12,000-byte soft budget" and the same for the 16,000 limit. Two format strings in `lint_skills.R`. Broader option: also state the unit in `SKILL.md` where the thresholds are named; not needed once the message is exact.
- Companion notes (540): fix, rung 1. One sentence in `SKILL.md` step 3: when a skill's package sits on a companion library, read that library's release notes too. Broader option: a script that lists release-note URLs per package; not taken: one report, no list of companions to maintain.
- "Contents:" sentence (554): reject. The message already says a plain sentence does not count, so the check works as designed; the two files it flags can get a `## Contents` list when they are next reworked. Broader option: accept the sentence in the regex; not taken because a heading or anchor list is what the guidance asks for and the check is info only.
- Patch gate: both targets return `rework-first` after an earlier deferral. A rework of a healthy 21 KB script for a two-string message change is not proportionate; deferring again is the user's explicit choice, to be recorded with `rework_defer()` only if approved.
