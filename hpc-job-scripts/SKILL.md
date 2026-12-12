---
name: hpc-job-scripts
description: 'Writes, reviews, and debugs HPC batch submission scripts (Slurm sbatch; PBS/LSF/SGE via site docs). Covers #SBATCH directives, log file and console output setup, job arrays, dependencies, requeue and signal handling, and a bundled linter for silent failures (CRLF, missing output directory). Use when the user asks for a submission script, job script, sbatch file, array job, an orchestrator or wrapper that submits a batch, sweep, or range of training/analysis runs with varying parameters instead of hand-editing one script each time, or asks why a cluster job failed to start, produced no output, or lost its log, or points to a folder of failed-job logs (slurm-*.out, *.err, *.log) even without naming Slurm. Also applies when an existing script the user points to already contains #SBATCH lines or an sbatch/srun call, even if their request does not name Slurm or HPC. For OUT_OF_MEMORY or TIMEOUT kills use hpc-resource-allocation; for logging and signal handling inside Python code use hpc-python-code.'
metadata:
  prompt_signals: '#SBATCH|\bsbatch\b|\bsrun\b'
  file_signals: '#SBATCH|\bsbatch\b|\bsrun\b'
---

# HPC job submission scripts

Assumes the cluster is known. If not, run `hpc-cluster-docs` first. Slurm is used
below; for PBS/LSF/SGE keep the same structure and translate directives from the
site's docs.

## Where this skill runs

The assistant runs on the user's local machine, not on the cluster. It writes and lints
scripts locally (`scripts/check_sbatch.sh` is a static check); the user copies them to
the cluster, submits them and reports back. Never try to run `sbatch`, `squeue` or
`sacct`; give the user the command and ask for the output. A passing lint or a local
dry run of a script does not show it works under Slurm.

**Requirement:** whenever information is needed that only the cluster can provide
(job state, logs, `sacct` output, file listings), stop and ask the user to run the
specific shell command(s), given in a code block, and paste back the output. Do not
guess or proceed on assumptions.

## Workflow

1. Confirm cluster profile (`hpc-cluster-docs`) and size the request (`hpc-resource-allocation`).
2. Start from [assets/python-job.sh](assets/python-job.sh) (single job) or
   [assets/python-array.sh](assets/python-array.sh) (many similar tasks).
