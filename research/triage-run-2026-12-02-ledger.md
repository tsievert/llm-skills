# Triage run 2026-12-02 (issues B, K, M; provisional table for the rest)

Subset chosen by the user from a 53-entry actionable inbox. Other issues (A, C-J, L, N, O) stay provisional: no research row, outcomes capped at park/needs-info.

## Requirements

| # | Requirement | Date |
|---|---|---|
| R1 | Triage B (kpms merge), K (CRLF edit failures), M (triage workflow) first: research, patch gate, final table | 2026-12-02 |

## Sources

| Source | Status | Finding |
|---|---|---|
| https://keypoint-moseq.readthedocs.io/en/latest/advanced.html | read | `generate_syllable_mapping(results, [[1,3],[4,5]])` and `apply_syllable_mapping`; merged results saved with `save_hdf5` to a new file; docs do NOT say how merged IDs are renumbered, nor mention `label_syllables` or `latent_state` |
| https://keypoint-moseq.readthedocs.io/en/latest/FAQs.html | read | FAQ says similar syllables can be treated as one and points to the merging section |
| https://assistant.posit.co/docs/features/hooks/ | read | PostToolUse fires after write/edit (matcher `write\|edit`), payload has `tool_input`, `tool_response`; cannot rewrite tool output, but a hook may run a command (e.g. `sed`) on the file; fail-open; hooks run sequentially; hooks are additive |
| CRAN | not applicable | no package concerns merging kpms syllables or line endings in the assistant's edit tool |
| OpenAlex | not applicable | no method claim |

## Research rows per issue

| Issue | Entries | Reproduction | Upstream | Skill text read | Cause |
|---|---|---|---|---|---|
| B kpms merge | 144, 150, 152 | not possible (needs kpms and results; no GPU needed but not installed) | functions exist (docs above); renumbering is undocumented upstream | SKILL.md has no claim about merging (no "merge" match); the only mention is one line under "Advanced options" in the workflow reference, so the assistant's "no merge function" statement was its own, from not reaching the reference. Step 6 of SKILL.md (Analyse) never mentions merging | the topic is reachable only via a bullet at the end of a 25 KB reference |
| K CRLF | 375, 389, 398, 404 | partly reproduced: git status shows many files modified; `git ls-files --eol -m` shows these 31 are i/lf w/lf (not CRLF now), so the symptom is transient; prototype hook below tested on synthetic CRLF files | hooks docs above allow a PostToolUse command hook | github-skill-maintenance SKILL.md and pitfalls.md already say "check before each edit, normalise with sed"; 4 further entries (two skills) show the text does not hold | the rule depends on the assistant remembering a check; failed fix, so the next rung is enforcement |
| M triage workflow | 362, 363, 366, 367, 368, 369, 371, 379 | 368 reproduced by reading: archive-checklist item 10 (only new/needs-info rows) contradicts item 11 (every entry, one call); 362 reproduced by this run (53 entries); 367 reproduced by this run (the patch gate input was one path per proposed edit, which requires placement first) | not applicable | SKILL.md (12.0 KB, 31 edits, 2 earlier deferrals), triage-method.md (13.8 KB), archive-checklist.md read whole | gates assume a small inbox; steps 3-5 mix decision order (placement vs patch gate) |

## Facts from local tests (hook prototype, scratch dir)

