# Lessons triage 2026-12-12 (seventh subset run: group L singles and later-session triage entries) research ledger

Generic wording only (public repo). Created 2026-12-12. Continues `lessons-triage-2026-12-12f-ledger.md`.
Subset run: no watermark move, no archiving. Group L = 5 single entries (`hpc-cluster-docs`, `skill-lessons`, `mixed-models-glmm`, 2 x `deeplabcut-hpc`) plus 8 `skill-feedback-triage` entries written later the same day. Entry 109 (kpms location-aware memory) stays needs-info from round X.

## Round 2026-12-12 AB: single-entry skills (job result check, reminders, marginal inference, DLC auto_track and merged outputs)

Entries covered: how to check a finished job; assistant cannot schedule reminders; skill steers to mixed models while the project used a marginal fit with whole-animal bootstrap; merging single-animal and multi-animal outputs; auto_track versus raw detections. Outcome proposed: already-present, add-note, reject, park, fix.
Tier: B for the DLC entries (upstream behaviour claims); A for the others.

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | cluster and DLC runs needed; the DLC claim was checked against source text instead |
| Upstream: DLC | done | `deeplabcut/compat.py` on main, `analyze_videos` docstring: `auto_track` True (default) does tracking and stitching and produces the final h5, as in single-animal projects; False needs `convert_detections2tracklets` then `stitch_tracklets` afterwards; `auto_track`, `identity_only`, `calibrate`, `n_tracks`, `animal_names` apply to multi-animal projects only. The entry's claims about pickle names, `_el`/`_bx` suffixes and arbitrary individual slots are not in that text: not found, kept out. Issue search for a merge recipe: no relevant issue found |
| CRAN or Bioconductor | not applicable | |
| OpenAlex | not applicable | no method claim; the marginal-GAM-with-bootstrap entry is a project choice |
| Skill text read | done | `hpc-job-scripts/references/logs-and-output.md` "Inspecting jobs" block already has squeue, sacct State and ExitCode, and tail of the log; `hpc-resource-allocation` has the post-run measure block. `deeplabcut-hpc` `pitfall-details.md` item 14 already covers `track_method`, `auto_track` empty-tracklets failure and the borrowed-scorer `create_labeled_video` failure (reported, not verified); no text states what `auto_track` does. `mixed-models-glmm` and the kpms statistics reference have no bootstrap or marginal-inference text |
| Cause behind the symptom | done | check recipe exists, so the entry came from not finding it: the block is not labelled as the "after a job ends" check. The reminder wish is a tool limit. DLC: the skill lists failures of `auto_track` but never says what it is |

### Sources

| Source | Status | Facts |
|---|---|---|
| github.com/DeepLabCut/DeepLabCut `deeplabcut/compat.py` (main) | read | docstring as above |
| DLC issue search (merge single and multi animal h5) | search | no matching issue found |
| `hpc-job-scripts/references/logs-and-output.md`, `hpc-resource-allocation/SKILL.md` | read | block present |
| `deeplabcut-hpc/references/pitfall-details.md` item 14 | read | related text present |

### Facts supported / claims with no source

Supported: the `auto_track` semantics in the docstring above. No source: the merged-H5 layout for unique bodyparts under an individual "single", `_el`/`_bx` file suffixes, and what each mode guarantees for identity (read from main, not the installed version).

### Proposal

- Job result check (hpc-cluster-docs): already-present (the block exists in `logs-and-output.md`).
- Reminders (skill-lessons): add-note, rung 1: one clause in the "Inspecting jobs" section that the assistant cannot remind, so the user runs the block later. Broader option: a reminder hook; not taken because the assistant cannot act outside a turn.
- Marginal inference (mixed-models-glmm): reject. One report, `likely-user-specific`; keep out of skill edits unless a second project shows it.
- Merge layout: park with this finding (one report, unverified layout, partly covered by the borrowed-scorer bullet); resolves by the 45-day rule.
- `auto_track` modes: fix, rung 1, one bullet in `deeplabcut-hpc/references/docs-and-environment.md` (patch verdict) with the docstring facts and "not verified: output file names". Broader option: a table of both modes in `pitfall-details.md`; not taken, that file has two earlier deferrals and the unverified table cells would be guesses.

## Round 2026-12-12 AC: triage process notes (ledger writes, memory-edit fixes, tool limits, patch gate wording)

Entries covered: a long heredoc lost its tail; recurrence check cannot see fixes made in user memory; webfetch returned page text; the assistant cannot register a hook in its own settings file; an edit with a multi-line old string failed; backslashes lost in a heredoc; sync audit could not read settings from the R session; patch gate flagged files by width only. Outcome proposed: 2 fix (one merged), 1 fix, 1 fix, 2 reject, 2 already-present.
Tier: B (target `triage-method.md` is flagged by the gate; the heredoc topic recurs; one entry is a failed rule).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not applicable | tool and environment behaviour already seen in this conversation: a heredoc written script keeps its backslashes only with the write or edit tool |
| Upstream | not applicable | no package claim |
| CRAN or Bioconductor | not applicable | |
| OpenAlex | not applicable | |
| Skill text read | done | `triage-method.md` "Normalise line endings" says to apply backslash or long multi-line fix text with the edit tool, not `sed` or an R string, but not a bash heredoc; `github-skill-maintenance/references/pitfalls.md` rows 59-60 already warn about heredocs with backslashes and long Markdown. The recurrence bullet says to use `git log -S` and never names memory-file fixes. `patch-gate.md` has no standard reason for a width-only flag. `github-skill-maintenance` step 4 already says to source the script and to ask the user for settings when R cannot read them |
| Cause behind the symptom | done | heredoc entries: the warning sits in another skill's file while the triage skill's own steps (ledger and script writing) do not name it. Memory fix: `git log -S` is the only recurrence probe named. Hook registration: no sentence says the row needs the user |

### Sources

| Source | Status | Facts |
|---|---|---|
| `skill-feedback-triage/references/triage-method.md`, `patch-gate.md` | read | as above |
| `github-skill-maintenance/references/pitfalls.md`, `SKILL.md` step 4 | read | heredoc and settings text present |
| the eight entries | read | seven are `unsure` or tool behaviour |

### Facts supported / claims with no source

Supported by this conversation's own tool results (heredoc losing backslashes, ledger tail, settings file not editable by the assistant). Webfetch behaviour and the multi-line edit failure are tool quirks with no fix in a skill.

### Proposal

- Heredoc tail and backslashes (two entries): one fix, rung 2 (placement in the steps the triage uses): in `triage-method.md`, write ledgers and scripts with the write or edit tool, not a bash heredoc, then check the heading list. Broader option: a script that writes a ledger skeleton; not taken, the write tool is enough.
- Memory-edit fix recurrence: fix, rung 1: one clause in the recurrence bullet: a fix recorded as a memory edit is checked from the memory file and its modification time, and a memory-rule failure points to a hook (rung 3) rather than more text.
- Hook registration: fix, rung 1: one clause in `triage-method.md`: a hook row in the table says up front that the user must paste the settings entry, since the assistant cannot edit its own settings file.
- Patch gate wording: fix, rung 1: one line in `patch-gate.md` giving the standard reason for a width-only flag (small edits in a recently reworked file, no contradiction), so a deferral is one line.
- Webfetch text and edit-string failure: reject (tool behaviour; no skill text can change it).
- Backslash heredoc and sync audit: the backslash entry is covered by the merged fix; the sync audit is already-present in `github-skill-maintenance` step 4.
- Patch gate: `triage-method.md` is flagged `rework-or-defer` with no earlier deferral; defer with "three one-clause additions, file 10 KB, no contradiction".
