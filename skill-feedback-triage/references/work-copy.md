# Work copy of the inbox

The assistant's R session is blocked from paths outside the project, so copy the inbox into a git-ignored folder
first with bash (lesson text is then never committed). Never `rm -rf` here: the permission layer blocks deletes of
content the assistant did not create, and a blocked command cancels the whole block it is in. Move an old copy
aside instead.

```bash
# a leftover copy re-triages already archived files, so move it out of the way
if [ -d .posit/assistant/lessons-work ]; then mv .posit/assistant/lessons-work "$PA_SCRATCH_DIR/lessons-work-old-$(date +%s)"; fi
mkdir -p .posit/assistant/lessons-work/inbox
cp ~/.posit/lessons/inbox/*.md .posit/assistant/lessons-work/inbox/    # *.md skips the processed folder
cp ~/.posit/lessons/usage.tsv .posit/assistant/lessons-work/
cp ~/.posit/lessons/dispositions.tsv .posit/assistant/lessons-work/ 2>/dev/null   # per-entry ledger; absent on the first run
ls ~/.posit/lessons/inbox/*.md | wc -l; ls .posit/assistant/lessons-work/inbox | wc -l   # counts must match
```

The R session cannot write to the system scratch directory either; any file R must read (for example an original copy for a before/after comparison) goes into the repo's git-ignored `tmp-examples/`, written by bash, and is deleted afterwards.

Remove the work copy once the run is archived the same way: `mv .posit/assistant/lessons-work "$PA_SCRATCH_DIR/lessons-work-done"`, in its own command, which leaves the project clean. Variant-named leftovers (for example `lessons-work2`) are not touched by the first command: check what they contain, then move them only with the user's approval.

The ledger copy-back (`cp .posit/assistant/lessons-work/dispositions.tsv ~/.posit/lessons/dispositions.tsv`) must use bash: `file.copy()` from the R session is blocked. A recheck after archiving needs a fresh work copy first (the folder is moved away at archive time; copy the dispositions in again).

Hand-off notes and pasted command blocks follow the same rule: no `rm -rf` of an existing folder, and any deletion or move in its own command.
