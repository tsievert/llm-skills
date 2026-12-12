# Minimal reproduction and issue draft

## Contents

- Minimal reproduction
- Redaction checklist
- Sharing data with a maintainer
- Draft structure
- Repository-specific templates
- Filing (the user's step)

## Minimal reproduction

Follow the reprex principles (tidyverse reprex "do's and don'ts"): the smallest, simplest, built-in data possible; only the commands that need to run; no `rm(list = ls())`, no `setwd()` to a path only the author has, no masking of built-in functions, restore options and delete files you create, use `tempfile()`; include session info when versions might matter; run the code yourself so the output is real.

1. Start from the failing script and delete lines until removing anything more makes the problem vanish.
2. Replace real data with synthetic or tutorial data. Keep only the properties that matter (shape, dtype, missing values). Set a seed.
3. Run it in a fresh session or a fresh environment. R: `reprex::reprex(session_info = TRUE)` produces copy-ready output. Python: a single script run with an environment created from the pinned versions.
4. Confirm the failure reproduces (when the script calls an internal function directly, read its caller for state set up beforehand, and include a control case that must pass) and note the versions on which it does and does not (an older release that works is a strong, cheap clue; `git bisect` only if the user wants it).
5. Platform-bound code (fork versus spawn, OS-specific paths) needs a reproduction on the matching platform: check `wsl` or `docker` exist before promising one, otherwise isolate the failing primitive (for a pickling bug, `pickle.dumps` on the object) and state which part was not reproduced.
6. If it cannot be reduced, say so; a failing run on the user's data with a precise description is still useful, but the user decides whether the data may be shared.

## Redaction checklist

Remove or replace: tokens, passwords, API keys; user names; home and project paths; host and node names; email addresses; unpublished data and animal or subject identifiers; cluster account names. Check traceback lines and log headers, which often carry paths and hostnames. Environment variable dumps are never pasted whole.

## Sharing data with a maintainer

When a maintainer asks for data, config, scripts or example files:

1. **Measure, do not estimate.** Take the file list from the job or scan script that used the data and give the user `du`/`ls` blocks over exactly those files; the user decides whether the size is shareable.
2. **Stage with symlinks.** Build a staging tree of symlinks to the original files (no copy), plus the runner scripts and config, and pack it with `tar -h` so links are stored as content. Keep large optional files (videos) in a separate tar so the core package stays small.
3. **Clean before packing.** Delete `__pycache__`, `.pyc`, test output and shell history from the tree (or `tar --exclude`). Compiled Python embeds the full source path.
4. **Redact, then scan the result.** `bash scripts/leak_scan.sh <dir-or-tar> <terms-file>` (terms: user name, project folder, host, account, home path) greps every file type including binaries, flags caches and checks file names. Then read the `tar -tf` listing yourself before any upload.
5. **Add a checksum manifest** (`sha256sum`), a README with what each file is, and a disk-space check before packing. Run large packing and checksums as a batch job, not on the login node.
6. **State what was and was not tested** (for example a dry run of the runner with a stub, versus a real run on the cluster).

## Draft structure

Use the repository's template if it has one (see below). Otherwise:

```
Title: <function or area>: <observed behaviour> (version X)

What happened and what was expected (two or three sentences).

Steps to reproduce: <minimal script, numbered steps>

Environment: OS, language and package versions, install method, hardware if relevant.

Logs: first and last lines of the traceback in a code block.

Searched: links to the nearest existing issues and why they do not match.

Workaround, if any, and whether it was tested.
```

One bug per issue. State facts and uncertainty separately ("I did not test on version Y"). No speculation about the cause unless labelled as such.

## Repository-specific templates

Read the live template from the repository, not from memory:

```bash
gh api repos/OWNER/REPO/contents/.github/ISSUE_TEMPLATE --jq '.[].name'
gh api repos/OWNER/REPO/contents/.github/ISSUE_TEMPLATE/bug_report.yml --jq .content | base64 -d
gh api repos/OWNER/REPO/contents/CONTRIBUTING.md --jq .content | base64 -d
```

Checked 2026-11-26 (see `research/upstream-bug-report-ledger.md`): DeepLabCut has a form template (OS, version, engine, mode, device, description, steps, logs) with blank issues disabled and general questions routed to the image.sc forum; keypoint-MoSeq has no issue template, a CONTRIBUTING.md about pull requests and tests, and Discussions disabled.

## Form templates (YAML issue forms)

`gh issue create` documents `--template` only as starting body text and does not support YAML issue forms (open request cli/cli #5865, checked 2026-12-05), so `--body-file` bypasses the form: no dropdowns, required checkboxes, labels or attachments. Draft per form field instead: the same labels in the form's order, every field filled (placeholder only where truly unknown), no extra sections, required dropdowns and checkboxes stated. Show a field-by-field mapping and let the user paste it into the web form, which keeps the structure. Prefill by URL works only for fields with an `id`. If the user explicitly asks the assistant to file, say that a body-file issue is not a form submission and has no assignee or labels, never write "attached" for a file, and get approval of the final text first.

## Filing (the user's step)

Give the user the draft as text and the target repository URL. Options they can run themselves: the web form (`https://github.com/OWNER/REPO/issues/new/choose`), or
```bash
gh issue create --repo OWNER/REPO --title "TITLE" --body-file issue.md
```
(`--template NAME` and `--web` also exist). GitHub suggests up to three possible duplicates while the title is typed; the user should look at them. Save the draft with the `write` tool in the project or scratch folder, never in the public skills repo if it holds anything unredacted.
