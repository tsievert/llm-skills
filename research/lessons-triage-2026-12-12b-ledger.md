# Lessons triage 2026-12-12 (second subset run: groups F and E) research ledger

Generic wording only (public repo). Created 2026-12-12. Continues `lessons-triage-2026-12-12-ledger.md` (rounds A to O).
Subset run: no watermark move, no archiving.

## Round 2026-12-12 P: packaging data for a maintainer (upstream-bug-report)

Entries covered: exact shareable size (user correction); self-contained data package with symlink staging and `tar -h`; compiled `.pyc` leaks source paths. Outcome proposed: fix (reference section plus a small leak-scan script).
Tier: B (rung 3 proposed, churned target `issue-draft.md`, three reports from one session).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | `.pyc` files embed the compile-time source path: a text-only grep misses them, `grep -a` finds them (to be re-run on a synthetic tree when the script is written) |
| Upstream (NEWS, docs, issues) | not applicable | general packaging practice, no third-party tool claim |
| CRAN or Bioconductor | not applicable | bash step on the user's machine or cluster |
| Skill text read | done | `issue-draft.md` redaction checklist covers text values but not binary files, packaging or size; step 6 of SKILL.md mentions redaction only |

### Sources

| Source | Status | Facts |
|---|---|---|
| the three entries | read | first-hand, same session; evidence for `.pyc` is a tar listing; size entry says exact files come from the job script's file list |
| `research/upstream-bug-report-ledger.md` | read | no row on packaging or leak scanning |
| `reproducible-research-data` skill | read (grep) | owns deposits for papers, not one-off maintainer packages; no overlap with a leak scan |

### Facts supported / claims with no source

Supported: compiled caches carry paths; a tar listing is the check that sees what is shipped. Unverified (reporting session, cluster run not yet done): the full packing run. Not supported: any size figure (data-specific, stays out).

### Proposal

