# ledger_check(): completeness check for the research ledger before the triage table is shown.
#   source("skill-feedback-triage/scripts/ledger_check.R")
#   ledger_check("research/<skill>-ledger.md")                                  # every "## ... Round ..." section
#   ledger_check("research/<skill>-ledger.md", c("issue one", "issue two"))     # only sections whose heading matches
# Each section must be a level-2 ("## ") heading with a "Tier: A" or "Tier: B" line, no "pending" anywhere in
# it, and (tier B) a Checklist row for Reproduction, Upstream, CRAN and Skill text with a non-empty Status.
# Run it again after any round added later. Stops with all problems listed; returns TRUE invisibly.

ledger_check <- function(ledger, issues = NULL) {
  stopifnot(file.exists(ledger), is.null(issues) || is.character(issues))
  lines <- readLines(ledger, warn = FALSE)
  starts <- grep("^## ", lines)
  ends <- c(starts[-1] - 1L, length(lines))
  if (is.null(issues)) {
    issues <- sub("^## +", "", lines[starts])
    issues <- issues[grepl("Round", issues, fixed = TRUE)]
    if (!length(issues)) stop("ledger_check failed:\n- no level-2 ('## ') heading containing 'Round' found", call. = FALSE)
  }
  problems <- character()
  for (issue in issues) {
    hit <- starts[vapply(starts, function(i) grepl(tolower(issue), tolower(lines[i]), fixed = TRUE), logical(1))]
    if (length(hit) == 0) {
      deeper <- grepl("^#{3,} ", lines) & grepl(tolower(issue), tolower(lines), fixed = TRUE)
      problems <- c(problems, sprintf("%s: no level-2 section heading matches%s", issue,
        if (any(deeper)) " (a deeper heading matches: use '## ')" else ""))
      next
    }
    i <- hit[length(hit)]
    sec <- lines[i:ends[match(i, starts)]]
    tier <- regmatches(sec, regexpr("(?<=^Tier: )[AB]\\b", sec, perl = TRUE))
    if (length(tier) == 0) {
      problems <- c(problems, sprintf("%s: no 'Tier: A' or 'Tier: B' line", issue))
      next
    }
    bad <- grep("\\bpending\\b", sec, ignore.case = TRUE, perl = TRUE, value = TRUE)   # whole word only
    if (length(bad))
      problems <- c(problems, sprintf("%s: section contains the rejected word in %d line(s), first: \"%s\"", issue, length(bad), substr(trimws(bad[1]), 1, 80)))
    if (tier[1] == "B") {
      for (chk in c("Reproduction", "Upstream", "CRAN", "Skill text")) {
        row <- grep(paste0("^\\|\\s*", chk), sec, value = TRUE)
        cells <- if (length(row)) trimws(strsplit(row[1], "|", fixed = TRUE)[[1]]) else character()
        status <- if (length(cells) >= 3) cells[3] else ""
        if (!nzchar(status) || grepl("^(done / not|<)", status))
          problems <- c(problems, sprintf("%s: tier B check '%s' has no status", issue, chk))
      }
    }
  }
  if (length(problems)) stop("ledger_check failed:\n- ", paste(problems, collapse = "\n- "), call. = FALSE)
  invisible(TRUE)
}
