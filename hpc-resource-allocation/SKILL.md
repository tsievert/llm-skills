---
name: hpc-resource-allocation
description: Chooses and corrects HPC job resource requests (CPUs, memory, GPUs, wall time, nodes, array size) using a measure-then-size workflow with sacct/seff, and diagnoses jobs that were killed for memory or time, stayed pending, or wasted resources. Use when the user asks how much memory, time, cores, or GPUs to request, how to tune an sbatch script, why a job hit OUT_OF_MEMORY or TIMEOUT, why it is slow or stuck pending, or how to batch many short jobs. Also use when the user shares job logs, Slurm output files or GPU-usage CSVs from failed or slow training runs and asks what went wrong, even if the request does not name Slurm or HPC. GPU launch syntax is in hpc-gpu-jobs and script structure in hpc-job-scripts; site docs lookup in hpc-cluster-docs.
metadata:
  prompt_signals: 'OUT_OF_MEMORY|\boom-kill\b|DUE TO TIME LIMIT|\bseff\b|\bsacct\b'
  file_signals: 'OUT_OF_MEMORY|\boom-kill\b|\bsacct\b|\bseff\b'
---

# HPC resource allocation

Over-requesting lengthens queue time, burns allocation/priority, and wastes shared
hardware; under-requesting gets jobs killed. The goal is accurate, measured requests
with modest headroom. Get site limits from `hpc-cluster-docs` first (partition
maximums and default memory vary).

## Where this skill runs

The assistant runs on the user's local machine, not on the cluster, so it cannot run or
measure jobs. In the workflow below, "run" and "measure" are steps for the user: give
the exact `sbatch`/`sacct`/`seff` commands and size the request from the numbers they
paste back. Do not estimate memory or time from local runs without saying that the
cluster hardware and input may differ.

**Requirement:** whenever information is needed that only the cluster can provide
(`sacct`/`seff` numbers, partition limits, queue state), stop and ask the user to run
the specific shell command(s), given in a code block, and paste back the output. Do
not guess or proceed on assumptions.

## Workflow: measure, then size

1. **Classify the workload.** Serial, multithreaded (one process, many threads),
   multiprocess/embarrassingly parallel, MPI, GPU. Only parallel code benefits from
   more CPUs; only GPU code benefits from GPUs.
2. **Make a first guess small**, not generous: a short `--time`, a modest `--mem`,
   a representative but reduced input. Run it (interactive session or short batch).
