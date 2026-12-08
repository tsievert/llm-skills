# ledger_check(): completeness check for the research ledger before the triage table is shown.
#   source("skill-feedback-triage/scripts/ledger_check.R")
#   ledger_check("research/<skill>-ledger.md", c("issue one", "issue two"))
# Each issue label must match (case-insensitive substring) the heading of a "## 2. Round ..." style section
# that has a "Tier: A" or "Tier: B" line, no "pending", and (tier B) a Checklist row for Reproduction,
# Upstream, CRAN and Skill text with a non-empty Status. Stops with all problems listed; returns TRUE invisibly.

ledger_check <- function(ledger, issues) {
  stopifnot(file.exists(ledger), is.character(issues), length(issues) > 0)
  lines <- readLines(ledger, warn = FALSE)
  starts <- grep("^## ", lines)
  ends <- c(starts[-1] - 1L, length(lines))
  problems <- character()
  for (issue in issues) {
    hit <- starts[vapply(starts, function(i) grepl(tolower(issue), tolower(lines[i]), fixed = TRUE), logical(1))]
    if (length(hit) == 0) {
      problems <- c(problems, sprintf("%s: no ledger section heading matches", issue))
      next
    }
    i <- hit[length(hit)]
    sec <- lines[i:ends[match(i, starts)]]
    tier <- regmatches(sec, regexpr("(?<=^Tier: )[AB]\\b", sec, perl = TRUE))
    if (length(tier) == 0) {
      problems <- c(problems, sprintf("%s: no 'Tier: A' or 'Tier: B' line", issue))
      next
    }
    if (any(grepl("pending", sec, ignore.case = TRUE)))
      problems <- c(problems, sprintf("%s: section still says pending", issue))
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