`upstream-bug-report/references/issue-draft.md`: new short section "Sharing data with a maintainer" (measure the exact files from the job script's list, symlink staging plus `tar -h`, exclude caches, read the tar listing, leak scan over all file types, optional large files separate, checksum manifest, pack as a batch job, state what was tested). `upstream-bug-report/scripts/leak_scan.sh` (terms file, directory or tar; reports binary and text hits and cache folders). One pointer in SKILL.md step 6.

## Round 2026-12-12 Q: cluster command format, placeholders and copy targets (recurrence)

Entries covered: placeholder left in a command block; complete code fences requested; copy-target folder ambiguity. Outcome proposed: fix (rung 3 hook plus replacing the memory sentence).
Tier: B (recurrence: earlier entry on the same failure closed `fix` 2026-11-25, another `already-present` 2026-12-08, and the rule already stood in user memory).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible (a model behaviour); hook logic testable on synthetic payloads after approval | |
| Upstream (NEWS, docs, issues) | done | hooks docs (https://assistant.posit.co/docs/features/hooks/): `Stop` receives `last_assistant_message`, can answer `decision: "block"` with a reason; `stop_hook_active` guards loops; engine turns do not fire `Stop`; fail-open |
| CRAN or Bioconductor | not applicable | |
| Skill text read | done | user memory has the rule (ordered full chunks, real values, no placeholders, setup repeated, expected output, file-copy step states the target path); `hpc-job-scripts` SKILL.md has no placeholder rule (`git log -S` finds none); the repo already has Stop hooks (`skill-trigger-hook.sh`) that parse the payload without jq |

### Why the earlier fixes failed

The rule was already in memory and was still broken in a later session, so more text is the wrong rung. A placeholder like `<id>` inside a fenced shell block is mechanically detectable in the final message; fence completeness and target-path consistency are not. Recurrence is therefore handled at rung 3 for placeholders only, and rung 1 (replace one memory sentence) for the copy-target case, where the existing sentence says the target must be stated but not that later blocks reuse one variable and check it with `ls`.

### Proposal

1. `scripts/placeholder-stop-hook.sh`: on `Stop`, scan fenced blocks tagged bash/sh/shell (or untagged) in `last_assistant_message` for `<word>` tokens; block once with a fixed reason; honour `stop_hook_active`; fail open; no jq. Register in `~/.posit/assistant/settings.json` (user approval needed; global file, keep identical on both machines).
2. Replace the last memory sentence ("Only a file-copy step may be prose...") so it also demands one variable for each copy target in all later blocks and an `ls` check block first.
3. No SKILL.md edit: placeholders are not specific to the HPC skills (the same failure occurs in any shell command), and the hook covers every skill.

Alternative considered: a rule in each hpc skill. Rejected: the failing rule already existed in memory, and five skills would collect the same sentence.

## Round 2026-12-12 R: login node for the kpms prepare step

Entries covered: do not tell the user to run JAX preparation on the login node. Outcome proposed: fix (structure, one table row plus one rule phrase).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | assistant behaviour |
| Skill text read | done | `hpc-job-scripts` already says never to run compute on the login node (since 2026-10-23); the kpms skill's `--prepare-only` row says "PCA is cheap; one GPU is not required" with no place to run it, and `What runs where` lists summarise as "local machine or login node", which reads as permission |

Proposal: `hpc-and-troubleshooting.md` row for `--prepare-only` names the place (short CPU batch job or interactive allocation, never the login node) and the sbatch template gets a comment line showing the same call; rule 3 in SKILL.md gets the same three words, offset by a trim so the file does not grow. Broader option (a separate prepare sbatch template) not taken: the existing template with a changed command line covers it.

## Round 2026-12-12 S: hand-off prompt and scope confirmation

Entries covered: hand-off prompt should name skills explicitly; assistant drifted from stated scope; chat log about a different problem than the brief. Outcome proposed: fix (user memory, replace one sentence).
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Reproduction | not possible | process behaviour |
| Skill text read | done | `staged-assistant-workflow` and `agents-md-maintenance` describe hand-off files; user memory has a hand-off sentence (FIRST ACTION block) but nothing about naming skills or confirming scope |

Facts: all three come from one user in one or two sessions, generality unsure or low. A one-user working preference goes to user memory per the method; the two scope entries are the same cause (a brief with several topics, or a supplied log, not matched to what the user wants worked on).

Proposal: extend the memory hand-off sentence: the prompt for the new conversation names each skill with an explicit skill-tool call, and its first step confirms which topic of the brief is in scope and that any pasted conversation matches it. No skill edit.

## Round 2026-12-12 T: environment quirks and one-offs

Entries covered: bash call rejected without `description` (two entries, two skills); typo in a filter argument looked like a failure; assistant miscounted models. Outcome proposed: reject for all three.
Tier: A.

| Check | Status | Finding |
|---|---|---|
| Skill text read | done | the `description` rejection was closed `reject` five times (2026-11-18, 11-19, 11-26, 12-08 and others); it is a tool-schema slip fixed by one re-issue and a PreToolUse hook cannot rewrite input. The filter helper is the user's own script: no script in this repo filters by file count (grep). The miscount was a one-off arit

Facts: a hook cannot enforce the `description` argument (the schema rejects before tools run), so rung 3 is unavailable. The filter-helper advice (name the filter value that matched nothing) has no target file in the repo; orchestrator-operations already covers glob and naming pitfalls, and one unsure report does not justify a new bullet.

## Open research items

| # | Item | Status |
|---|---|---|
| 1 | Test the Stop hook on synthetic payloads (placeholder, heredoc, `2>&1`, tag-like words in prose, untagged fences) | after approval |
| 2 | Test `leak_scan.sh` on a synthetic tree with a compiled cache | after approval |

## Log

- 2026-12-12: read entries, user memory, `upstream-bug-report` files, hooks docs, history of the placeholder rule; wrote rounds P to T.

## Round 2026-12-12 U: outcome of the approved edits

Tier: A. Approved: all rows. Applied: `issue-draft.md` section, `scripts/leak_scan.sh` (tested on a synthetic tree with a compiled cache: directory and tar modes, bad-path exit 2, clean tree exit 0; the first version produced a false "clean" on a failed tar and a sed error on Windows backslash paths, both fixed), `scripts/placeholder-stop-hook.sh` (tested on synthetic Stop payloads: shell fence with placeholder blocks, heredoc, `2>&1`, `< file`, tag-like words in prose and a python fence stay quiet, untagged fence blocks, `stop_hook_active` exits quietly), kpms row, rule and sbatch comment (the template comment itself said the prepare step could run on the login node, which was the likely source of the advice), two memory sentences replaced. Not done: registering the Stop hook; the permission layer blocked the edit of `settings.json` (own configuration), so the user adds the entry by hand. The hook is untested in a live conversation.