3. **Measure** after it ends:
   ```bash
   sacct -j <id> --format=JobID,JobName,State,Elapsed,Timelimit,AllocCPUS,TotalCPU,ReqMem,MaxRSS
   seff <id>        # if installed: CPU and memory efficiency summary
   ```
   `sacct`/`seff` are only meaningful after the job ends: for a running job `TotalCPU` is 0,
   `MaxRSS` is empty and `seff` shows 0% efficiency, so nothing can be sized from them. Ask for
   numbers after at least one array task is `COMPLETED` (use the task's own job id, `<arrayid>_<n>`),
   or for a running step `sstat -j <jobid>.batch --format=JobID,MaxRSS,AveCPU` (needs the real
   job id, not the array id), or read block or replicate timing from the program log.
   Compare `MaxRSS` to `ReqMem`, `Elapsed` to `Timelimit`, and `TotalCPU` to
   `Elapsed x AllocCPUS`. `MaxRSS` for jobs with steps is reported per step; check the right row.
   `sacct` prints array tasks as `<arrayjob>_<task>` (and `.batch` rows), so looking up a raw `SLURM_JOB_ID` finds nothing. Give `-j <id>` without `grep` (a grep on the truncated `JobName` drops the `.batch` row that holds `MaxRSS`; use `JobName%20`). Take run times per task from `sacct`, not `squeue`, which is easy to attribute to the wrong array task.
4. **Scale to the real input** and re-measure; memory and time often scale with input size,
   so extrapolate from two sizes, not one.
   Before advising to cut a request, check the QOS/partition limits with named fields (`sacctmgr -P show qos format=Name,MaxTRESPerJob,MinTRES`; the wide default table truncates). `MinTRES` is a minimum a job must request, so a large-memory QOS cannot be sized down; only another partition helps.
   Benchmarking a maximum (largest input per fit) is a different task from sizing a request: [references/capacity-benchmark.md](references/capacity-benchmark.md). Write failures (errno 122) and per-task timing across array waves: [references/quota-and-disk.md](references/quota-and-disk.md).
5. **Set the final request** with headroom: memory about 10-20% above measured peak,
   time about 20-50% above measured (time headroom is cheap but very long limits hurt
   backfill scheduling). Document the measured numbers in a comment.
6. **Re-check periodically**; data or code changes shift needs.

## Directive mapping

| Workload | Directives |
|---|---|
| Serial | `--ntasks=1 --cpus-per-task=1` |
| Threads / multiprocessing on one node | `--nodes=1 --ntasks=1 --cpus-per-task=N`, program uses `$SLURM_CPUS_PER_TASK` |
| Many independent tasks | job array, 1 CPU each, throttle `%N` |
| MPI | `--ntasks=N` (and `--nodes`/`--ntasks-per-node` if layout matters), launch with `srun` |
| Hybrid MPI + threads | `--ntasks`, `--cpus-per-task`, `OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK` |
| GPU | the site's GPU syntax (`--gres=gpu:N` or `--gpus=N`); request multiple GPUs only if the code uses them; see `hpc-gpu-jobs` |
| R | `Rscript`, workers from `availableCores()`; see `hpc-r-code` |

Rules of thumb:

- `--cpus-per-task` > 1 only for multithreaded/multiprocess code. If unsure, benchmark
  with 2 and 4 CPUs and compare wall time.
- Prefer `--mem` (per node) for single-node jobs, `--mem-per-cpu` when memory scales
  with core count. They are mutually exclusive. `--mem=0` takes all memory on the node;
  use only when you really need the node.
- Request in terms of cores/tasks when flexible; avoid `--exclusive` unless needed.
- Do not request more than the largest node of the partition offers; the job will
  pend indefinitely, as will a `--time` above the partition limit.
- Parallel efficiency usually drops as CPUs grow; find the sweet spot with a short scaling test.
- More CPUs also means longer queue wait. Four 24-core jobs can beat one 96-core job.
- Combine many jobs under ~5 minutes into fewer longer ones (or loop inside one job);
  per-job overhead dominates. Do not make jobs so long that failures waste hours: use
  checkpointing (`hpc-python-code`) and skip-if-done logic.
- Do not set `--partition` blindly; use what the cluster profile says (some sites
  recommend leaving it unset).

## Diagnosing failures

| `sacct` State / symptom | Meaning | Action |
|---|---|---|
| `OUT_OF_MEMORY` or log says "oom-kill" / "Cgroup mem limit exceeded" | Used more than requested | Raise memory from measured `MaxRSS`; check for leaks or avoidable copies |
| `TIMEOUT` | Hit wall-time | Raise `--time`, add checkpoint/requeue, or split work |
| `FAILED`, `ExitCode` non-zero | Program error | Read the job log; check output dir existed; run the linter |
| `CANCELLED` | User, admin, or preemption | Check `scontrol show job`, partition preemption policy |
| `NODE_FAIL` | Hardware | Resubmit; use `--requeue` if allowed |
| Pending, reason `Resources` / `Priority` | Waiting for capacity or priority | Reduce request, shorten `--time`, check fairshare |
| Pending, `QOSMaxJobsPerUserLimit` | Per-user cap | Wait or use arrays with throttle |
| Pending, `DependencyNeverSatisfied` | Upstream job failed | Cancel; use `--kill-on-invalid-dep=yes` next time |

`squeue --me --start` and `sbatch --test-only` estimate start times. Estimated queue
time falls when requests are smaller and time limits are tighter and accurate, because
backfill scheduling can fit them into gaps.

## Efficiency review checklist

- [ ] `MaxRSS` is within roughly 60-90% of `ReqMem` (not 5%, not 100%)
- [ ] CPU efficiency (`TotalCPU / (Elapsed x AllocCPUS)`) is reasonable for the workload
- [ ] `Elapsed` is a healthy fraction of `Timelimit` (not 2%, not 99%)
- [ ] GPU utilisation checked (`nvidia-smi` in job or site tooling) before asking for more GPUs
- [ ] Thread/process counts match the allocation (no oversubscription)
- [ ] Tiny jobs batched or arrayed; arrays throttled

## Related skills

- `hpc-job-scripts`: fixing the submission script once the right sizes are known (and the bundled linter).

## Explain the reasoning (teaching rule)

Teach, don't replace the user's thinking: say briefly (a sentence or two) why things were or were not done, name the trade-off and which decision is the user's, and point to a reference for depth.

## Capture lessons (self-improvement rule)

Load the `skill-lessons` skill and append a generic, anonymised entry (no project data, IDs or paths) as soon as something unanticipated happens: an error or warning, advice or code that failed, a user correction, a version or API mismatch, missing guidance, or a recommendation that held up (`worked-well`). Also write one `use-case` entry per session. When unsure, record it with `generality: unsure`. Entries are hypotheses for `skill-feedback-triage`.
