# Operating an orchestrated run: configuration, reruns, testing, files

## Contents

- Effective configuration
- Resuming and rerunning
- Testing and shell
- Files and logs
- Moving, patching and retiring scripts
- Status of these rules

The chaining pattern itself (submission loop, gates, failure modes) is in [chaining-and-orchestrators.md](chaining-and-orchestrators.md). This file holds what came up while running and maintaining an orchestrator or sweep driver. The assistant works locally, so every check that needs the cluster is a command for the user to run and paste back.

## Effective configuration

- **Values read by the orchestrator must reach the jobs.** An orchestrator that sources a generated limits file into its own shell does not change what batch step scripts see (they source only the main config). Re-source the file in the step library when its path is set, or export the values, and test that the job sees them, not only the `sbatch` command line.
- **Two files, one key.** When a base config and a generated limits (override) file both set a key, such as an array cap or chunk size, read the sourcing order before editing either, and print the effective values in the dry run. Say which file wins in your answer.
- **Environment variables can override arguments.** A program that reads a variable set by an earlier helper may replace a command-line value silently. When reusing a stage's entry point standalone, list the variables it reads and unset them.
- **Check how a wrapper takes a setting before advising an option.** A wrapper that reads a setting only from a config file sourced after the environment rejects, or overrides, a command-line option; grep the wrapper first.
- **Reading an installed package's source on the cluster.** A depth-limited `find` from the filesystem root can print nothing. Derive the conda prefix from the project config (environment name) and look there. Activate the environment explicitly in interactive diagnostics.

## Resuming and rerunning

- **Step markers.** Hash into each step's done-marker only the config variables that step reads; hashing the whole config reruns finished steps (for example PCA) after any unrelated edit.
- **Unique batch ids.** Name per-submission files (tables, manifests) that array tasks read with a token unique to the submit (stage, arm and `$$`), not a timestamp to the second: back-to-back submits overwrote each other and both arrays ran the second arm. Submit variants as separate commands, and when a submitted attempt has no result row, check which table its tasks read.
- **Rerun or extend a seeded array.** Change the seed base and count (not the array indices alone), and echo the resulting seed range at submit time or in the dry run so an off-by-one shows before the jobs run. Delete the partial run folders of the seeds to redo (a cut-off checkpoint could otherwise resume), move their old status and log files aside, and check how the later selection step counts models. A per-array concurrency cap from a limits file can outrank the config.
- **Resume from an existing run** (rerun failed stages or add a stage on the same sample): take the run directory as an argument, validate it on startup (expected files, same sampling table) and refuse invalid flag combinations; dry-run each mode. Failed-index resubmission and the start-index pattern are in [chaining-and-orchestrators.md](chaining-and-orchestrators.md).
- **Checkpoint written during a failed save.** A resumable job that reloads the latest checkpoint after a write error may load a partly written file that still passes a finite check. When seeds are compared for model selection, validate the checkpoint or move it aside and refit; the signal and requeue pattern is in [checkpoint-requeue.md](checkpoint-requeue.md).
- **Reusing a step on a second set** (for example scoring pilot survivors with the production selection step): list its fixed output names first and check them for collisions with the production run; use a suffix or a separate output folder.
- **A smoke chain uses one throwaway root for every step.** A smoke mode that writes to a subfolder breaks downstream steps that expect the production layout; point all steps at the same smoke root.

## Testing and shell

