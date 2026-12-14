# lessons_state.R -- usage log, triage watermark and the disposition ledger (loaded by read_lessons.R).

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

# The one writer for files these scripts own. Text-mode connections turn "\n" into CRLF on Windows, which made
# tracked tsv and md files show as modified; a binary connection writes LF everywhere.
write_lf <- function(lines, file, append = FALSE) {
  con <- file(file, open = if (append) "ab" else "wb"); on.exit(close(con))
  writeLines(lines, con, sep = "\n")
  invisible(file)
}

triage_watermark_set <- function(time, agents = "AGENTS.md") {
  stopifnot(is.character(time), length(time) == 1, grepl("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}$", time))
  x <- readLines(agents, warn = FALSE)
  line <- paste0("- Lessons usage watermark: ", time)
  i <- grep("^- Lessons usage watermark: ", x)
  if (length(i)) x[i[1]] <- line else x <- c(x, "", "## Lessons triage state", line)
  write_lf(x, agents)
  invisible(line)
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

# Parked entries must not wait forever. Adds `parked_since` (date of the `park` row), `age_days` and
# `due` (age >= max_days) for parked entries; NA/FALSE otherwise. A due entry must get a final outcome
# in this run: fix / add-note / already-present after a fresh check, or `reject` ("expired: no second
# report in <n> days"). Re-parking is not an option, so a park is a time-boxed wait, not a shelf.
# Entries parked before the ledger date existed (blank date) count as due.
parked_age <- function(lessons, dispositions, max_days = 45, today = Sys.Date()) {
  i <- match(lessons$key, dispositions$key)
  d <- as.Date(ifelse(lessons$status == "parked", dispositions$date[i], NA))
  # Older ledgers had park dates reset by re-parking: the clock starts at the earlier of park date and lesson date
  ld <- suppressWarnings(as.Date(substr(lessons$date, 1, 10)))
  d <- as.Date(ifelse(!is.na(d) & !is.na(ld), pmin(d, ld), d), origin = "1970-01-01")
  lessons$parked_since <- d
  lessons$age_days <- as.numeric(today - d)
  lessons$due <- lessons$status == "parked" & (is.na(d) | lessons$age_days >= max_days)
  lessons
}

# Appends or updates rows; `lessons` is any subset of read_lessons() output.
dispositions_add <- function(lessons, disposition, file, date = format(Sys.Date()), quiet = FALSE) {
  stopifnot(length(disposition) %in% c(1L, nrow(lessons)), all(disposition %in% dispositions_allowed))
  new <- data.frame(key = lesson_key(lessons), disposition = disposition, date = date,
                    stringsAsFactors = FALSE)
  old <- dispositions_read(file)
  # Re-parking keeps the original park date, so the expiry clock in parked_age() cannot be reset
  rp <- new$disposition == "park" & new$key %in% old$key[old$disposition == "park"]
  new$date[rp] <- old$date[match(new$key[rp], old$key)]
  # A key already in the ledger is replaced, so the ledger can grow by fewer rows than entries given
  if (!quiet) {
    message("dispositions: ", sum(!new$key %in% old$key), " added, ", sum(new$key %in% old$key), " updated")
    if (any(new$key %in% old$key)) message("  updated: ", paste(new$key[new$key %in% old$key], collapse = "\n           "))
  }
  old <- old[!old$key %in% new$key, , drop = FALSE]
  out <- rbind(old, new)
  write_lf(utils::capture.output(utils::write.table(out, sep = "\t", quote = FALSE, row.names = FALSE)), file)
  invisible(out)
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
  updated <- sum(lesson_key(lessons) %in% dispositions_read(file)$key)
  for (o in unique(outcome)) dispositions_add(lessons[outcome == o, , drop = FALSE], o, file, date, quiet = TRUE)
  have <- dispositions_read(file)$key
  miss <- setdiff(lesson_key(lessons), have)
  if (length(miss)) stop(length(miss), " entries missing from the ledger after writing")
  message("recorded ", nrow(lessons), " entries (", updated, " replaced an existing row): ",
          paste(names(table(outcome)), table(outcome), collapse = ", "))
  invisible(TRUE)
}
