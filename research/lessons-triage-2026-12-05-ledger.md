# Lessons triage 2026-12-05 (subset A, D, E, F, I, K of a 61-entry provisional table)

## Requirements

| # | Decision | Date |
|---|---|---|
| 1 | Large inbox: provisional table first; user chose issues A, D, F, E, I, K for the full gates; the rest stay untouched in the inbox | 2026-12-05 |

## Issues (keyed by L$key: file, skill, title; numbers shift)

| Issue | Content | Entries (titles) |
|---|---|---|
| A | DLC robust_nframes and empty tracklets | robust_nframes fails on clips with decoder warnings (292); robust_nframes=True crashes (294); Tracklets are empty on clips without animals (295); known-bug entry candidate (322); warning text varies (326); ffmpeg null-muxer dts noise (319, upstream-bug-report) |
| D | edit tool turns LF scripts into CRLF | edit tool turned an LF script into CRLF again (248) |
| E | scratch venv or fixtures lost between turns | 171, 250, 293 |
| F | afterok vs partial failure, resume | partial chain failure, no resume (253); afterok cancelled whole finish array (291); afterany plus per-task skip (296) |
| I | upstream-bug-report: form templates and filing | bug template is a form (311); filing form issue via gh as markdown (314); user edits before filing (315); close the loop after filing (317); gh cannot fill form fields (329); filed issue deviated from template (332); draft named the wrong function (310) |
| K | triage process | work-copy rm -rf blocked (526); hand-off block blocked as a whole (527); pattern gate leaves no allowed edit (528); hand-off by letter and number only (530) |

## Research rows

| Issue | Check | Result |
|---|---|---|
| A reproduction | Read `VideoReader.get_n_frames` on DLC `main` (raw GitHub, 2026-12-05) | `subprocess.check_output(..., stderr=subprocess.STDOUT)` then `int(output)`: any ffprobe stderr text (`-v error` still prints decoder errors) raises ValueError. Source read, not run |
| A upstream | GitHub issue search "robust_nframes" in DeepLabCut/DeepLabCut | Issue 3633 "get_n_frames(robust=True) raises ValueError when ffprobe prints a decoder warning", open, created 2026-12-04, author is the user, no comments, no linked PR |
| A upstream (tracklets) | search "Tracklets are empty" | PR 3602 "Skip tracklet stitching when no tracks can be produced" merged 2026-12-02 into `dev`, label 3.0.4; adds `EmptyTrackletsError` (ValueError subclass; before: OSError), `stitch_tracklets` skips such videos, auto-tracking skipped with a warning when a video has no assemblies. PR 3504 closed, superseded by 3602. 3.0.4 release not confirmed (PR 3630 dev to main open) |
| A skill text | grep deeplabcut-hpc and upstream-bug-report for robust_nframes, tracklet | no hit. pitfall-details.md sections 4,5,7,8,12,13; SKILL.md row 9 is analyze_videos caching |
| D reproduction | Wrote an LF .sh in the scratch dir, one `edit` call adding a line, checked with `file` and `grep -cU` | after edit: CRLF on all 5 lines; a new file made with `write` stayed LF. Reproduced outside the repo |
| D skill text | normalise-eol-hook.sh (2026-12-02) read | hook registered globally on write\|edit but acts only on paths containing `llm-skills/`, so it does not protect cluster scripts in other projects. Entry 248 (2026-11-26) predates the hook, so it is not proof the hook failed |
| E skill text | user memory (temporary Python environments) read | says keep the venv in scratch and delete when done; says nothing on the path changing between turns or `PA_SCRATCH_DIR` empty. Three entries, three sessions, two skills |
| F skill text | chaining-and-orchestrators.md read (12.7 KB, 173 lines) | line 59 says one failed array task makes afterok cancel everything downstream, but no alternative; resume section covers start index only, not resubmitting failed array indices; Evidence section (about 1.3 KB) is low value |
| F upstream | Slurm `sbatch --dependency` docs (afterok, afterany, afternotok) | not re-fetched this turn: standard documented semantics; afterany releases dependents on any end state. Not tested on a scheduler |
| I upstream | gh manual `gh issue create`; cli/cli issue search | `--template` is documented as a starting body text name; manual does not mention YAML issue forms; cli/cli issue 5865 "Support for issue forms" is open. So entry 329's suggestion (`--web --template` keeps the form) is not supported: `--web` opens the browser, but form support is not claimed. The web route that works is the repository's issues/new page with `?template=<file>.yml` (not re-verified here) |
| I skill text | upstream-bug-report SKILL.md (5.7 KB) and issue-draft.md read | step 7 offers `--body-file` without caveat; step 6 says fill the template but not form-field mapping, exact labels, or where an AI disclosure goes; no post-filing step; no function-name check |
| K skill text | work-copy.md, archive-checklist.md read | the first command is still `rm -rf` on the old work folder; a blocked-rm fallback is documented in prose. Today's run (work copy rm -rf) was not blocked. 526 matches earlier reports (376, 417 per the 2026-12-02 ledger): the text fallback did not remove the cause |
| K skill text | grep hand-off in skill-feedback-triage | no rule on hand-off content; user memory has the FIRST ACTION layout, not the titles-not-numbers rule |
| Patch gate | `patch_gate()` run on 10 paths | patch: pitfall-details.md, windows-line-endings.md, normalise-eol-hook.sh, upstream-bug-report SKILL.md and issue-draft.md. rework-or-defer: chaining-and-orchestrators.md (12.7 KB, 3 edits), deeplabcut-hpc SKILL.md (3 edits, reworked 2026-11-23), work-copy.md (6 edits), archive-checklist.md (7 edits), triage-method.md (16 edits, 14.4 KB, deferred once) |