- **Tests pin their inputs.** Tests must set every config value they assert on after copying the config, never rely on the live config's values.
- **Shell pitfalls the fake-sbatch test exposed:** a job-ID counter lost inside a `$(...)` subshell, `[[ ... ]] && cmd` as the last command under `set -e` (exits when the test is false), empty array expansion under `set -u`, and test inputs created in the wrong folder. Quote paths in `eval` test expectations (project paths often contain spaces).
- **`eval "$(tool ...)"` hides failure:** a failing tool leaves an empty string and `eval ""` returns 0, so the job continues with unset variables. Assign first (`out="$(tool ...)" || exit 1`), then `eval "$out"`.
- **Interactive blocks are self-contained.** Do not give the user a block that sources a batch helper library in their login shell: a helper that ends with `exit` closes the SSH session, and variables defined in a config the block did not source are empty.
- **Copy first.** After copying scripts to the cluster, compare file counts and byte sizes with the local folder (`ls | wc -l`, `wc -c`) and run `grep -lU $'\r'` before the first `--test-only`; a partial copy shows up as "script missing" in a preflight.
- **Values that contain commas.** `sbatch --export=ALL,KEY=VAL,...` takes commas as separators, so a value such as `"3,snapshot-250"` can be truncated silently. Pass such values through the environment instead: `env KEY="3,snapshot-250" sbatch --export=ALL job.sh` (verified locally that the whole value arrives; not run on a real scheduler), or read them from a small env file in the job script. Newer Slurm also has `--export-file`; check `sbatch --help` on the cluster before relying on it.

## Files and logs

- **Back up in the same block as the edit** (`cp -n file file.bak && sed ...`), and ask for an `ls` of the backups before any step that overwrites results; a backup in a separate block is skipped or its output never pasted. Local searches cannot confirm a file that exists only on the cluster, so put the backup check first in the command blocks, ahead of monitoring commands.
- **Read a step before globbing its outputs.** Do not guess file names (one step wrote a single list and chunked inside the array task, so a per-chunk glob matched nothing): read the step script or log, or `find <dir> -newer <backup>` after a run.
- **One leading token per file type.** Never derive one name by prefixing another (`pilot_<model>.json` vs `<model>.json` for a model named `pilot...`); a glob matched both and a summary crashed. Use `decision_<model>.json`.
- **Ask for the log folder before grepping it.** Give an `ls` of the log directory or a recursive grep first (logs may sit in a subfolder), and prefer machine-written status or report JSON over scraping logs.

## Moving, patching and retiring scripts

- **Reversible scripted moves for untracked folders.** `git mv` cannot track a git-ignored folder. Make a zip backup, move by script, write a manifest (old path, new path, sha256) and a revert script, then count the moves and compare checksums. This worked for reorganising about 70 cluster scripts.
- **Patching scripts with `sed`/`awk` from Windows.** Multi-line text lands as literal backslash-n and `bash -n` still passes; a `sed a` insertion ending in a backslash can swallow the next line; a function defined after its first use fails only on that branch. Use the edit tool with CRLF stripped (see [windows-line-endings.md](windows-line-endings.md)), re-read the result, and dry-run every mode. Pass header files through `cat`, not `awk -v` (backslashes in Windows paths).
- **Merging two script versions** (for example dev and main): keep backups, grep for leftover names of the other version and stale comment blocks, check that a header lands after the `#SBATCH` lines without losing the job name, dry-run on LF copies, then restore CRLF if the user's checkout needs it.
- **Keep the orchestrator to the next run.** Hold only what the script submits now (a sweep orchestrator that kept every past round of candidates and long evidence comments became bloated); archive old versions outside it, and keep a list of used IDs for the duplicate guard so finished or failed IDs are never reused.
- **Identify the live orchestrator** when several generations coexist (old, dev branch, archived copies): use the settings echoed in the latest job logs (for example variables the old submit script never set), and state the assumption in the answer.
- **Judging whether a script is still used.** A reference grep (for example for `PY_SCRIPT=` defaults) misses scripts launched through computed paths and cannot judge an optional branch. Combine it with a functional comparison against the step that supersedes the file, and state the grep limits.

## Status of these rules

Rules from use in real sessions; most rest on one report and none were run on a real scheduler by this skill. The `--export` comma and `--export-file` points were checked against the Slurm `sbatch` page (which does not say how commas in values are handled), not against a cluster. Treat them as practices to verify on the user's site, and when one fails, record it with `skill-lessons`.
