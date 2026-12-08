# lessons_read.R -- parse the lessons inbox into one table (loaded by read_lessons.R).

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