- Prototype `eol-hook-proto.sh` (PostToolUse, tools write|edit): reads `tool_input.file_path` from stdin JSON with sed, converts backslashes to `/`, acts only on `*llm-skills/*` files with extension md, R, sh, py, tsv, yml, yaml, runs `sed -i 's/\r$//'`, exits 0 always.
- Synthetic test: CRLF file converted to LF for forward-slash, single-backslash and double-backslash (JSON-escaped) path forms; a CRLF file outside an `llm-skills` path was left alone.
- NOT tested: the real edit-tool payload (field name `file_path` assumed from the tool's parameter name); a real session with the hook configured.

## Open research items

- Verify the real `tool_input` field name by logging one real payload after the hook is registered.
- Confirm in a kpms install that merged IDs are renumbered (entry 150's claim comes from the reporting session's source reading).

## Log

- 2026-12-02: work copy made (33 files), 53 actionable entries, provisional table shown; user chose B, K, M. Read triage-method.md, archive-checklist.md, github-skill-maintenance pitfalls, kpms SKILL.md/workflow; fetched hooks docs and kpms docs; ran target_scan and patch_gate; prototype hook tested.

## Hook status (K)

- Continuation session (2026-12-02): see "Continuation" section at the end for the live EOL check.

- Registered `write|edit` PostToolUse group in the global settings file (backup of the old file in the session scratch dir only). First live check: two edits made right after registering left the edited files CRLF, so the hook did not fire. Likely cause: the edit tool passes a relative `file_path`, and the first script version required `llm-skills/` in the path. Fixed by resolving a relative path against payload `cwd` (documented payload field); tested on synthetic relative and absolute paths. Still open: whether this conversation had the new settings loaded, and the real payload shape.
- Edits made (K): new `scripts/normalise-eol-hook.sh`; CRLF bullet in `github-skill-maintenance/SKILL.md` replaced (10.9 KB to 11.1 KB, under 12 KB); two lines of `references/pitfalls.md` rewritten.

## Rework inventory (shown to the user before editing, rework.md step 5)

### keypoint-moseq/SKILL.md (13.5 KB, 12 edits, never reworked)

Design problem: SKILL.md repeats detail that references already hold (rules 5, 7-10, version list, Files descriptions), so the one thing missing (a merge pointer at the analysis step) has no room and the 12 KB budget is already broken.

| Block | Decision |
|---|---|
| Scope paragraph | keep, trim |
| "changes fast" paragraph (release list, breaking changes) | move the list to workflow reference "Version changes" (table exists), keep "do not rely on memory, check version and docs" |
| Where this skill runs | keep (standing rule) |
| Workflow 1-7 | keep; step 6 gets a merge pointer; its long cross-skill sentence shortened to a pointer |
| Species and frame-rate checks, What runs where | keep |
| Rules 1-4, 6, 11, 12 | keep |
| Rules 5, 7-10 | shorten to one line plus pointer; the single-seed scan sentence moves to the workflow reference kappa section |
| Files list | merge to shorter descriptions |
| Watch for bug candidates, Not verified | shorten, keep the pointers |
| Related skills, Explain, Capture | keep (standing sections) |

Reference side: workflow reference line on merging replaced by a "Merging syllables" bullet (functions, save to a new file, regenerate movies in separate folders, renumbering not documented upstream so check IDs after merging, name syllables after merging, review real-video movies first).

### skill-feedback-triage/SKILL.md steps 3-5 (11.7 KB, 31 edits, 2 deferrals)

Design problem: the gates assume a small inbox and the patch gate comes before placement is decided, so it is run on paths that are not the real edit targets.

| Block | Decision |
|---|---|
| Gates 1-4 | keep; gate 4 trimmed where step 4 repeats it |
| Step 1 | keep; add the large-inbox rule (more than about 20 actionable entries: grouped provisional table capped at park/needs-info, user picks a subset, gates run per subset) |
| Step 3 | keep; detail sentence on reproducing moves to triage-method |
| Step 4 | reorder: choose placement first, then patch_gate on the exact files; churn helpers called with a raised tool timeout |
| Step 5 | keep columns |
| triage-method threshold row for park | extend: a bug or missing-guidance entry naming a failing link, URL or script is reproduced before it can be parked |
| archive-checklist items 10 and 11 | merge into one item |
| Parked: 363, 369, 379 | low confidence or belongs to another skill |

## Edits made and verification (2026-12-02)

| Change | File | Size |
|---|---|---|
| B: merge pointer (workflow step 6), merge bullet with renumbering caveat, single-seed note moved to the kappa section, rules 7-10 and Files list shortened, Methods wording (kappa and seed chosen separately) added | keypoint-moseq/SKILL.md, references/keypoint-moseq-workflow.md | 13783 to 12196 bytes (soft budget 12 KB; info only) |
| K: hook script, settings registration, CRLF bullets shortened | scripts/normalise-eol-hook.sh, github-skill-maintenance/SKILL.md, references/pitfalls.md | 10901 to 10937 bytes |
| M: large-inbox rule, placement before patch gate, raised tool timeout, link/URL/script reproduction in the park threshold, archive items 10 and 11 merged | skill-feedback-triage/SKILL.md, references/triage-method.md, references/archive-checklist.md | 12008 to 11997 bytes |

Verification: lint_skills() on the three skills (one error fixed: a path to a repo-root script; remaining info: kpms 12.2 KB, two pre-existing provenance phrases, a pre-existing missing TOC in downstream-analysis.md); `uvx --from skills-ref agentskills validate` valid for all three. Not run: check_skill_links() (no Related-skills change), check_versions() (no new version claims), a live test of the merge recipe against an installed kpms.

Dispositions recorded in the work copy and copied back: fix 150, 375, 389, 398, 404, 362, 366, 367, 368, 371; park 144, 152, 363, 369, 379. Run not archived (no watermark, no move to processed/): other issues remain open. Rework-log rows for kpms/SKILL.md and skill-feedback-triage/SKILL.md are due after the commit.

## Continuation (2026-12-02, second conversation): checks and OpenAlex issues G, H, I, J

### Pre-flight checks

| Check | Result |
|---|---|
| EOL hook fires live | Yes. A CRLF test file in `tmp-examples/` (bytes verified with `od -c`; `grep -c` on Windows hides CR, do not use it for this) was edited with the edit tool and came back LF. Not logged: the raw payload (it works, so the `file_path` and `cwd` handling is adequate). Closes the open item under "Hook status (K)". |
| kpms merge renumbering | Still unverified: kpms is not installed (no scratch venv). The workflow reference already says "unverified". Left as is. |

### Grouping used for the OpenAlex entries (the original G-J letters were not in the ledger, so this is a re-derivation)

| Issue | Content | Entries (by title) |
|---|---|---|
| G | API behaviour facts | 382 created_date 403, 385 future publication_date, 392 duplicate filter keys, 393 wildcards need `.exact`, 383 URL encoding |
| H | Query-refinement guidance | 391 repository exclusion vs preprint servers, 400 bare abbreviations, 401 journal-quality lists |
| I | Sharing links | 395 no api_key in public links, 402 website `q?oql=` link |
| J | Scheduled digest | 387, 407 (new-skill-suggestion), 406 (Windows shell for schtasks; belongs with issue L) |

### Live API tests (keyed, 2026-12-02, httr2)

| Entry | Test | Result |
|---|---|---|
| 382 | `from_created_date:` filter; `sort=created_date:desc` | both HTTP 403 "Plan upgrade required ... daily sync, Member+ and Partner plans" (reproduced) |
| 385 | `publication_year:2027` | 7274 works already exist with 2027 dates; `to_publication_date:2026-12-02` works on the keyed free tier (reproduced) |
| 392 | repeated `type:` keys | repeated key is an intersection: `type:article,type:review` = 0 and `type:review,type:article` = 0; `type:article\|review,type:review\|dataset` = 657 (= review only). Resolves the entry's "unknown merge behaviour". `type:article\|!review` returns 400 ("! only at the beginning of an OR query") |
| 393 | wildcard in `title_and_abstract.search` vs `.exact` | stemmed field HTTP 400 with fix hint, `.exact` 200 (216,791 hits). Already documented in two files (reproduced; the session did not read them) |
| 383 | hand-built URL with spaces | raw spaces: curl "Malformed input". `I()` wrapper with `req_url_query`: the same failure. Default `req_url_query(filter = "... spaces ...")`: 200. `URLencode(reserved = TRUE)` with `%7C %28 %29` restored: 200. `+` for spaces: 200. **Existing text in query-refinement.md ("pass spaces unencoded, wrap the string in I()") is wrong for spaces; it fails.** |
| 400 | bare `TESE` vs with co-term vs phrase | 93,867 vs 2,557 vs 3,013 hits (reproduced) |
| 401 | `GET /source-lists` | 72 lists (cwts-core, norway-1, ...); `primary_location.source.listed_in:jufo-2\|jufo-3`, `is_in_doaj`, `is_core`, `is_retracted` filters all return 200; no predatory or paper-mill field seen (absence not proven) |
| 391 | `source.type:!repository` on a bioRxiv-only filter | 41 hits drop to 0; bioRxiv is source type `repository` (already stated in query-refinement.md) |
| 395 | keyless API link with `%20` and parentheses | 200 (notice: shares a free daily budget) |
| 402 | `https://openalex.org/q?oql=...` fetched by script | 403 (website blocks scripts; link format cannot be tested; the user's pasted URL is the only evidence) |
| 394 | `meta.x_query.oql` on a filter query | returns canonical OQL text (worked-well confirmed) |

### Skill text read

openalex/SKILL.md (8.9 KB), references/query-refinement.md (8.7 KB), r-workflow.md (8.6 KB) read whole. Repo grep: scheduled-run and state-file patterns exist only in `job-opportunity-watch` (pipeline.md, jw_state.R); no digest guidance in openalex. Patch gate: all three files `rework-or-defer` (10, 5, 8 edits).

### Rework of the openalex quirks content (approved by the user, 2026-12-02)

Design problem: API-behaviour facts were scattered over three files (SKILL.md table, `r-workflow.md` "Known field quirks", `query-refinement.md` bullets), so a wrong fix (the `I()` advice) and a repeat wildcard report went unnoticed. New shape: `references/api-quirks.md` (search fields and wildcards, filters and dates, URLs and links, journal-quality filters); the other files keep recipes and method and point to it.

| Rule (source) | Decision |
|---|---|
| search= stemmed; exact field supports boolean and wildcards (r-workflow) | merged into api-quirks |
| wildcard needs exact field, 400 message, `req_error` trick (r-workflow, query-refinement) | merged; query-refinement keeps a one-line pointer |
| 2026-10-23 note "400 for unquoted exact+boolean+wildcard not reproduced" | dropped (provenance; the current text states what works) |
| loose search sorted by citations; one filter per concept; `cites:` plus `type:review`; `title.search` over `fulltext.search` (both files) | merged into api-quirks; the r-workflow friction bullet shortened to a pointer |
| `oa_fetch()` key option; unkeyed shared budget (r-workflow) | kept in r-workflow |
| `type`/`is_paratext` coarse | kept (api-quirks pointer to r-workflow section) |
| saved-search URL building, `+` becomes `%2B`, "wrap in `I()`" (query-refinement) | `+` fact moved to api-quirks; `I()` advice dropped as wrong (live test) |
| repository exclusion, preprint note (query-refinement) | kept, plus "ask the user" |
| all other query-refinement method bullets | kept unchanged |
| SKILL.md: setup-guide section (duplicate of the R-path pointer), two provenance phrases, three wordy sentences | merged or trimmed to make room for the api-quirks pointer, the API-key core rule, and the wildcard row |

Sizes (bytes): SKILL.md 9098 to 9098 (net zero), r-workflow 8774 to 7353, query-refinement 8936 to 9196, new api-quirks 4835. Original copies were in `tmp-examples/oa-orig/`.

Verification: `lint_skills()` (only info: pre-existing missing TOC in fulltext.md), `uvx --from skills-ref agentskills validate openalex` valid; re-ran 383 (default `req_url_query` with spaces returns 200) and the key-in-text check. Not tested: the website `q?oql=` link (blocks scripts), the claim of no paper-mill flag (absence), `check_skill_links()` (no Related-skills change).

### Status

Skill edits made (not yet committed). Dispositions recorded and copied back: fix 382, 383, 385, 392, 393, 395, 400, 401, 402; add-note 391; park 387, 407, 406; no-change 381, 384, 386, 390, 394, 396, 397, 403, 405. Run not archived (no watermark, no move to `processed/`). The rework-log row for the openalex files is due after the commit (done: d3187a9, 1aa54aa).

## Continuation 2: issues L (bash pitfalls) and N (job-opportunity-watch)

### Entries (by title)

| Issue | Entry | Skill named |
|---|---|---|
| L | nested heredoc with the same terminator truncated an append (141) | skill-lessons |
| L | a very long bash heredoc append was silently cut off (161) | hpc-python-code |
| L | sandbox blocked rm -rf of the repo's scratch examples folder (376) | skill-feedback-triage |
| L | sed r command halves backslashes in inserted R code (378) | skill-feedback-triage |
| L/J | pasted Windows scheduling commands failed because the shell was cmd (406, parked earlier) | openalex |
| N | jw_find_replacement missed listing pages linked only from navigation menus (373) | job-opportunity-watch |
| N | de-duplication kept the sitemap row and dropped a ranking bonus (374) | job-opportunity-watch |
| N | a flag keyed on common Google URL parameters over-fired against fixtures (377) | job-opportunity-watch |

### Local tests (Git Bash on Windows, scratch dir, 2026-12-02)

| Entry | Test | Result |
|---|---|---|
| 141 | one heredoc nested via `$(cat <<EOF ... EOF)` inside another with the same terminator | reproduced: "here-document ... delimited by end-of-file" warning, then a syntax error; the append is lost |
| 161 | a 103 KB script with a 1200-line quoted heredoc append, run by bash | NOT reproduced at shell level: all 1200 lines written. The cut-off in the report is therefore likely at the tool-call layer, not the shell; unproven |
| 378 | text with a backslash written by printf, inserted with `sed '/MARK/r file'` | sed leaves the text byte-identical; the loss of one backslash level happens earlier, when the text passes through the bash tool call (already in the pitfalls table row for backslashes). The entry's cause (sed r) is wrong; its remedy (edit/write tool, then parse) is right |
| 376 | skill text read | `work-copy.md` already says: do not retry a blocked `rm -rf`, `mv` instead; `rework.md` and `work-copy.md` say the test copies in `tmp-examples/` are deleted afterwards. This session removed a single named test file without a block |

### Skill text and history read

- `github-skill-maintenance/references/pitfalls.md` "Writing files safely" table (rows added 2026-11-23, commit d443d85): covers backslashes in heredoc/sed and long heredocs; says nothing about repeated terminators.
- `job-opportunity-watch`: `jw_replace.R` already compares hosts without scheme or `www.`, reads raw HTML hrefs, and scores the hub bonus from a `hub_urls` set; `jw_links.R` `jw_search_session_token` already uses only `sca_esv|sxsrf|sca_upv|iflsig`. Introduced by a2dfac3 (2026-11-30), the commit of the session that wrote entries 373, 374, 377. The three entries describe the fixes that session made; no job-watch test folder exists, so the fixture claim in 377 cannot be re-run here.
- `run_weekly.R` schtasks comment and `pipeline.md` line on scheduling: Git Bash form only (doubled slashes); no cmd variant (entry 406).

### Patch gate (exact files)

pitfalls.md: patch. run_weekly.R: patch. skill-lessons/SKILL.md, hpc-python-code/SKILL.md, work-copy.md, pipeline.md: rework-or-defer. Decision: edit only pitfalls.md and run_weekly.R; no edit to the other four (reasons in the table shown to the user).

### Status

Table shown; waiting for the user's choice; nothing edited, no dispositions written for these entries.

### Edits and verification (continuation 2)

| Change | File | Size |
|---|---|---|
| L1-L3: heredoc/sed rows rewritten (distinct terminators, no nesting, tool-call cut, loss at write time not in sed r) | github-skill-maintenance/references/pitfalls.md | 6512 to 6933 bytes |
| L5: cmd.exe schtasks variant and shell statement | job-opportunity-watch/assets/pipeline/run_weekly.R (comment only) | 3503 to 3859 bytes |

Verification: `parse()` of run_weekly.R succeeds; `lint_skills()` has no findings for the two skills. Not tested: the cmd schtasks command (would create a task); `skills-ref validate` (no SKILL.md changed).

Dispositions recorded and copied back: fix 141, 161, 378, 406 (406 was parked earlier); park 376; already-present 373, 374, 377. `rework_defer` recorded for skill-lessons/SKILL.md (reason: pitfalls.md carries the rule). Run not archived.

## Continuation 3: issues A and C (keypoint-moseq)

### Entries (by title)

| Issue | Entry (number in this work copy) |
|---|---|
| A | benign JAX CUDA plugin traceback on CPU nodes (136) |
| A | XLA autotune cache write warnings when home quota is exceeded (137) |
| A | grid movies need at least rows x cols instances, QC filter may bias against fast behaviours (151) |
| A | user corrected misreading of syllable notes and QC interpretation (154) |
| C | assistant misstated how kappa was chosen in Methods text (128) |
| C | user asked for fewer checks and a direct next step (143) |
| C | low kappa with more seeds versus location-aware, docs and upstream findings (155) |
| C | single-seed scan understates variability, seed spread must be measured (160, names hpc-resource-allocation) |

### Sources

| Source | Status | Finding |
|---|---|---|
| https://keypoint-moseq.readthedocs.io/en/latest/FAQs.html | read | A syllable gets no grid movie if below `min_frequency` (default 0.005) or if there are too few usable instances to fill `rows` x `cols`; usable instances are filtered by `before_onset_sec`, `after_onset_sec`, `min_instance_duration_sec`. XLA cache at `~/.cache/keypoint_moseq/jax` (Linux); deleting it is safe; `JAX_COMPILATION_CACHE_DIR` set before starting Python moves it. FAQ says nothing on seeds, location-aware, float64, JAX warnings |
| https://keypoint-moseq.readthedocs.io/en/latest/modeling.html | read | no location-aware, seed-variability or grid-layout text; full model needs lower kappa than AR-HMM |
| github.com/dattalab/keypoint-moseq issue 267 | read | a user (not a maintainer) reports the location-aware model needs a larger kappa for the same median duration (1e6 standard against 1e10 location-aware); a maintainer says the right kappa is dataset-dependent, to judge by median duration, and that many users like location-aware |
| upstream search "runaway", "noise confidence", "autotune", "seed variability" | read (0 hits) | the float64 runaway-noise issue in entry 155 was not found; not written into the skill |
| upstream issue 334 (open) | read | parallel and sequential Kalman samplers settle at different log joints (float64, release 0.8.5 plus a jax-moseq branch); not the issue in entry 155; not used |
| CRAN, OpenAlex | not applicable | no package or method claim |
| Reproduction | not possible | kpms not installed; GPU and quota conditions not reproducible locally. The doc statements above are the check |

### Skill text and history read

- SKILL.md rule 5 and step 8, workflow reference kappa section: "single-seed scan can mislead" and "equal median duration does not imply equal syllable structure" and the Methods wording already exist. The single-seed phrase dates from d4c5490 (2026-11-26) and was restructured by a3e9624 today. Entry 160 (2026-12-02) therefore repeats something already in text; entry 128 (2026-12-01) predates today's Methods wording.
- hpc-and-troubleshooting.md already says the CUDA plugin traceback on CPU nodes is harmless when the step status is ok (added 6714b62, 2026-11-19); entry 136 describes correct behaviour.
- No text on grid-movie minimum instances, instance QC, XLA cache write warnings or location-aware kappa.

### Patch gate (exact files)

common-problems.md: rework-or-defer (5 edits, never deferred). keypoint-moseq-workflow.md and hpc-and-troubleshooting.md: rework-or-defer and deferred once before, so a further edit needs a rework first; the run already holds three reworks (rework.md limit one or two), so no edits go to those two files this run.

### Status

Table shown; waiting for the user's choice; nothing edited, no dispositions written for these entries.

### Edits and verification (continuation 3)

Three rows added to the "Other recurring problems" table of keypoint-moseq/references/common-problems.md (location-aware kappa, grid movie with no or fallback instances plus QC note, autotune cache write warnings): 10.8 KB to 12.5 KB. `lint_skills()` info only (SKILL.md size 11.9 KB, pre-existing missing TOC in another reference); `agentskills validate` valid. Not tested: all three behaviours (kpms not installed; documentation and one upstream thread are the evidence). `rework_defer` recorded for common-problems.md (flat table, no overlap).

Dispositions recorded and copied back: fix 137, 151, 155, 128; add-note 154; already-present 136; park 143, 160. Run not archived.

## Continuation 4: D/E, F, O and the two new session files (2026-12-02)

Work copy remade (old copy moved to the scratch dir, not deleted: `rm -rf` of it was blocked by the sandbox). 35 files, 35 copied. Entry numbers below are for this work copy; match by title.

### Issue groups (by title)

| Issue | Content | Entries (titles) |
|---|---|---|
| D | quota / liveness / log-location notes | group disk quota hit mid-array (130); tqdm progress not visible in batch logs (138); grep for logs in the wrong directory (148) |
| E | orchestrator and config hygiene | config files with overlapping keys (132); assistant guessed output file names (135); decision-file name collided with a glob (158); env var from shared config overrides a CLI value (159) |
| F | DLC cspnext_s PAF TypeError | 238 |
| O | R session cannot write outside the project | 399 |
| P | pitfalls.md (github-skill-maintenance) | hook missed relative paths (414); grep -c hides CRLF (424); lint flags repo-root script path (415); chained append plus rm -rf blocked (417); edit tool multi-line failure (413) |
| Q | triage process, small files | rework.md needs second approval (419); partial close-out loop (431); patch gate leaves no allowed edit (435) |
| R | triage process, triage-method / scripts | large-inbox rule (410); churn table noisy (411); parked_recheck output (412); target_scan no files argument (416); issue letters in ledger (423); same-session fixes show as new (432); unfindable upstream claim (436) |
| S | kpms merge renumbering | docs silent on renumbering (421); still unverified (426) |
| T | openalex already reworked | I() advice (427); select with group_by (429) |

### Research rows

| Issue | Check | Result |
|---|---|---|
| D 130 | grep hpc skills | `hpc-resource-allocation/references/quota-and-disk.md` already has errno 122, group/fileset quota, soft-limit grace, pre-array footprint estimate, cleanup of partial checkpoints: already-present |
| D 138 | grep | `hpc-python-code/SKILL.md` line 45 and `logging-and-console.md` line 52 cover tqdm disable and mininterval; liveness by mtime/status file not stated; single medium report, covered in spirit: already-present |
| D 148 | skill text read | `hpc-cluster-docs/SKILL.md` deferred once (11 edits); one medium/unsure report: park |
| E 135, 158 | skill text read (chaining-and-orchestrators.md, 12.4 KB) | no bullet on reading a step before globbing its outputs or on distinct file-name tokens. Reproduction not applicable (assistant behaviour). Evidence: one project each, high confidence, general |
| E 132, 159 | same file | "Values read by the orchestrator must reach the jobs" bullet covers one half; precedence and env-var override not covered. medium/unsure: park |
| F 238 | `gh search issues` in DeepLabCut/DeepLabCut for "prune_paf_graph", "cspnext bottom-up evaluate_network" | 0 hits (command ran, gh 2.106.0). Not reproducible (no DLC environment). Stays needs-info |
| O 399 | environment behaviour of this assistant, not a skill claim | reject |
| P | pitfalls.md read (6.9 KB): row on CRLF and hook exists (2026-12-02), nothing on CR counting with grep, relative-path testing, repo-root script lint, chained delete. 413 text exists (multi-line edit fails). Today's session also hit the rm -rf block again when remaking the work copy (third report with 376, 417) | patch gate: rework-or-defer (3 edits), never deferred |
| Q | rework.md, archive-checklist.md read | both rework-or-defer, never deferred; limit of reworks reached this run |
| R | triage-method.md (14.7 KB, over the 12 KB gate, deferred before), SKILL.md (12.0 KB, deferred three times), read_lessons.R (deferred) | no allowed edit without a rework. 410: the large-inbox rule was committed 15:23 after the entry's session (14:15): already-present, not a failed fix. 432: triage-method line 41 already has the same-day-commit check |
| S | kpms not installed | unchanged, unverified |
| T | api-quirks.md line 40 has the select/group_by rule; I() advice dropped in the rework | already-present |
| Hand-off | the hand-off listed "F: DLC cspnext_s ..." and "D/E" by number only | groupings re-derived above |
