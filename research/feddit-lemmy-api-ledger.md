# feddit.org (Lemmy) API feasibility ledger

## Requirements

| # | Requirement | Date |
|---|---|---|
| 1 | Check whether feddit.org Lemmy has an API usable from R; assess automatic posting via cron. No account yet; create one if feasible. | 2026-11-30 |

## Facts (live checks, unauthenticated GET, httr2)

| Check | Result |
|---|---|
| `GET https://feddit.org/api/v3/site` | 200 JSON |
| `GET /nodeinfo/2.1.json` | Lemmy 0.19.21 |
| `GET /api/v3/community/list?type_=Local` | 200 JSON, public |
| Registration | `RequireApplication`, captcha enabled, email verification off; application question asks for German/English text and a bot-filter answer |
| Rate limits (site settings) | post 50, register 2 (per rate-limit interval; interval not recorded) |
| Login/post endpoints | NOT tested (no account). From Lemmy 0.19 API: `POST /api/v3/user/login` -> jwt, `Authorization: Bearer`, `POST /api/v3/post` {name, community_id, url?, body?} |

## Sources

| Source | Status |
|---|---|
| https://feddit.org/api/v3/site | read (live) |
| https://raw.githubusercontent.com/LemmyNet/lemmy-js-client/main/src/types/CreatePost.ts | read; main branch is newer than 0.19 (has tags, scheduled_publish_time_at), so field list may differ on 0.19.21 |
| https://lemmy.world/post/1860512 (bot rules, other instance) | read; indicative only: mark as bot in bio and flag, owner contact in bio, post only with community-owner permission, no spam |
| https://join-lemmy.org/api/ | blocked (404) |
| feddit.org's own bot policy | not found; open item (ask support@feddit.org or check the instance's rules post) |
| Search hits about "Feddit" bot runners (feddit.dabblelabs.uk) | skipped: unrelated service |

## Part 2: weekly post of new OpenAlex results (tested 2026-11-30, keyed API, vole test query)

| Check | Result |
|---|---|
| `from_created_date` filter | HTTP 403: part of "daily sync", Member+/Partner plans only |
| `sort=created_date:desc` | HTTP 403, same reason |
| `from_publication_date` + `sort=publication_date:desc` | works (60 hits since 2026-11-01, 17 since 2026-11-23) |
| Date reliability | publication_date can lie in the future (seen 2026-12-07, 2027-05-04) and records appear late, so a date window alone misses or repeats items |
| Noise | an unrelated computer-science paper matched the plain `vole OR Myodes` query; a figshare DOI (dataset-like) passed the type filter; the repo exclusion from `openalex-alerts-ledger.md` is needed |
| Design chosen | state file of already-posted OpenAlex IDs; query a generous window (e.g. last 60 days), post IDs not in state, append them after a successful post |
| Alternative | OpenAlex saved-search email alerts (already exist for the user) cannot be read via a feed from R; not tested further |
| Lemmy limits | title max 200 chars, body about 10000 chars (Lemmy defaults, not verified on feddit.org); 1 post of ~20 links fits |

## Part 3: query tuning for human male infertility (2026-12-01, 90-day window, repositories excluded as in the alerts ledger)

Core = "male infertility" OR "semen quality" OR "sperm quality" OR "sperm count" OR oligo-/azoo-/astheno-/teratozoospermia OR varicocele OR "male factor".

| Variant | Hits 90 d | Finding |
|---|---|---|
| A core only | 1245 | many livestock and rodent studies |
| B core NOT animal terms | 729 | animal terms (rat, mice, bull, boar, ram, rabbit, cattle, fish, cryopreservation ...) remove most livestock/rodent items |
| C core AND human terms | 871 | human terms (men, patients, couples, clinical, IVF, ICSI ...) alone remove little |
| D core AND human NOT animals | 674 | mostly relevant; noise: general fertility/ovulation, a grant note, a splicing-tool paper, a VR radiology trial; lost a few human items that mention mice |
| E D + primary_topic T10116\|T13242\|T11069 | 412 | cuts noise but also drops relevant items (pharmacoeconomics of male infertility, azoospermia case reports, LLM readability study) |
| F human NOT animals + same topics (no core terms) | 813 | floods with testicular cancer; rejected |

