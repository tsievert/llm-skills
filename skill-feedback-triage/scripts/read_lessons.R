# Read the lessons inbox written by the skill-lessons skill and summarise it per skill.
#
# Usage:
#   source("skill-feedback-triage/scripts/read_lessons.R")
#   L <- read_lessons("path/to/inbox-copy")          # one row per entry
#   U <- read_usage("path/to/usage.tsv", since = triage_watermark())  # skill loads since last run
#   triage_watermark_set(max(U$time))                # after triage: record the new cutoff
#   lesson_overview(L, U)                            # per skill: loads, sessions, entries by type
#   lesson_dupes(L)                                  # candidate duplicates (same skill, similar title)
#   lesson_problems(L)                               # entries that fail validation
#
# Requires: yaml (CRAN). Base R otherwise. The inbox lives outside the project folder, and the
# assistant's R session may not be allowed to read it: copy it into the project first
# (see SKILL.md), then point `dir` at the copy.
#
# A file that doesn't match the `## skill: title` template (e.g. plain frontmatter + prose, no
# `##` heading) produces one placeholder row with `parsed = FALSE` instead of being dropped
# silently; `lesson_problems()` flags it so it still surfaces for manual reading.

lesson_fields <- c("type", "symptom", "context", "tried", "resolution", "evidence",
                   "suggested-change", "confidence", "generality")

read_lessons <- function(dir, repo = NULL) {
  stopifnot(requireNamespace("yaml", quietly = TRUE))
  files <- list.files(dir, pattern = "\\.md$", recursive = TRUE, full.names = TRUE)
  files <- files[!grepl("(^|/)processed/", files)]
  rows <- lapply(files, read_lesson_file)
  out <- do.call(rbind, rows)
  if (is.null(out)) return(empty_lessons())
  if (!is.null(repo)) {
    out$known_skill <- !is.na(out$skill) & file.exists(file.path(repo, out$skill, "SKILL.md"))
  }
  out
}

empty_lessons <- function() {
  data.frame(file = character(), project = character(), date = character(), session = character(),
             os = character(), r = character(), skill = character(), title = character(),
             type = character(), symptom = character(), context = character(), tried = character(),
             resolution = character(), evidence = character(), suggested_change = character(),
             confidence = character(), generality = character(), parsed = logical(),
             stringsAsFactors = FALSE)
}

read_lesson_file <- function(path) {
  x <- readLines(path, warn = FALSE, encoding = "UTF-8")
  meta <- list()
  start <- 1L
  if (length(x) && identical(trimws(x[1]), "---")) {
    close <- which(trimws(x[-1]) == "---")[1] + 1L
    if (!is.na(close)) {
      meta <- tryCatch(yaml::yaml.load(paste(x[2:(close - 1L)], collapse = "\n")),
                       error = function(e) list())
      start <- close + 1L
    }
  }
  body <- x[start:length(x)]
  heads <- grep("^##\\s+[^#]", body)
  # Entries sometimes write the literal text "NA"/"n/a"/"none" for an optional field instead of
  # omitting the line (e.g. `confidence: NA` on a use-case entry); treat that as really missing
  # so downstream validation (lesson_problems()) doesn't flag it as an invalid value.
  blank_na <- function(v) if (is.na(v) || grepl("^(na|n/a|none)$", trimws(v), ignore.case = TRUE)) NA_character_ else v
  fld <- function(l, k) blank_na(if (is.null(l[[k]])) NA_character_ else as.character(l[[k]]))
  env <- meta$environment
  if (!length(heads)) {
    # Malformed: no "## skill: title" heading anywhere (e.g. a plain frontmatter + prose file
    # that didn't follow the skill-lessons template). Keep a placeholder row, sourced from
    # whatever frontmatter exists, instead of dropping the file with no trace; lesson_problems()
    # flags `parsed == FALSE` so it still reaches a human.
    return(data.frame(file = basename(path), project = fld(meta, "project"), date = fld(meta, "date"),
               session = fld(meta, "session"), os = fld(env, "os"), r = fld(env, "r"),
               skill = fld(meta, "skill"), title = NA_character_, type = fld(meta, "type"),
               symptom = NA_character_, context = NA_character_, tried = NA_character_,
               resolution = NA_character_, evidence = NA_character_, suggested_change = NA_character_,
               confidence = fld(meta, "confidence"), generality = fld(meta, "generality"),
               parsed = FALSE, stringsAsFactors = FALSE))
  }
  ends <- c(heads[-1] - 1L, length(body))
  rows <- Map(function(s, e) {
    h <- sub("^##\\s+", "", body[s])
    skill <- sub(":.*$", "", h)
    title <- trimws(sub("^[^:]*:\\s*", "", h))
    if (!grepl(":", h)) title <- ""
    blk <- body[(s + 1L):e]
    blk <- blk[nzchar(trimws(blk))]
    kv <- regmatches(blk, regexec("^-\\s+([a-z-]+):\\s*(.*)$", blk))
    kv <- Filter(length, kv)
    vals <- setNames(vapply(kv, `[`, "", 3), vapply(kv, `[`, "", 2))
    f <- function(k) blank_na(if (k %in% names(vals)) vals[[k]] else NA_character_)
    data.frame(file = basename(path), project = fld(meta, "project"), date = fld(meta, "date"),
               session = fld(meta, "session"), os = fld(env, "os"), r = fld(env, "r"),
               skill = trimws(skill), title = title, type = f("type"), symptom = f("symptom"),
               context = f("context"), tried = f("tried"), resolution = f("resolution"),
               evidence = f("evidence"), suggested_change = f("suggested-change"),
               confidence = f("confidence"), generality = f("generality"),
               parsed = TRUE, stringsAsFactors = FALSE)
  }, heads, ends)
  do.call(rbind, rows)
}

