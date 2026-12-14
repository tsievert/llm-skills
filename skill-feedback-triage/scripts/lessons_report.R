# lessons_report.R -- per-run listings: overview, validation, actionable entries, status counts (loaded by read_lessons.R).

# `hide`: the reserved pseudo-skill and built-in skills have no folder here; pass character(0) to list them.
lesson_overview <- function(lessons, usage = NULL, hide = c("new-skill", builtin_skills)) {
  skills <- sort(setdiff(unique(c(lessons$skill, if (!is.null(usage)) usage$skill)), hide))
  types <- c("bug", "missing-guidance", "outdated-fact", "user-correction",
             "env-difference", "worked-well", "use-case", "new-skill-suggestion")
  res <- data.frame(skill = skills, stringsAsFactors = FALSE)
  if (!is.null(usage)) {
    res$loads <- as.integer(table(factor(usage$skill, skills)))
    res$sessions <- vapply(skills, function(s) length(unique(usage$session[usage$skill == s])), 1L)
    res$projects <- vapply(skills, function(s) length(unique(usage$project[usage$skill == s])), 1L)
  }
  res$entries <- as.integer(table(factor(lessons$skill, skills)))
  for (t in types) res[[t]] <- as.integer(table(factor(lessons$skill[lessons$type %in% t], skills)))
  res[order(-res$entries), ]
}

builtin_skills <- c("create-skill", "import-instructions", "posit-products", "predictive-modeling-python",
                    "predictive-modeling-r", "quarto-authoring", "r-package-development", "report",
                    "self-knowledge", "shiny-bslib", "shiny-bslib-theming", "snowflake")

# Skips entries already closed in the ledger (when `status` is present) and entries about built-in
# skills that have no folder in this repo (nothing to fix here; triage rejects them).
lesson_problems <- function(lessons, builtin = builtin_skills) {
  if ("status" %in% names(lessons)) lessons <- lessons[lessons$status != "closed", , drop = FALSE]
  lessons <- lessons[!lessons$skill %in% builtin, , drop = FALSE]
  types <- c("bug", "missing-guidance", "outdated-fact", "user-correction", "env-difference",
             "worked-well", "use-case", "new-skill-suggestion")
  bad <- function(cond, why) if (any(cond, na.rm = TRUE)) data.frame(file = lessons$file[cond %in% TRUE],
                                                                      skill = lessons$skill[cond %in% TRUE],
                                                                      title = lessons$title[cond %in% TRUE],
                                                                      problem = why, stringsAsFactors = FALSE)
  rbind(# checked first: everything else about an unparsed file is a downstream symptom of this
        if ("parsed" %in% names(lessons))
          bad(!lessons$parsed, "no \"## skill: title\" heading found; file does not match the skill-lessons template (read manually)"),
        bad(!lessons$type %in% types, "type missing or not in the allowed list"),
        bad(is.na(lessons$symptom) | !nzchar(lessons$symptom), "no symptom"),
        # use-case entries describe usage, not a claim, so confidence is optional there
        bad(!lessons$confidence %in% c("high", "medium", "low") & !(lessons$type %in% "use-case" & is.na(lessons$confidence)),
            "confidence invalid"),
        bad(is.na(lessons$title) | !nzchar(lessons$title), "no title"),
        # "new-skill" is the reserved pseudo-skill name for new-skill-suggestion entries and
        # by design has no folder yet; don't flag it as a missing/unknown skill
        if ("known_skill" %in% names(lessons))
          bad(!lessons$known_skill & !(lessons$type %in% "new-skill-suggestion" & lessons$skill %in% "new-skill"),
              "skill folder not found in the repo"))
}

# New entries split into actionable and note-only (use-case, worked-well), plus the other statuses,
# so the "new" count can be reconciled with what the user expects to be open.
# Entries that need a decision: status new or needs-info, excluding note-only types. Matches the
# "new (actionable)" count of status_summary() (plus needs-info).
actionable <- function(lessons) {
  lessons[lessons$status %in% c("new", "needs-info") & !lessons$type %in% c("use-case", "worked-well"), , drop = FALSE]
}

# Print entries in batches so one call stays under the tool output limit (about 17 KB):
#   lesson_print(actionable(L), from = 1)   then   from = 13, ...
#   S/R/C lines are cut at `chars` (default 300); raise it, e.g. chars = 1000, before a final outcome.
lesson_print <- function(lessons, from = 1, n = 12, chars = 300) {
  rows <- seq_len(nrow(lessons))
  rows <- rows[rows >= from][seq_len(min(n, sum(rows >= from)))]
  cut <- function(x) substr(gsub("\\s+", " ", as.character(x)), 1, chars)
  for (i in rows) {
    e <- lessons[i, ]
    cat(if ("n" %in% names(e)) e$n else i, e$skill, e$type, "| conf", e$confidence, "| gen", e$generality,
        "\n T:", cut(e$title), "\n S:", cut(e$symptom), "\n R:", cut(e$resolution),
        "\n C:", cut(e[["suggested_change"]]), "\n\n")
  }
  cat("batch", from, "to", max(rows), "of", nrow(lessons), "\n")
  invisible(rows)
}

# One line per entry (number, skill, type, title) for ranking tables; use instead of printing a data frame subset.
lesson_index <- function(lessons, chars = 90) {
  n <- if ("n" %in% names(lessons)) lessons$n else seq_len(nrow(lessons))
  data.frame(n = n, skill = lessons$skill, type = lessons$type, title = substr(lessons$title, 1, chars),
             stringsAsFactors = FALSE)
}

status_summary <- function(lessons) {
  note <- lessons$type %in% c("use-case", "worked-well")
  grp <- ifelse(lessons$status == "new", ifelse(note, "new (note-only)", "new (actionable)"), lessons$status)
  table(grp)
}
