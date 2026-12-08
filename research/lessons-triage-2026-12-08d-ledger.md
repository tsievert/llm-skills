# Lessons triage 2026-12-08d (issues A and E of the 34-entry inbox)

## Requirements

| # | Requirement | Date |
|---|---|---|
| 1 | User chose issues A (kappa scan guidance) and E (archive-checklist subset variant, with rework) for full gates | 2026-12-08 |

## Research rows

| Issue | Entries | Checked | Result |
|---|---|---|---|
| A1. Duration plateau then rise | 176, 180 | read workflow.md Kappa section lines 128-136 | 180 supersedes 176 (probe showed no ceiling). Line 135 already says duration can stay flat over decades then jump and a single-seed scan misleads: already-present for the plateau point; keep only the "plateau from few seeds is weak evidence" wording if missing |
| A2. In-band seed share per kappa | 181 | same section | not present; the fraction of seeds in the duration window drives scan cost; estimate it per candidate kappa from about 10 seeds before a large scan: add-note (merge into line 135) |
| A3. Pilot deletes fits | 177 | same section | not present; decide structural comparisons before deleting, keep a small reference set or labels: add-note |
| A4. Pilot and production share kappa and seed | 179 | low confidence, not confirmed by the user | check identical-label pairs (NMI 1) before all-pairs agreement: park or fold into A3 as one clause |
| E1. Large-inbox subset needs its own final table | 594 | triage-method.md lines 48-56; fix commit 66416f4 at 13:55 on 2026-12-08, session file 135255 started before it | already-present |
| E2. Archive checklist has no subset variant | 610, 621 | read archive-checklist.md; only "partial close-out" (no archive) exists; 621 repeats 610 | not fixed earlier: fix; text proved insufficient, so a structure rung (variant table) |
| E3. Rework approval vs inventory | 622 | rework.md step 5 says approval in the triage table or AskUser, but also "show the inventory"; ambiguous | fix: wording |

## Target scan and patch gate

- keypoint-moseq/references/keypoint-moseq-workflow.md: 30.5 KB, 13 edits, deferred twice: rework-or-defer. Scope proposed: the Kappa section only (lines 128-136), not the 30 KB file.
- skill-feedback-triage/references/archive-checklist.md: 3.6 KB, 9 edits, deferred 3 times: rework-or-defer, rework proposed.
- skill-feedback-triage/references/rework.md: rework-or-defer (5 edits); the single clause for E3 is a patch inside the same run's scope.

## Log

- 2026-12-08: second subset run, research rows and patch gate done, table pending approval.