# `since`: ISO timestamp (e.g. "2026-10-23T15:25:13"); only rows strictly later are kept.
# ISO timestamps sort as text, so no date parsing is needed. NULL keeps everything.
read_usage <- function(file, since = NULL) {
  empty <- data.frame(time = character(), session = character(),
                      project = character(), skill = character())
  if (!file.exists(file) || file.info(file)$size == 0) return(empty)
  u <- utils::read.delim(file, header = FALSE, quote = "", stringsAsFactors = FALSE,
                         col.names = c("time", "session", "project", "skill"))
  if (!is.null(since) && !is.na(since)) u <- u[u$time > since, , drop = FALSE]
  u
}

# Watermark: the usage log is append-only and never truncated, so each triage run records
# the newest usage row it counted. Stored in AGENTS.md as one line
#   - Lessons usage watermark: 2026-10-23T15:25:13
# Use the newest row's time, not the current time, so rows written while triaging are not lost.
triage_watermark <- function(agents = "AGENTS.md") {
  x <- readLines(agents, warn = FALSE)
  m <- regmatches(x, regexec("^- Lessons usage watermark: (\\S+)\\s*$", x))
  m <- Filter(length, m)
  if (length(m)) m[[1]][2] else NULL
}

triage_watermark_set <- function(time, agents = "AGENTS.md") {
  stopifnot(is.character(time), length(time) == 1, grepl("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}$", time))
  x <- readLines(agents, warn = FALSE)
  line <- paste0("- Lessons usage watermark: ", time)
  i <- grep("^- Lessons usage watermark: ", x)
  if (length(i)) x[i[1]] <- line else x <- c(x, "", "## Lessons triage state", line)
  writeLines(x, agents)
  invisible(line)
}