Volume of D per 7/14/30 days: 34/78/203; with article|review only 31/68/179; E 21/45/119.
Repository-type sources still in D (preprints.org, bioRxiv, Research Square): 8 of top 100; `primary_location.source.type:!repository` removes them (33 vs 34 per week).
Subfield "Reproductive Medicine" holds 460 of 674 D hits; topic "Sperm and Testicular Function" 399.
`type` given twice in one filter: not verified how OpenAlex merges it.

### Part 3b: topic-based options (2026-12-01)

- Topics found: T10116 Sperm and Testicular Function (399 of 674 D hits as primary topic), T13242 Male Reproductive Health Studies, T11069 Testicular diseases (mostly testicular cancer), T11156 Reproductive Health and Technologies, T10364 Reproductive Biology and Fertility. Subfield Reproductive Medicine = subfields/2743 (460 of 674 D hits); field Medicine = fields/27 (577 of 674).
- Subfield or field restriction on top of D removes about 100-214 hits, most of them relevant (toxicology, genetics, microbiome, plastics, glycoproteomics of human semen). Rejected as a filter; fine as a ranking or section split.
- Primary topic T10116|T13242 only, no text terms: 575 hits, adds basic-science, contraception and men's-health items; testicular-cancer flood when T11069 is included.
- `topics.id` (any topic, not only primary) with wildcards needs `title_and_abstract.search.exact` (wildcards with the stemmed field return HTTP 400); exact version gave 728 hits incl. testicular cancer papers.
- `search=` plus `sort=relevance_score:desc` behaves as AND of all words (6 hits in 7 days), not a useful ranking.
- Noise in D is small (VR radiology trial, splicing tool, grant note); volume, not noise, is the issue (34 per 7 days).

### Part 3c: "cryopreservation" as animal term (2026-12-01)

- With the term: 675 hits in 90 days; without: 701. Of 32 hits that mention cryopreservation, freezing or cryodamage and no other animal term, about 30 are human (oncofertility, micro-TESE, human sperm freezing, ICSI with frozen sperm); 1-2 are non-human (marmoset). Term removed from the script's animal list; the post wording updated.
- Remaining ideas: add "marmoset" or a primate term only if primate papers show up.

### Part 3d: TESE/TESA and keyword discovery (2026-12-01, 180-day window, journal articles/reviews)

- Bare `TESE` matched 1756 unrelated records (Portuguese "tese" = thesis), `TESA` 23 unrelated, `PESA OR MESA` 940, `NOA` 452. They must be combined with AND (sperm OR spermatozoa OR azoospermia OR testicular OR testis OR semen). Phrases only: 21 new hits per 180 days, nearly all relevant (surgical sperm retrieval, AZFb, ICSI with testicular sperm). Implemented in the script (`retrieval_terms`, `retrieval_abbrev`).
- Human-context requirement removes 120 of 1355 core hits in 180 days: mostly animal/fish/insect studies (correct) but about 25 are human (varicocele treatment in German/Spanish/Portuguese, NOA genetics, exposure studies). Replacing it with an extended animal list (pig, feline, camel, donkey, quail, fish species, bee, primate, ...) gave 1282 vs 1235 hits, +47 of which about half relevant; not implemented, awaiting decision.
- Candidate additions with good precision: "infertile men/males", "vasectomy reversal", vasovasostomy, vasoepididymostomy (6 per 180 days, relevant), "sperm DNA fragmentation" (41, mixed: mostly relevant but includes female/ART review items).
- Poor precision, not added: "semen analysis", "sperm motility", "sperm concentration", "semen parameters" (+human terms: 189 hits, female infertility/Ayurveda case reports, unrelated), spermatogenesis (77, mouse/human mix), hypogonadism (395), Klinefelter (71, paediatric/genetic case reports), erectile dysfunction (564), varicocelectomy (anaesthesia papers), "male fertility" (plant biology), vasectomy as contraception.
- Unique contribution of current core terms (hits matched only by that term, 180 d): male infertility 235, azoospermia 93, sperm quality 72, semen quality 55, sperm count 41, asthenozoospermia 9, teratozoospermia 8, oligozoospermia 7. "sperm quality" alone pulls in general fertility-decline commentary.
- Persistent noise in the newest 60 hits: a kidney-transplant vein graft, a VR radiology trial, a COPD paper, a toxicology network study.

