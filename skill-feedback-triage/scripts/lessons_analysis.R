# lessons_analysis.R -- duplicates, stale parked entries, target scan (loaded by read_lessons.R).

# Candidate duplicates: same skill, normalised title distance below `max_dist`.
# Entries with no skill (an unparsed file; see read_lesson_file) are skipped here, not compared.
lesson_dupes <- function(lessons, max_dist = 0.35, skip_types = c("use-case", "worked-well")) {
  # use-case and worked-well entries repeat by design and would bury real duplicates
  lessons <- lessons[!lessons$type %in% skip_types, , drop = FALSE]
  out <- list()
  for (s in unique(lessons$skill[!is.na(lessons$skill)])) {
    d <- lessons[lessons$skill == s, , drop = FALSE]
    if (nrow(d) < 2) next
    t <- tolower(gsub("[^a-z0-9 ]", "", tolower(d$title)))
    dm <- utils::adist(t) / pmax(outer(nchar(t), nchar(t), pmax), 1)
    idx <- which(upper.tri(dm) & dm <= max_dist, arr.ind = TRUE)
    # `n` (the numbered key L$n) is shown when present so outcomes are never typed from a listing index
    if (nrow(idx)) out[[s]] <- data.frame(skill = s,
                                          n_a = if ("n" %in% names(d)) d$n[idx[, 1]] else NA_integer_,
                                          n_b = if ("n" %in% names(d)) d$n[idx[, 2]] else NA_integer_,
                                          a = d$file[idx[, 1]], title_a = d$title[idx[, 1]],
                                          b = d$file[idx[, 2]], title_b = d$title[idx[, 2]],
                                          dist = round(dm[idx], 2), stringsAsFactors = FALSE)
  }
  if (length(out)) do.call(rbind, out) else NULL
}

