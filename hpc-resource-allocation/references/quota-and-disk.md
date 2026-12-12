# Disk quota failures and per-task timing

Use when tasks fail while writing (for example `OSError: [Errno 122] Disk quota exceeded`) or when comparing run times across array tasks. The assistant cannot run these commands: ask the user to run them and paste the output.

## Quota diagnosis

- Errno 122 means a quota, not a full disk. `df` shows filesystem free space only and cannot rule a quota out.
- Check user, group and fileset quotas separately; the plain user-level command can report no quota while a group or fileset limit is exceeded. On IBM Spectrum Scale the commands are `mmlsquota -u <user> <filesystem>`, `mmlsquota -g <group> <filesystem>` and `mmlsquota -j <fileset> <filesystem>`; on other systems ask for the site's equivalent (see `hpc-cluster-docs`).
- A soft limit with a running grace period becomes a hard limit when the grace expires, so a job that worked yesterday can fail today at a similar point.
- Do not repeat an earlier note that "there is no quota" without a fresh check; carried-over environment claims are unverified.

## Before submitting a long checkpointing array

1. Estimate checkpoint footprint per task times the number of tasks that can write at once, and compare it with the free quota (not `df`).
2. Plan a cleanup step for partial and leftover checkpoints of failed or losing models, and run it before a rerun.
3. A failure in a later wave at similar run time and equal file sizes points to a shared limit, not to the tasks.

## Per-task timing

Log finish times alone cannot show contention or waves. Ask for `sacct -j <id> --format=JobID,State,Start,End,Elapsed -X` (array tasks print as `<arrayjob>_<task>`) and compute elapsed per task before inferring a shared-time event or a slowdown.

For a job that loops over items (pairs, files, models), size the time limit from per-item time measured on the actual items (log timestamps or file mtimes), not from an earlier smaller run whose items were cheaper, and write finished items so a rerun resumes; run the collector as a separate dependent job so a timeout still leaves usable output.

A silent `du` on a huge tree may be a timeout or an error hidden by `2>/dev/null`; ask for `timeout 120 du -h --max-depth=1 <dir> 2>&1` so a failure is visible.