3. Lint: `bash scripts/check_sbatch.sh my_job.sh` (path relative to this skill's directory).
   Fix every ERROR; read WARN/INFO.
4. Tell the user to create the log directory **before** submitting, then test with
   `sbatch --test-only my_job.sh` (validates and estimates start; does not submit).
5. For first runs use a short time limit and small input, ideally in an interactive session. For an array whose code path has never run on the target hardware (new model option, new GPU step), submit one task or a few inputs on the real partition first and read its first log before the full array.

## Script rules

- **Directives must come before the first executable line.** `#SBATCH` lines after
  the first command are ignored.
- Always set `--time` explicitly. Use `--mem` (per node) or `--mem-per-cpu`, never
  both (mutually exclusive). Check whether the site forbids `--mem` or requires `--account`/`--partition`.
- Start with `set -euo pipefail`, then `module purge` before `module load` so the
  environment is the same on every node.
- Request CPUs only if the code is parallel: `--cpus-per-task` for threads or
  processes, `--ntasks` only for MPI. Pass the count to the program via
  `$SLURM_CPUS_PER_TASK` (set only when `--cpus-per-task` was given; use a default).
- Never run compute on the login node; debug in an interactive allocation.
- Do not hardcode user paths, job IDs, or partition names that may change.
- Keep the script mostly directives + environment + one launch line; put logic in
  the program.
- Use job arrays instead of looping `sbatch`; cap concurrency with `--array=0-999%20`.
  Where the site limits cores per user, choose N = floor(per-user core limit / `--cpus-per-task`)
  (read the limit from the site page or `sacctmgr show qos`/`assoc`); a larger N only queues
  tasks behind the cap (pending reason `QOSMaxCpuPerUserLimit` just means the cap is full).
  Many sub-5-minute jobs should be batched into fewer, longer ones (scheduler
  overhead), and some sites cap or discourage arrays: check the profile.
- Chain stages with `sbatch --parsable` + `--dependency=afterok:<id>`; use
  `--kill-on-invalid-dep=yes` so failed upstream jobs do not leave pending jobs forever.
  In a login-node orchestrator, check that each `sbatch` call succeeded before using its
  job ID, and make every stage exit non-zero on failure (`afterok` only sees the exit code).
  Template and resume pattern: [references/chaining-and-orchestrators.md](references/chaining-and-orchestrators.md);
  config precedence, reruns, backups and script maintenance: [references/orchestrator-operations.md](references/orchestrator-operations.md)
- When reusing directives from another job script, check the partition's QOS minimums first (`sacctmgr -P show qos format=Name,MaxTRESPerJob,MinTRES`): a small job on a large-memory partition fails with `QOSMinMemory`, and a CPU-only job on a GPU partition (`--gpus=0`) pends with `QOSMinGRES`: take the partition from the project's CPU scripts or `sinfo`. Always run `sbatch --test-only` before submitting.
- When asking the user for log output, give a `grep` for the program's result markers, not `tail`: the site's end-of-job accounting footer can fill the last lines.
- Diagnostic blocks that use media or conda-installed tools (`ffprobe`, `ffmpeg`, `python`) must include `conda activate <env>` or `module load`, because login nodes often lack them.
- Record provenance at start: job ID, host, date, `module list`, Python version,
  git commit, and the exact command/config.

## Logs and console output (summary)

- `--output`/`--error` default to `slurm-%j.out` in the submit directory
  (`slurm-%A_%a.out` for arrays). Stderr merges into the output file if `--error` is unset.
- **Slurm does not create missing log directories; the job then fails with no
  visible output.** `mkdir -p logs` before `sbatch`, never inside the script.
- Use patterns that make files unique and traceable: `logs/%x_%j.out`, arrays
  `logs/%x_%A_%a.out`. Patterns: `%j` job, `%A` array job, `%a` index, `%x` name, `%N` node.
- Keep stdout small. Large per-job stdout multiplied across arrays fills quotas;
  write results to data files and keep logs for progress, warnings, and errors.
- For requeueable jobs add `--open-mode=append` so restarts do not truncate the log.
- Details, `sacct`/`scontrol` inspection, and silent-failure diagnosis:
  [references/logs-and-output.md](references/logs-and-output.md)

## Arrays, race conditions, node-local scratch

- Concurrent tasks must never share a mutable file: one writer per path, per-task
  output names (`$SLURM_ARRAY_TASK_ID`), atomic writes (temp file + rename), no
  appends to a shared CSV/log, no check-then-create, merge in a dependent job
  (`--dependency=afterok:<arrayid>`).
- Node-local scratch (`$TMPDIR`, `$SLURM_SCRATCH`, ...) is fast but private to the node
  and deleted when the job ends or is cancelled. Stage in, work locally, and sync out
  **periodically** (background loop), on `USR1`, and in an `EXIT` trap, so a cancelled
  job keeps its progress. Look up the site's scratch variable, size, purge policy and
  `KillWait` first (`hpc-cluster-docs`).
- Details and template: [references/arrays-and-scratch.md](references/arrays-and-scratch.md),
  [assets/python-scratch-job.sh](assets/python-scratch-job.sh)

## Time limits, signals, requeue

- At the time limit tasks get SIGTERM, then SIGKILL after `KillWait`. Jobs that can
  lose work should checkpoint (see `hpc-python-code`) and use
  `--signal=B:USR1@300` (signal the batch shell 5 min early; delivery may be up to
  60 s early) with a `trap`, and `--requeue` where policy allows.
- A requeue restarts the script from line 1 with the same job ID
  (`$SLURM_RESTART_COUNT` counts restarts), so the script must detect and resume
  from existing checkpoints.
- Full wrapper pattern: [references/checkpoint-requeue.md](references/checkpoint-requeue.md)

## Gotchas

| Symptom | Likely cause |
|---|---|
| `sbatch: Batch script contains DOS line breaks`, `bad interpreter: /bin/bash^M`, odd syntax errors, or a `.slurm`-extension script that "did not work" | CRLF line endings from Windows (several file types at once). Check with `file` or `grep -U`, fix with `sed -i 's/\r$//' <files>`; `check_sbatch.sh` flags it. Detection pitfalls, editing CRLF files with sed from Git Bash, prevention and a heredoc truncation trap: [references/windows-line-endings.md](references/windows-line-endings.md) |
| Job fails instantly, no log | Output directory missing; check `scontrol show job <id>` (`StdOut=`) |
| Job pending forever | Request exceeds partition limit, or wrong account/partition |
| Python output only appears at the end | Buffered stdout; see `hpc-python-code` |
| Job slower with more CPUs | Code is not parallel, or threads x processes oversubscribe |
| `$SLURM_CPUS_PER_TASK` empty | `--cpus-per-task` not set |
| Requeued job lost its progress | Script restarts from the top; no checkpoint resume logic |
| Jobs submitted by a wrapper fail on the compute node with `FileNotFoundError` for a generated config or input | The wrapper wrote it to `/tmp` or the login node's `$TMPDIR` (private to that node) or deleted it right after `sbatch` returned; jobs read it later. Write generated files under shared project storage and delete them only after all jobs have finished (reported once) |
| Results corrupted or missing rows in an array | Tasks append to / overwrite a shared file; use per-task files |
| A chained stage ran even though the previous one failed | The failed stage's script exited 0 anyway (swallowed exception/return code); `afterok` trusted it |
| A later stage in a chain silently never got submitted | An earlier `sbatch` call itself failed (bad partition/typo) and the orchestrator fed its empty/error output into the next `--dependency` unchecked |
| Work on node-local disk vanished | Scratch is deleted at job end/cancel; sync out periodically |
| GPU job: see `hpc-gpu-jobs`; R job: see `hpc-r-code` | Dedicated skills |

## Related skills

- `deeplabcut-hpc`: DeepLabCut jobs, which add DLC-specific settings to the script rules above.
- `hpc-resource-allocation`: sizing the requests after a first run.
- `python-reproducible-pipeline`: when many dependent steps outgrow a hand-written array or dependency chain, a Snakemake workflow with the Slurm executor plugin.
- `r-reproducible-pipeline`: the R equivalent, a targets pipeline whose workers are submitted through crew.cluster (the main-process job script is in its template).

## Explain the reasoning (teaching rule)

Teach, don't replace the user's thinking: say briefly (a sentence or two) why things were or were not done, name the trade-off and which decision is the user's, and point to a reference for depth.

## Capture lessons (self-improvement rule)

Load the `skill-lessons` skill and append a generic, anonymised entry (no project data, IDs or paths) as soon as something unanticipated happens: an error or warning, advice or code that failed, a user correction, a version or API mismatch, missing guidance, or a recommendation that held up (`worked-well`). Also write one `use-case` entry per session. When unsure, record it with `generality: unsure`. Entries are hypotheses for `skill-feedback-triage`.