# Re-check parked entries against the current skill text: parked entries go stale when a later
# edit (or an earlier one the entry missed) already covers them. For each parked entry, take its
# distinctive words (title + suggested change), count how many appear in the named skill's files
# (all skills when `all_skills = TRUE` or for `new-skill` entries; with all skills use `flag_share = 0.6`, as scores rise for every entry) (HISTORY.md and research ledgers are excluded: they quote the entries themselves), and report the best-matching file. A high
# share is a candidate for `already-present`, not proof: read the target section before deciding.
parked_recheck <- function(lessons, repo = getwd(), min_chars = 6, all_skills = FALSE, flag_share = 0.4,
                           show = c("flagged", "all")) {
  show <- match.arg(show)   # "flagged": only likely_stale rows when more than 15 are parked
  p <- lessons[lessons$status == "parked" & lessons$type != "use-case", , drop = FALSE]
  if (!nrow(p)) return(data.frame())
  stop_words <- c("should", "guidance", "skill", "section", "report", "reported", "entry", "about",
                  "which", "their", "there", "would", "after", "before", "where", "using", "short")
  words <- function(x) {
    w <- unique(tolower(unlist(strsplit(paste(x, collapse = " "), "[^A-Za-z0-9_.-]+"))))
    w[nchar(w) >= min_chars & !w %in% stop_words]
  }
  files_of <- function(skill) {
    dirs <- if (skill == "new-skill" || all_skills) dirname(list.files(repo, "^SKILL[.]md$", recursive = TRUE, full.names = TRUE)) else file.path(repo, skill)
    f <- unlist(lapply(dirs[dir.exists(dirs)], list.files, pattern = "[.](md|R|sh|py|tsv)$",
                       recursive = TRUE, full.names = TRUE))
    f
  }
  out <- lapply(seq_len(nrow(p)), function(i) {
    w <- words(c(p$title[i], p$suggested_change[i]))
    f <- files_of(p$skill[i])
    txt <- vapply(f, function(x) tolower(paste(readLines(x, warn = FALSE), collapse = " ")), "")
    hits <- vapply(txt, function(t) sum(vapply(w, grepl, TRUE, x = t, fixed = TRUE)), 0)
    best <- if (length(hits)) which.max(hits) else NA_integer_
    matched <- if (is.na(best)) "" else paste(utils::head(w[vapply(w, grepl, TRUE, x = txt[[best]], fixed = TRUE)], 8), collapse = " ")
    data.frame(n = if ("n" %in% names(p)) p$n[i] else NA_integer_,
               skill = p$skill[i], title = substr(p$title[i], 1, 60), terms = length(w),
               best_hits = if (is.na(best)) 0 else hits[[best]],
               share = if (length(w) && !is.na(best)) round(hits[[best]] / length(w), 2) else 0,
               best_file = if (is.na(best)) NA else sub(paste0("^", normalizePath(repo, "/"), "/?"), "", f[best]),
               matched = matched, stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, out)
  out$likely_stale <- out$share >= flag_share
  others <- setdiff(basename(dirname(list.files(repo, "^SKILL[.]md$", recursive = TRUE))), ".")
  out$target_mismatch <- vapply(seq_len(nrow(p)), function(i) {
    o <- setdiff(others, p$skill[i])
    any(vapply(o, function(s) grepl(s, p$suggested_change[i], fixed = TRUE), TRUE))
  }, TRUE)
  message(sum(out$likely_stale), " of ", nrow(out), " flagged likely_stale; ", sum(out$target_mismatch), " with another skill named in suggested_change")
  out <- out[order(-out$share), ]
  if (show == "flagged" && nrow(out) > 15) out <- out[out$likely_stale, , drop = FALSE]
  out
}

# Target scan (triage step 3): per skill named by `lessons` with status "new", how often its files
# were edited recently (git), how many entries are new, parked or closed, and which new entries
# repeat an issue the ledger already closed as fix, add-note or already-present (a repeat means
# that earlier fix did not work: escalate it, do not close it again). Title similarity is a
# screen; read both entries. `dispositions` is dispositions_read(); keys of entries archived in
# earlier runs are compared by skill and title only.
#   target_scan(L, D)    # L after lesson_status(); all_skills = TRUE also ranks skills without new entries
# `commits_since_entry` counts commits to the skill since the date of its oldest new entry: compare with
# the entries before treating them as live pressure (the session may have fixed them already).
target_scan <- function(lessons, dispositions, repo = getwd(), days = 60, max_dist = 0.45,
                        churn_files = 3, all_skills = FALSE) {
  skills <- unique(lessons$skill[lessons$status == "new" & !is.na(lessons$skill)])
  if (all_skills) {
    dirs <- basename(dirname(Sys.glob(file.path(repo, "*", "SKILL.md"))))
    skills <- union(skills, dirs)
  }
  norm <- function(x) tolower(gsub("[^a-z0-9 ]", "", tolower(x)))
  closed <- dispositions[dispositions$disposition %in% c("fix", "add-note", "already-present"), ,
                         drop = FALSE]
  parts <- strsplit(closed$key, "|", fixed = TRUE)
  closed$skill <- vapply(parts, function(p) if (length(p) >= 2) p[2] else NA_character_, "")
  closed$title <- vapply(parts, function(p) if (length(p) >= 3) paste(p[-(1:2)], collapse = "|") else NA_character_, "")
  rows <- lapply(skills, function(s) {
    log <- suppressWarnings(system2("git", c("-C", shQuote(repo), "log", paste0("--since=", days, ".days"),
                                              "--name-only", "--pretty=format:", "--", shQuote(s)),
                                    stdout = TRUE, stderr = FALSE))
    log <- log[nzchar(log)]
    per_file <- sort(table(log), decreasing = TRUE)
    mine <- lessons[lessons$skill == s, , drop = FALSE]
    rep <- character()
    nw <- mine[mine$status == "new", , drop = FALSE]
    cl <- closed[closed$skill == s & !is.na(closed$title), , drop = FALSE]
    if (nrow(nw) && nrow(cl)) {
      dm <- utils::adist(norm(nw$title), norm(cl$title)) /
        pmax(outer(nchar(norm(nw$title)), nchar(norm(cl$title)), pmax), 1)
      hit <- which(dm <= max_dist, arr.ind = TRUE)
      rep <- sprintf("%s ~ %s (%s)", nw$title[hit[, 1]], cl$title[hit[, 2]], cl$disposition[hit[, 2]])
    }
    # Commits to the skill since its oldest new entry: entries about problems already fixed show up here
    since <- if (nrow(nw) && any(!is.na(nw$date))) as.character(min(as.Date(nw$date), na.rm = TRUE)) else NA_character_
    after <- if (is.na(since)) NA_integer_ else length(suppressWarnings(system2(
      "git", c("-C", shQuote(repo), "log", paste0("--since=", since), "--pretty=format:%h", "--", shQuote(s)),
      stdout = TRUE, stderr = FALSE)))
    data.frame(skill = s, edits_window = length(log), commits_since_entry = after, busiest_file = if (length(per_file)) names(per_file)[1] else NA,
               busiest_edits = if (length(per_file)) as.integer(per_file[1]) else 0L,
               files_with_churn = sum(per_file >= churn_files),
               new = sum(mine$status == "new"), parked = sum(mine$status == "parked"),
               closed = sum(mine$status == "closed"),
               possible_repeats = length(rep), repeats = paste(rep, collapse = "; "),
               stringsAsFactors = FALSE)
  })
  out <- if (length(rows)) do.call(rbind, rows) else NULL
  if (!is.null(out)) out[order(-out$files_with_churn, -out$possible_repeats, -out$edits_window), ] else out
}
