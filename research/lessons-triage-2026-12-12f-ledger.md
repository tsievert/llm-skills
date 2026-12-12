# Lessons triage 2026-12-12 (sixth subset run: group K, openalex entries) research ledger

Generic wording only (public repo). Created 2026-12-12. Continues `lessons-triage-2026-12-12e-ledger.md`.
Subset run: no watermark move, no archiving. Group K = the 3 actionable `openalex` entries.

## Round 2026-12-12 AA: openalex boolean filters, code-repository search, helper operator

Entries covered: parenthesised AND between two `.exact` search filters returned zero rows silently; no way to find code repositories; an R helper used a null-coalescing operator before defining it. Outcome proposed: fix, add-note, reject.
Tier: A for the helper entry, B for the other two (upstream API behaviour claims; the first touches a quirks table with an earlier related row).

### Checklist

| Check | Status | Finding |
|---|---|---|
| Reproduction | done | live API, count only, keyed (key not printed): `title_and_abstract.search.exact:(vole OR voles)` 21,975 rows; `...:(predator OR odour)` 147,998; the two joined by a comma 820; the two joined as `field:(A) AND field:(B)` 0 with HTTP 200 and no message; one filter holding both groups as `field:(A) AND (B)` 820, and `field:((A) AND (B))` 820. `cites:<seed>,fulltext.search:github.com` returned 154 citing works. Base R 4.6.0 has `%||%` (`exists("%||%", baseenv())` TRUE) |
| Upstream (NEWS, docs, issues) | not applicable | behaviour reproduced against the live API; no documentation read, so the text states it as observed |
| CRAN or Bioconductor | not applicable | `openalexR` builds filters but the quirk is in the API |
| OpenAlex (method claim) | not applicable | API behaviour, no method claim |
| Skill text read | done | `api-quirks.md` lines 16-25 say the exact field supports parentheses and boolean syntax and that several `title.search` filters joined by `AND` return zero; it does not name `.exact` for that failure or give the working comma form for the exact field. `r-workflow.md` line 169 has the `cites:...,fulltext.search:` recipe and line 170 warns a full-text mention is not proof. No text about code repositories. `r-workflow.md` has no `%||%` definition (`abstract_text` helper only) |
| Cause behind the symptom | done | the existing row lists one failing form for one field; the same failure applies to every search field, which a general sentence prevents (AND between fields is a comma). The repository question had no recipe although a general one exists. The operator note is stale: base R has the operator since 4.4.0 |

### Sources

| Source | Status | Facts |
|---|---|---|
| live OpenAlex works API (counts only) | read | numbers above, 2026-12-12 |
| `openalex/references/api-quirks.md`, `r-workflow.md` | read | as above |
| the three entries | read | one project; two `general`/`unsure`, one `unsure` |

### Facts supported / claims with no source

Supported (observed on one day): a parenthesised group of one field AND a second `field:(...)` in the same filter value returns 0 silently; a comma between filters or a single filter value with `AND` between groups returns the intersection; full-text host search inside a citing set returns candidates. Not supported: that the zero result is documented API behaviour or stable.

### Proposal

- Boolean filters (169): fix, rung 1. In `api-quirks.md` replace the "several `title.search` filters joined by `AND`" sentence with a general one: joining two `field:(...)` filters with `AND` returns 0 rows without an error, in the stemmed and the `.exact` fields; use a comma between filters or one `AND` inside one filter value (both tested). Broader option: a helper that builds filters from term lists; not taken because the comma form is already simple.
- Code repositories (171): add-note, rung 1. One sentence by the full-text recipe in `r-workflow.md`: OpenAlex has no code field; try `fulltext.search:github.com` (or another host) within a citing set, then open the repository README, since reference lists match too. One report, low confidence, so kept short.
- Helper operator (172): reject. Base R 4.4.0+ defines `%||%`; the warning was a package built under a newer R, harmless. Broader option: add helper definitions to `r-workflow.md`; not taken, the snippets already define what they use.
