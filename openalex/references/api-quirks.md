# OpenAlex API quirks (checked live)

Facts about how the API behaves, collected so they are in one place. Method (how to refine a query) is in
[query-refinement.md](query-refinement.md); code recipes are in [r-workflow.md](r-workflow.md). Re-test before
relying on one: the API changes. When a call fails, read the body: the 400 and 403 messages name the fix.

## Contents

- [Search fields and wildcards](#search-fields-and-wildcards)
- [Filters and dates](#filters-and-dates)
- [Building and sharing URLs](#building-and-sharing-urls)
- [Journal-quality filters](#journal-quality-filters)

## Search fields and wildcards

- `search=` is stemmed full text and does not support wildcards. `title_and_abstract.search.exact` supports full boolean
  syntax (`AND`/`OR`/`NOT`, parentheses, quoted phrases) plus wildcards (`*`, `?`, at least 3 literal characters before a
  wildcard, no leading wildcard). A wildcard in a stemmed field (`title_and_abstract.search`, `title.search`) returns
  HTTP 400 and the message names the exact field. `title_and_abstract.search.exact:"bank vole*"` returned 200 and
  matched more than the literal phrase.
- httr2 shows only "HTTP 400 Bad Request" by default. Use `req_error(is_error = \(r) FALSE)` and print
  `resp_body_string(resp)` for the real message.
- Boolean groups with `OR`/`AND` also work in the stemmed `title_and_abstract.search` and `title.search` (no wildcards).
  Boolean `AND`/`OR` belongs inside one filter value: two `field:(...)` filters joined by `AND` (stemmed or `.exact`)
  returned zero rows with HTTP 200 and no message (2026-12-12). For several concepts use one filter per concept
  (a comma is AND) or one value with `AND` between groups; both gave the same count.
- A loose `search=` sorted by `cited_by_count` returns off-topic, highly cited works. Prefer `title.search` over
  `fulltext.search` for method names; for follow-ups on a seed paper use `cites:<seed>` with `type:review`.
- OpenAlex has no code field. For code repositories try `cites:<seed>,fulltext.search:github.com` and read each
  README: reference lists match too.
- `type` and `is_paratext` are coarse (see "Detecting conference papers" in `r-workflow.md`).

## Filters and dates

- **Repeated filter keys intersect.** `type:article,type:review` returns 0. Put alternatives in one clause
  (`type:article|review`). `!` is allowed only at the start of an OR group (`type:!dataset|preprint`);
  `type:article|!review` returns 400.
- **`from_created_date` and `sort=created_date` return 403** on the free keyed tier (daily-sync feature, Member+ and
  Partner plans). `to_publication_date` and `from_publication_date` work.
- **`publication_date` can lie in the future** (thousands of works carried next-year dates), and records arrive late.
  Do not treat it as indexing time. For "new since last run" use a generous `from_publication_date` window plus a state
  file of already-seen IDs, and bound the window at both ends.
- `select` does not work together with `group_by` (HTTP 400).
- `meta.x_query.oql` in any response gives the canonical OQL of the filter query.

## Building and sharing URLs

- **Spaces in a hand-built URL string fail** (curl "Malformed input"), also when the string is wrapped in `I()`.
  Options that returned 200: pass the filter to `req_url_query()` with real spaces (it encodes them), encode by hand
  with `URLencode(x, reserved = TRUE)` and restore `|`, `(` and `)` (`%7C`, `%28`, `%29`), or write `+` for spaces in a
  hand-built URL.
- **`req_url_query()` escapes a literal `+` as `%2B`**, so a filter already written with `+` runs a different, wrong query
  (462 hits instead of 34386 in a test). Use real spaces or build the URL string yourself.
- **Never put `api_key` in a link or text shown to the user.** Build the request URL (with the key) and the public URL
  separately, and check the public text with `grepl(Sys.getenv("OPENALEX_API_KEY"), text, fixed = TRUE)` and a search for
  `api_key` before publishing. A keyless API link works for small queries (it shares a free daily budget). In markdown
  links percent-encode spaces and parentheses.
- Website search link: `https://openalex.org/q?oql=` plus the OQL (from `meta.x_query.oql`) with spaces as `+`. The user
  confirmed the format; the site returns 403 to scripts, so it cannot be tested automatically. Say so.

## Journal-quality filters

- `primary_location.source.listed_in:<list-id>` filters by source lists such as national journal ratings (`jufo-1` to
  `jufo-3`, `norway-1`, `norway-2`), `medline`, `doaj`, `cwts-core`; `GET /source-lists` shows all lists. Related filters:
  `primary_location.source.is_in_doaj`, `primary_location.source.is_core`, `is_retracted`.
- No predatory-journal or paper-mill flag was found. A union of lists plus `is_retracted:false` is a coarse proxy: lists
  lag for new journals, and the union drops some legitimate journals. A single national list (for example JUFO levels 2-3)
  is usually too strict. Count hits per list and sample what the union removes before applying it, and tell the user
  it is a proxy.
