# CRLF and other Windows-origin script problems

## Contents

- Symptoms
- Finding and fixing CRLF
- Detecting it reliably in Git Bash
- Preventing it
- Related script-writing traps

## Symptoms

`sbatch: Batch script contains DOS line breaks`, `bad interpreter: /bin/bash^M`, or odd syntax errors on the cluster. CRLF often affects several file types at once (shell, Python, yaml, json). `scripts/check_sbatch.sh` flags CRLF in a job script.

## Finding and fixing CRLF

```bash
grep -rlIU $'\r' --include='*.sh' --include='*.py' --include='*.yaml' --include='*.json' .
sed -i 's/\r$//' <files>
chmod +x <scripts>        # restore the executable bit if it was lost
```

The edit tool turns a whole LF script CRLF on any edit (the write tool keeps LF), and `bash -n` still passes. The repo's `normalise-eol-hook.sh` strips CR from `.sh`, `.sbatch` and `.slurm` files after each edit or write in any project; without the hook, run `file` after every edit (alternative fix `sed -i 's/[[:cntrl:]]$//'`). If a multi-line replace in an editing tool reports "string not found" on a Windows-origin script, suspect CRLF, and run `file` after tool edits to catch mixed endings.

## Detecting it reliably in Git Bash

Plain `grep -c $'\r'` and `cat -A` can report zero carriage returns on CRLF files there. `grep -U` counts them, and so does `file`; use one of those in any script or test that detects CRLF.

## Editing CRLF files with sed from Git Bash

`sed -i` patterns containing `\r` do not match CRLF files, and an unquoted backslash path (for example `$PA_SCRATCH_DIR` on Windows) makes copies and edits silently do nothing. Recipe: quote every path and use forward slashes; `tr -d '\r' < f > "$tmp/f.lf"`; edit the LF copy; convert back with `sed 's/$/\r/'`; then `diff` against the backup and run `file` on the result. Always diff after a scripted edit. In an editing tool, anchor a match on a single line: a multi-line `old_string` can fail on CRLF.

## Preventing it

Set `*.sh text eol=lf` (and the other script types) in `.gitattributes` so the working copy is LF.

## Related script-writing traps

- A large bash heredoc can silently truncate a script; the only sign may be the shell warning "here-document delimited by end-of-file", so check the last lines.
- Quoting `$'\r'` or backslash sequences through `sed`/`awk` fails silently: change such lines with the edit tool and recheck with `grep -U`.
- Slurm reads `#SBATCH` lines from the content, so a `.slurm` or other extension should not matter (cause of one "did not work" report not established); name batch scripts `.sh` and run `file script.sh` to rule out CRLF.