### Part 3e: implemented query (2026-12-01)

- Script now: (core terms OR "infertile men/males/male" OR vasectomy-reversal terms OR TESE/TESA phrases OR abbreviation AND sperm word) NOT (55 animal terms), no human-context requirement. Dry run, 7-day window: 51 new (31 core-topic, 20 other) versus 34 before; female-infertility papers (PCOS, scoping review) now leak into "Other matches" because the human-context clause is gone.
- Animal terms removed from the list because they remove human papers: fish (FISH assay, diet), cat/cats (catalase CAT, CatSper), turkey (country), bee/bees (propolis), primate(s), horse(s) ("trojan horses"), buffalo. Replaced by specific terms (zebrafish, "fish sperm", teleost, aquaculture, broodstock, honeybee, feline). Terms with no unique yield (hit only alongside another animal term) were pruned from 97 to 55; pruned list gave 1384 vs 1376 hits on 180 days (one extra, an oryx paper, fixed by adding oryx/ibex).
- Website link format confirmed by the user: `https://openalex.org/q?oql=<OQL with spaces as +, quotes %22>`; script builds it from `meta.x_query.oql` with parentheses percent-encoded for Markdown. Not testable from a script (site returns 403). API link and OQL text moved to the first comment (about 9300 characters, near the 10000 limit; script aborts above 9500).

### Part 4: first comment dropped; journal-quality signals in OpenAlex (2026-12-01)

- User decided the first comment is no longer needed because the openalex.org link shows the query; script no longer posts a comment (the API link and OQL text are gone from the post).
- OpenAlex has no paper-mill or predatory flag and says it keeps no deny list (https://help.openalex.org/data/sources.md). It does have `listed_in` on sources (filter on works: `primary_location.source.listed_in:<list-id>`) with national/other lists: jufo-1/2/3 (Finnish Publication Forum), norway-1/2, medline, doaj, cwts-core, doyens, erih-plus, vabb-shw, anvur, poland-N, abdc, and others (list at https://api.openalex.org/source-lists). Also `is_in_doaj`, `is_core`, `is_oa`, `is_high_oa_rate`, source `summary_stats` (h-index, 2yr mean citedness), work-level `is_retracted`. JUFO's own REST API (https://jufo-rest.csc.fi/v1.1/) has level 0-3, Norway/Denmark level and a "Predator" flag per ISSN (documented in the VIRTA wiki, sample record shows "Predator":"0"); not tested against OpenAlex data.
- Effect on the bot query, 30 days, 210 hits: jufo-1..3 104, jufo-2..3 only 10, norway-1/2 135, jufo or norway 142, medline 98, doaj 88, cwts-core 165, union of all of these 175. 14 days: 93 -> 74 with the union. The 19 dropped were mostly regional or low-visibility journals (Ayurveda, "International Journal of ...", Vietnamese and Russian journals) plus a few legitimate ones (EMC Urologia, Journal of Pediatric Endocrinology and Diabetes). JUFO>=1 alone would also drop legitimate Frontiers journals, Human Reproduction Open, Archivio Italiano di Urologia e Andrologia (list coverage lags).
- Retracted works matching the query in 365 days: 1 (`is_retracted:true`).

## Open items

- Find feddit.org's rule on bots and on target-community permission.
- Test login + post once an account exists (use `req_auth_bearer_token`, credentials from environment variables, never in files).
- Check the 0.19.21 post fields against a live `POST /api/v3/post` (or the Lemmy 0.19 source) before relying on newer fields.

## Log

- 2026-11-30: probed read endpoints, site settings and rate limits; no login tested.
