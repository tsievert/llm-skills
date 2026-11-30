# Lessons triage 2026-11-30 research ledger

Generic wording only (public repo). Created 2026-11-30. Entry numbers are valid for this run only; entries are identified by skill and title.

## Section index

1. Requirements
2. Round 2026-11-30: one row per issue
3. Patch gate and target scan
4. Open research items
5. Log

## 1. Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Approved the provisional table as proposed (12 issues); run target scan, patch gate and ledger rows before editing | 2026-11-30 |

## 2. Round 2026-11-30: one row per issue

All rows are entry-only evidence (cluster or version facts cannot be reproduced locally); each has the target skill text read or grepped. "Unverified, source: reporting session" applies to every cluster fact.

| # | Issue | Skill text check | Reproduction / upstream | Outcome | Fix rung and placement |
|---|---|---|---|---|---|
| 1 | Group or fileset quota, grace period, errno 122; footprint x concurrency; per-task `Start`/`Elapsed` from `sacct` (also issue 6) | Only a one-line "ask for the quota command" exists in `capacity-benchmark.md`; `sacct` line lists `Elapsed` but not `Start` | not possible (cluster); Spectrum Scale quota commands per reporting session | fix | rung 2: new short reference `hpc-resource-allocation/references/quota-and-disk.md` plus one pointer line in SKILL.md |
| 2 | EML scores are set-dependent; rescore all seeds in one run | `keypoint-moseq-workflow.md` names EML only as a step; no caveat | not reproduced; entry 139 gives mechanism from reading the function | fix | rung 1: merge into the existing multi-seed step in `keypoint-moseq-workflow.md` |
| 3 | Resume from truncated checkpoint, subset reruns, config precedence, backup check | no text; one project | not possible | park | none |
| 4 | `nvidia-smi -f` background sampler, GPU node needed | already in `hpc-gpu-jobs/SKILL.md` (stdout redirect and "test in a short GPU job") | n/a | already-present (102, 348, 349) | none |
| 5 | `du -s` with `--max-depth`; `timeout` and `2>&1` | the `du` rule exists in `hpc-cluster-docs/SKILL.md` | n/a | already-present (150); add-note deferred for 142, 147, 347 (needs-info wording belongs to triage-method, over size budget) | none this run |
| 6 | merged into issue 1 | | | merged | |
| 7 | Scheduler `eta_min` / `lr_list` become strings after a list rewrite | no text on `eta_min`; scheduler paragraph read | cluster rerun pending, cast verified in the reporting session's unit test | fix, with caveat | rung 1: merge into the scheduler paragraph of `pytorch-config-tuning.md` |
| 8 | Benchmark review: load trigger, rulings, export schema | description already has the benchmark export trigger since 2026-11-14 and `prompt_signals` covers it; entry 225 (2026-11-28) is a recurrence | cause unknown (entry has a manual session label) | 225 park (recurrence, cause unexplained); 228, 232, 236 park (one project, low generality) | none |
| 9 | `prune_paf_graph` TypeError; huge allocation at PAF prediction | not covered | upstream check not done | 229 needs-info (check upstream issues via `upstream-bug-report`); 230 park | none |
| 10 | merge single/multi-animal H5, `auto_track`, scorer name | not covered | needs installed version | park (207, 208, 223) | none |
| 11 | `job-opportunity-watch` pipeline helpers | `.tsv_read` in `jw_core.R` uses unqualified `read_tsv` and `cols`; `jw_load()` does not source the file that attaches `readr` | reproduced by reading: error is the expected result when `readr` is not attached | 262 fix (rung 3: qualify calls in the script); 252, 253, 263 park (s4 schema already allows NA deadline; helper design needs a decision); 251, 258, 259 park; 260 park; 257 reject (user-specific) | script |
| 12 | Triage skill | `dispositions_record()` stops on NA; the checklist already says to subset | reproduced by reading the function | 353 fix (rung 3: skip rows with NA outcome); 345 held (SKILL.md over budget and rework deferred twice: user's choice); 344, 350, 354 park; 351 reject | script |
| - | 234 R cannot write outside the project | already a standing repo note | n/a | reject | none |

## 3. Patch gate and target scan

`patch_gate()` over SKILL.md files returned `rework-or-defer` for hpc-resource-allocation, job-opportunity-watch, keypoint-moseq, hpc-gpu-jobs and deeplabcut-hpc, driven by commit counts in the window. This run edits only references or scripts in those skills (plus one pointer line in `hpc-resource-allocation/SKILL.md`), so no SKILL.md gets a patch except that pointer. `skill-feedback-triage/SKILL.md` has two earlier deferrals; this run does not edit it. Rework of `keypoint-moseq` and `deeplabcut-hpc` remains the user's call.

## 4. Open research items

| # | Item | Status |
|---|---|---|
| 1 | Why 225 recurred despite the trigger text | open |
| 2 | Upstream issue check for the `prune_paf_graph` TypeError | open |
| 3 | `triage-method.md` guidance for needs-info commands on a login node | open (file over budget) |

## 5. Log

- 2026-11-30: read 46 actionable entries, grouped into 12 issues, grep and read checks per issue, patch gate run.

## 6. Follow-up round 2026-11-30: issue 11 entry on non-ok job-watch sources (user asked to investigate, no evidence threshold)

| Check | Status | Finding |
|---|---|---|
| Reproduction | done (curl, `jw_find_replacement()`) | Both 404 links 301-redirect to new-site paths that also 404, with the query cleaned of `%2520` too, so double encoding is not the cause; the sites were restructured. Real listings: `/en/vacancies` (one site) and `/en/about-uib/career-at-uib/vacancies` (other); both answer 200. |
| Ladder variants | read `pf_url_variants()` | Only language, www, https, trailing-slash variants; a moved path cannot be fixed by them. Suggestion (a) `%25` decode and (b) root-path fallback are not supported by the evidence. |
| `jw_find_replacement()` | done | Returns the correct hub page first for both (work page, career page) but not the listing one click deeper; step 3 probes only the root and first path segment. |
| Others in the entry | read | 403 bot challenge and search-engine rows behave as designed; `ok_js_suspect` rows have anchors or hints. |

Outcome: entry 260 stays `park` in the ledger for now; proposed `fix` (rung 3, code): after scoring, probe the top hub candidate and add its job-like anchors; flag search-engine links with session tokens. Pending user approval.

Implemented 2026-11-30: `jw_find_replacement()` gained a hub-follow step (raw-HTML links of the top 3 same-host hub candidates, scheme-insensitive host match, short paths first, listing-word bonus that also applies when a sitemap listed the URL first). Retest on both moved links: each listing page now ranks first with HTTP 200. Bugs found on the way: scheme mismatch (http root vs https links), probe anchor list dropping menu links, dedup keeping the sitemap row so the hub bonus was lost. Entry 260 re-recorded as `fix`. Not done: search-engine session-token flag (suggestion d), non-ok source listing in summary.md (c); both remain open. Tested on two sites only.

Follow-up 2026-11-30 (suggestions c and d of the same entry): `jw_search_session_token()` (jw_links.R; only `sca_esv`, `sxsrf`, `sca_upv`, `iflsig`, because `ved`/`ei` appear on nearly every Google URL and the existing fixtures treat tracking parameters as noise) and `jw_sources_attention()` (jw_report.R) listing blocked, http_error, error and token-carrying search links in `summary.md` under "Needing a decision". First version appended a note flag to every URL with `sxsrf`; it broke an existing test, which showed the fixture URLs carry such tokens, so the flag moved from the note to the summary. Tests: new cases in test_json.R and test_stages.R; all four test files pass offline. Not tested: a full s6 run writing summary.md.
