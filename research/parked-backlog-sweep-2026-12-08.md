# Parked backlog sweep, 2026-12-08

One-off sweep of 49 parked lesson entries after the 45-day expiry rule (gate 5) was added. None reached 45 days
(oldest 34, clock from lesson date). Tier A research: three read-only subagents (one per skill group) grepped and
read the target skill text and `HISTORY.md` per entry. Entry numbers are valid for this run only; the entries are
identified by title in the triage table.

## Requirements

| # | Decision | Date |
|---|---|---|
| 1 | Sweep all 49 parked entries now, ignoring the 45-day threshold | 2026-12-08 |

## Results (verdicts from the subagent review; each cited text was reported with file and line)

| Verdict | Count | Proposed outcome |
|---|---|---|
| fixed | 3 | already-present |
| obsolete or misfiled | 2 | reject |
| partly or open, general, cheap note | about 33 | add-note / fix after approval |
| recurrence pairs | 7 pairs | fix |
| unverified, needs the user's cluster | 2 | needs-info |

## Open research items

- Per-fix reads of the target section before editing (grep misses paraphrases).
- No fix applied yet; waiting for the user's choice on the triage table.

## Log

- 2026-12-08: work copy made (33 files, ledger 1360 lines), `parked_age()` clock changed to the earlier of park
  date and lesson date because earlier re-parks had reset every ledger park date to 2026-12-08.
