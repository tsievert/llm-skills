# Lessons triage 2026-12-08 (DeepLabCut issues 5, 6, 7 of the 2026-12-07 provisional table)

Continues `lessons-triage-2026-12-07-ledger.md`. Scratch env: uv venv, CPU torch, `deeplabcut==3.0.3` (latest release 2026-11-27; 3.0.2 2026-09-23).

## Research rows

| Issue | Entries | Check | Result | Status |
|---|---|---|---|---|
| 5. `cspnext_s` bottom-up evaluation TypeError | 266 | Upstream issues (GitHub search API, keyless): quoted error text, `prune_paf`, `evaluate_network`, PAF + cspnext: 0 matching issues; only PR 2813 (adds PAF pruning, Dec 2024) | no existing issue found | done |
| | | Source read (main + installed 3.0.3): `evaluate_snapshot` prunes only for `DLCRNetHead`; `compute_within_between_paf_costs` does `model.get_predictions(outputs)["bodypart"]["preds"][0]["coordinates"]`. `PartAffinityFieldPredictor.forward` early return (no heatmap peak above 0.01 in an image) sets `preds = ([dict(coordinates=[[]], costs=[])],)`, a tuple holding a list, while the normal path returns a list of dicts | shape mismatch in the empty-peaks branch | done |
| | | Reproduction (synthetic multi-animal config, `PoseConfig.build`, `cspnext_s` and `resnet_50`, both resolve to `DLCRNetHead` + PAF predictor, random weights): normal path `preds[0]` is a dict; with all heatmaps forced below threshold `preds[0]` is a list and `preds["coordinates"]` raises `TypeError: list indices must be integers or slices, not str` (exact message of the entry) | reproduced | done |
| | | Why `cspnext_s` and not `_m/_x`: likely a weak model with at least one training/test image without any peak; not verifiable without the user's weights | unverified | not possible (needs model) |
| | | CRAN: n/a (Python). OpenAlex: n/a (not a method claim) | | n/a |
| 6. DLC script and orchestrator pitfalls | 334 | Source (3.0.3): model folder paths built from `cfg["iteration"]` (`auxiliaryfunctions.py`) | supported | done |
| | 338 | Source (3.0.3): `create_labeled_video(overwrite=False)` skips existing outputs (`make_labeled_video.py` lines 774, 790); skill row 9 covers only `analyze_videos` | supported | done |
| | 335 | Windows `os.symlink` needs a privilege (WinError 1314); skill silent | known OS behaviour, not reproduced | not repeated |
| | 336, 337, 340, 341 | cluster run pending / no ffmpeg locally / generic scripting | not checkable here | needs cluster |
| 7. Choose the export the manuscript reads | 332 | Skill text read: `benchmark-interpretation.md` has no rule on which export to rank | gap, single report, `generality: unsure` | done |

## Outcomes (user approved 2026-12-08)

- 266: fix (bullet in `deeplabcut-hpc/references/pitfall-details.md` section 12). 338, 334, 335: add-note in section 14, merged into the existing `create_labeled_video` bullet plus two bullets. 336, 337, 340, 341, 332: park. Patch gate: `pitfall-details.md` `rework-or-defer`, deferral accepted by the user (reason: small file, merged bullets, no contradiction).
- Standalone repro `repro_paf.py` (fresh process, torch 2.15.0+cpu, Python 3.12.14, deeplabcut 3.0.3): prints dict for the normal path, list for the no-peak path, then the TypeError. DLC bug form read from the repo (`bug_report.yml`, checked 2026-12-08): fields OS, DLC version, engine, mode, device, description, steps, logs, anything else, code of conduct.
- Upstream issue draft saved in the assistant scratch folder only (not in the repo); user files it.

## Filing (user asked the assistant to file, 2026-12-08)

- Self-contained script (control passes; no-peak case fails; early return fixed to `[dict(coordinates=[[]], costs={})]` passes). A fix that only unwraps the tuple fails next with `AttributeError: 'list' object has no attribute 'items'` because `costs` is a list. Filed with `gh issue create --body-file` (form headings reproduced in the body; no form submission, no assignee or labels): https://github.com/DeepLabCut/DeepLabCut/issues/3641. Body disclosed AI assistance in "Anything else". Scratch env and files remain in the assistant scratch folder.

## Open items

- Entry 266 is still unconfirmed on the user's weights (whether an image without a peak exists). `lint_skills()` run; `skills-ref validate` not run.