## Outcomes and edits (2026-12-05)

| Issue | Outcome | Edits |
|---|---|---|
| A | fix (292, 294, 295, 319, 322, 326) | deeplabcut-hpc/references/pitfall-details.md section 14; SKILL.md row 9 clause (9.8 to 9.9 KB); deferral recorded |
| D | fix (248) | scripts/normalise-eol-hook.sh (.sh, .sbatch, .slurm in any project); windows-line-endings.md sentence. Hook tested: CRLF .sh stripped, .py outside repo untouched |
| E | fix (171, 250, 293), user memory | `~/.posit/assistant/AGENTS.md` bullet on a changing scratch path |
| F | fix, rework (253, 291, 296) | chaining-and-orchestrators.md rewritten, 13.0 to 11.9 KB. Rule inventory: pattern, 2 failure modes, related weaknesses, 19 gate bullets, template, commas, keep-script, judging-use: all kept or merged; resume section merged with partial failure; Evidence section dropped (pyantz issues 13 and 50, read as search snippets only: failed job exiting 0 released afterok dependents; missing --kill-on-invalid-dep left dependents pending) |
| I | fix (310, 311, 314, 315, 317, 329, 332) | upstream-bug-report SKILL.md (5.7 to 6.4 KB), references/issue-draft.md form-templates section |
| K | fix (526, 527, 530), park (528) | work-copy.md rewritten with mv instead of rm -rf; archive-checklist.md two lines; deferrals recorded |

Checks: lint_skills on the four skills (info only: description length, 2 provenance phrases already in triage SKILL.md), agentskills validate valid for all four. Not run: check_versions, check_skill_links (no Related-skills change).

## Second subset (B, C, G, H, J, L, M), same day

| Issue | Check | Outcome |
|---|---|---|
| B | DLC `main` apis/videos.py read: `analyze_videos` has no `track_method`; tracking via `auto_track`, `ctd_tracking`, `n_tracks`, `animal_names`, `identity_only` (280, 284 verified). 286, 288, 300 from entries only (unverified, stated as such). 299: pandas 3 stack semantics, entry had a synthetic test. 281 and 268 already in pitfall-details 13 and pytorch-config-tuning | add-note 280, 284, 286, 288, 299; already-present 268, 281; park 300 |
| C | benchmark-interpretation.md read: field map, default section and in-training mAP caveat exist | add-note 272, 274, 276 merged into existing sentences; 277 already-present (extended with top-down) |
| G | 290: user memory already forbids placeholders (rule exists, recurrence not proven); 532 resolved by today's chaining rework | park 165, 290, 298; already-present 532 |
| H | kpms workflow file 26 KB, deferred; 173 general but would add bulk | park 166, 172, 173 (173: rework of the workflow file first) |
| J | `gh api graphql` discussions totalCount query run (0 for DLC); forum search.json untested | add-note 304, 306, 307, 308, 325; already-present 305; 328 park; 319 covered earlier |
| L | query-refinement wildcard bullet merged with predat*; r-workflow write-tool sentence | add-note 536, 539; park 537 (decode claim not reproduced) |
| M | 164 already in quota-and-disk.md; 323, 327, 331, 531 user-specific or harmless | already-present 164; reject 323, 327, 331, 531 |

Checks: lint_skills (info only), agentskills validate valid for deeplabcut-hpc, upstream-bug-report, openalex. Deferrals recorded for pitfall-details.md and the kpms workflow. Not archived, no watermark.
