# Rework: restructuring instead of patching

Contents: when to use it, why a gate, steps, scripts, verify, limits.

A `rework` is an outcome for a target (section, reference file, script or mechanism) whose design is the
problem: repeated small patches, a recurring issue after a text fix, contradictions, or a topic with three
or more bullets that overlap. It is its own change (own commit), never mixed with routine fixes. Triggers
are in [triage-method.md](triage-method.md) ("Target scan"). Record the entries as `fix` in the dispositions
ledger.

## Why it needs a gate

Appending is cheap; deleting is risky because the reason a rule exists is often gone. A rewrite that drops
rules silently brings old failures back, and a rewrite without a standing prune habit regrows. The gate
therefore makes the rule list and the rationale explicit before anything is deleted.

## Steps

1. **Read the whole target** and its history (`git log -p -- <file>`, prior triage ledgers, `HISTORY.md`). Check
   `rework-log.tsv` and recent commits first: the target may already have been reworked, which makes earlier
   deferral rows stale (`patch_gate()` ignores them once a rework is logged).
2. **Rule inventory.** List every rule, caveat and example in the target as a numbered table: rule, why it
   exists (entry, ledger row or commit if known, else "unknown"), keep / merge / move / drop.
   "Unknown" rationale means keep or move to a reference, not drop, unless the rule is clearly wrong.
   Save an original copy with `bash` into the git-ignored `tmp-examples/` (R cannot read the system scratch
   directory) and delete the named files afterwards with `rm -f`.
3. **Name the underlying design problem** (one sentence) and the new shape (headings, decision table,
   checklist, script, lint check). Prefer the higher rungs of the fix ladder in `triage-method.md`.
4. **Net size does not grow** for a SKILL.md (budget 12,000 bytes, not 12 KB); detail moves to `references/`,
   never into more SKILL.md lines. Record `file.size()` before the first edit, measure after each edit batch
   (an added pointer line is enough to break the rule), and reread every line a size-driven trim changed.
5. **Show the user** the inventory table and the new shape before editing. Approving a `rework` row in the triage
   table covers the decision to rework. A compact inventory (rule, keep/merge/move/drop) inside the final table
   counts as shown when the rework touches one script or at most two references under 5 KB each; any larger
   rework shows the inventory (in the reply with the table, or `AskUser`) and waits for confirmation before the
   first edit. A build may deviate from the confirmed inventory only to keep a rule; state it in the reply and ledger.
6. **Write the new text** without provenance. Put the rule inventory and rationale in the ledger under
   `research/`, not in the skill.
7. **Cover the whole skill**, not only the file that triggered it: run `usage_churn_files(skill)`
   (`scripts/churn.R`) and list every `candidate` file in the inventory as keep, rework now or defer with a reason.

## Scripts

For a script, also list non-function top-level objects (regex vectors, column lists) and stateful objects
(environments, options) separately, since a split can break load order or duplicate state. Count name
references with lookarounds (`(?<![A-Za-z0-9_.])name(?![A-Za-z0-9_.])`, `perl = TRUE`), not `\b`: a word
boundary never matches before a dot, so dot-prefixed helpers look unused.

## Verify

Append one row per reworked file or folder to `rework-log.tsv` (date, commit, target) right after the rework commit
(the hash does not exist before it), as a follow-up commit, so the churn ranking stops listing the skill until it
is edited again.

`lint_skills()`, `uvx --from skills-ref agentskills validate <dir>`, `check_skill_links()` if related-skills
sections changed, re-run any reproducible original failure and any changed script. Compare the new text
against the inventory: every `keep` and `merge` rule is still findable. State what was not tested.
Per the standing rule, do not call it ready while errors remain.

## Limits

At most one or two reworks per triage run, set in `patch_gate()` and explained in [patch-gate.md](patch-gate.md), which
also says what to do once the limit is used. A rework costs more than a patch, which is the point: it replaces
several future patches.