lesson_overview <- function(lessons, usage = NULL) {
  skills <- sort(unique(c(lessons$skill, if (!is.null(usage)) usage$skill)))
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

# ---- Disposition ledger ------------------------------------------------------------------
# Files that hold a parked entry stay in the inbox whole, so without a record of what each
# entry already got, every run re-reads (and re-triages) entries that were fixed, rejected or
# found already-present earlier. The ledger is one tab-separated file with a header:
#   key <TAB> disposition <TAB> date
# key = "<file>|<skill>|<title>" (lesson_key()). Disposition is one of dispositions_allowed.
# It lives next to the inbox (~/.posit/lessons/dispositions.tsv), is never committed and never
# truncated; triage copies it into the work folder with the inbox and copies it back at the end.
#
#   D <- dispositions_read(".posit/assistant/lessons-work/dispositions.tsv")
#   L <- lesson_status(L, D)            # adds `key` and `status`: "new", "parked", "needs-info" or "closed"
#   L[L$status == "new", ]              # triage only these; parked rows are context, not work
#   dispositions_add(L[idx, ], "fix", ".posit/assistant/lessons-work/dispositions.tsv")

dispositions_allowed <- c("fix", "add-note", "already-present", "reject", "no-change",
                          "new-skill", "park", "needs-info")  # a `rework` is recorded as `fix`

lesson_key <- function(lessons) paste(lessons$file, lessons$skill, lessons$title, sep = "|")

dispositions_read <- function(file) {
  empty <- data.frame(key = character(), disposition = character(), date = character(),
                      stringsAsFactors = FALSE)
  if (!file.exists(file) || file.info(file)$size == 0) return(empty)
  utils::read.delim(file, quote = "", stringsAsFactors = FALSE, colClasses = "character")
}

# Entries with `park` or `needs-info` stay open (they are waiting for evidence or an answer);
# every other disposition closes the entry for good.
lesson_status <- function(lessons, dispositions) {
  lessons$key <- lesson_key(lessons)
  d <- dispositions$disposition[match(lessons$key, dispositions$key)]
  lessons$status <- ifelse(is.na(d), "new",
                    ifelse(d == "park", "parked",
                    ifelse(d == "needs-info", "needs-info", "closed")))
  lessons
}

# Appends or updates rows; `lessons` is any subset of read_lessons() output.
dispositions_add <- function(lessons, disposition, file, date = format(Sys.Date())) {
  stopifnot(length(disposition) %in% c(1L, nrow(lessons)), all(disposition %in% dispositions_allowed))
  new <- data.frame(key = lesson_key(lessons), disposition = disposition, date = date,
                    stringsAsFactors = FALSE)
  old <- dispositions_read(file)
  old <- old[!old$key %in% new$key, , drop = FALSE]
  out <- rbind(old, new)
  utils::write.table(out, file, sep = "\t", quote = FALSE, row.names = FALSE)
  invisible(out)
}

# Re-check parked entries against the current skill text: parked entries go stale when a later
# edit (or an earlier one the entry missed) already covers them. For each parked entry, take its
# distinctive words (title + suggested change), count how many appear in the named skill's files
# (all skills when `all_skills = TRUE` or for `new-skill` entries; with all skills use `flag_share = 0.6`, as scores rise for every entry) (HISTORY.md and research ledgers are excluded: they quote the entries themselves), and report the best-matching file. A high
# share is a candidate for `already-present`, not proof: read the target section before deciding.
parked_recheck <- function(lessons, repo = getwd(), min_chars = 6, all_skills = FALSE, flag_share = 0.4) {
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
  out[order(-out$share), ]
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

# New entries split into actionable and note-only (use-case, worked-well), plus the other statuses,
# so the "new" count can be reconciled with what the user expects to be open.
# Entries that need a decision: status new or needs-info, excluding note-only types. Matches the
# "new (actionable)" count of status_summary() (plus needs-info).
actionable <- function(lessons) {
  lessons[lessons$status %in% c("new", "needs-info") & !lessons$type %in% c("use-case", "worked-well"), , drop = FALSE]
}

# Print entries in batches so one call stays under the tool output limit (about 17 KB):
#   lesson_print(actionable(L), from = 1)   then   from = 13, ...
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

# Record one outcome per entry and verify every key landed in the ledger.
# `outcome` is a character vector, one value per row of `lessons` (build it on the same L that was printed).
# Stops before writing if any value is missing or not allowed; stops after writing if a key is absent.
dispositions_record <- function(lessons, outcome, file, date = format(Sys.Date())) {
  stopifnot(length(outcome) == nrow(lessons))
  # Closed and parked entries are not decided in a run: an NA outcome there is skipped, not an error.
  skip <- is.na(outcome) & lessons$status %in% c("closed", "parked")
  lessons <- lessons[!skip, , drop = FALSE]; outcome <- outcome[!skip]
  bad <- is.na(outcome) | !outcome %in% dispositions_allowed
  if (any(bad)) stop("missing or disallowed outcome for rows: ", paste(which(bad), collapse = ", "))
  for (o in unique(outcome)) dispositions_add(lessons[outcome == o, , drop = FALSE], o, file, date)
  have <- dispositions_read(file)$key
  miss <- setdiff(lesson_key(lessons), have)
  if (length(miss)) stop(length(miss), " entries missing from the ledger after writing")
  message("recorded ", nrow(lessons), " entries: ", paste(names(table(outcome)), table(outcome), collapse = ", "))
  invisible(TRUE)
}

status_summary <- function(lessons) {
  note <- lessons$type %in% c("use-case", "worked-well")
  grp <- ifelse(lessons$status == "new", ifelse(note, "new (note-only)", "new (actionable)"), lessons$status)
  table(grp)
}
