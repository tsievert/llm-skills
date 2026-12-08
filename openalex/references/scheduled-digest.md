# Scheduled digest of new OpenAlex results

Use when a script, run unattended on a schedule (cron, Slurm, Windows Task Scheduler), reports new works for a fixed query to a person or a platform (chat, social post, e-mail). For a one-off search or a saved alert in OpenAlex itself, use the main skill instead. Write the script with `httr2`; the building blocks below are the decisions that recur.

## Design

- **State file of seen IDs.** Keep one plain file (one OpenAlex ID per line, or a small CSV with ID and first-seen date) outside the repository. Report only IDs not in it, and append after a successful send, not before, so a failed run repeats rather than loses items.
- **Seed mode.** The first run would report everything the query matches. Provide a `--seed` switch that records the current matches in the state file without sending anything.
- **Bounded window.** Filter on both ends of the publication or creation date (`from_publication_date:` and `to_publication_date:`, or `from_created_date:`), for example the last 14 days. A broad keyword query can match hundreds of records in 60 days, so a one-sided window floods the first real run. Which date field applies, and the encoding rules, are in [api-quirks.md](api-quirks.md).
- **Cap with an overflow count.** Send at most N items (for example 10), ranked by a stated rule, and end the message with "and M more", where M counts the matches beyond the cap, so nothing is silently dropped. Record the overflow items as seen only if the user accepts that they are not shown.
- **Message limits.** Respect the target's length limit (truncate titles, not links), and send plain text unless the target needs markup.

## Credentials and tokens

- Read every credential from an environment variable (`Sys.getenv()`), never from the script, the state file, a log or the repository; check that it is set (`nzchar()`) and stop with a clear message without printing it. For the OpenAlex key see [setup.md](setup.md).
- If the target service limits logins per hour, cache its token (with expiry) in a file with user-only permissions outside the repository, and reuse it until shortly before it expires.
- Under a scheduler the environment differs from the interactive session: set the variables in the scheduler's own configuration (Task Scheduler action, crontab line, `sbatch` script) and test once from that context.

## Safe testing

1. **Dry run** (`--dry-run`): run the whole pipeline including the state-file read, print the message that would be sent, send nothing and do not update the state file.
2. **Test mode**: send to a private test target (own account, test channel) before the real one.
3. **Secret check on the outgoing text**: before sending, scan the message for the key names and for long token-like strings, and refuse to send if one is found.
4. Check the log of an unattended run for the first two scheduled executions; a script that exits 0 after sending nothing looks identical to success.

## Explain to the user

Say which window, cap and seed choices were made and why, and that the first scheduled run is the real test of the credentials and of the scheduler environment.
