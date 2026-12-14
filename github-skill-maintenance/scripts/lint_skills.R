# Lint the skills in this repo against the Agent Skills spec and the repo's own rules.
#
# Usage (from R, working directory anywhere inside the repo):
#   source("github-skill-maintenance/scripts/lint_skills.R")
#   lint_skills()                      # all skills, returns a data frame of findings
#   lint_skills(skills = "gam-mgcv")   # one skill
#   section_variants("Capture lessons")  # distinct texts of a shared section, with skill lists
#
# Requires: yaml (CRAN). Optional: bash on PATH for `bash -n` syntax checks.
# Levels: "error" = breaks the spec or a standing rule, "warn" = likely problem,
# "info" = worth a look. Spec limits: https://agentskills.io/specification

lint_skills <- function(repo = find_repo_root(), skills = NULL) {
  stopifnot(requireNamespace("yaml", quietly = TRUE))
  if (!dir.exists(repo)) stop("lint_skills(): '", repo, "' is not a directory. To lint one skill use lint_skills(skills = \"name\").")
  dirs <- list.dirs(repo, recursive = FALSE, full.names = TRUE)
  dirs <- dirs[file.exists(file.path(dirs, "SKILL.md"))]
  if (!length(dirs)) stop("lint_skills(): no skill folders (with SKILL.md) under '", repo, "'. To lint one skill use lint_skills(skills = \"name\").", call. = FALSE)
  if (!is.null(skills)) {
    miss <- setdiff(skills, basename(dirs))
    if (length(miss)) stop("lint_skills(): no skill folder named ", paste(miss, collapse = ", "), call. = FALSE)
    dirs <- dirs[basename(dirs) %in% skills]
  }
  out <- lapply(dirs, lint_one_skill)
  res <- do.call(rbind, c(list(new_findings()), out))
  res <- res[order(match(res$level, c("error", "warn", "info")), res$skill), ]
  rownames(res) <- NULL
  if (nrow(res) == 0) message("No findings for ", length(dirs), " skill(s).")
  res
}

# Rewrites tracked files whose index is LF but whose working copy is CRLF or mixed (the edit tool does this on Windows).
# Returns the fixed paths invisibly; use `skills = "name"` to limit to one skill folder.
fix_eol <- function(repo = find_repo_root(), skills = NULL) {
  if (!dir.exists(repo)) stop("fix_eol() takes the repo root (and optional skill folders), not file names; call fix_eol() with no arguments to normalise every file.")
  eol <- system2("git", c("-C", shQuote(repo), "ls-files", "--eol"), stdout = TRUE)
  hit <- eol[grepl("^i/lf\\s+w/(crlf|mixed)\\s", eol)]
  paths <- sub("^.*\\t", "", hit)
  if (!is.null(skills)) paths <- paths[dirname(paths) %in% skills | sub("/.*$", "", paths) %in% skills]
  for (p in file.path(repo, paths)) {
    b <- readBin(p, "raw", file.size(p))
    b <- b[b != as.raw(13L)]
    writeBin(b, p)
  }
  message("Normalised ", length(paths), " file(s) to LF.")
  invisible(paths)
}

find_repo_root <- function(start = getwd()) {
  d <- normalizePath(start, winslash = "/")
  repeat {
    if (dir.exists(file.path(d, ".git"))) return(d)
    parent <- dirname(d)
    if (parent == d) stop("No git repository found above ", start)
    d <- parent
  }
}

new_findings <- function(skill = character(), level = character(),
                         check = character(), message = character()) {
  data.frame(skill = skill, level = level, check = check, message = message,
             stringsAsFactors = FALSE)
}

# Frontmatter keys: spec fields plus the Posit Assistant extras
# (https://assistant.posit.co/docs/features/skills/).
allowed_keys <- c("name", "description", "license", "compatibility", "metadata",
                  "allowed-tools", "argument-hint", "user-invocable",
                  "disable-model-invocation")

split_frontmatter <- function(lines) {
  if (length(lines) < 3 || trimws(lines[1]) != "---") return(NULL)
  end <- which(trimws(lines[-1]) == "---")[1] + 1
  if (is.na(end)) return(NULL)
  list(yaml = paste(lines[2:(end - 1)], collapse = "\n"),
       body = lines[(end + 1):length(lines)], body_start = end + 1)
}

# List the distinct variants of a shared section across skills, e.g.
#   section_variants("Capture lessons")   # heading text is matched as a regex after the #'s
# Returns a data frame with one row per distinct section text: `n`, `skills` (comma-separated) and
# `text`. A skill without the section is one row with text NA_character_ (not NA, which is
# logical and breaks vapply(..., character(1))).
section_variants <- function(heading, repo = find_repo_root()) {
  files <- Sys.glob(file.path(repo, "*", "SKILL.md"))
  get_section <- function(f) {
    fm <- split_frontmatter(readLines(f, warn = FALSE, encoding = "UTF-8"))
    if (is.null(fm)) return(NA_character_)
    h <- grep(paste0("^#+\\s*", heading), fm$body)
    if (!length(h)) return(NA_character_)
    level <- attr(regexpr("^#+", fm$body[h[1]]), "match.length")
    nxt <- grep("^#+\\s", fm$body)
    nxt <- nxt[nxt > h[1] & vapply(nxt, function(i)
      attr(regexpr("^#+", fm$body[i]), "match.length") <= level, logical(1))]
    end <- if (length(nxt)) nxt[1] - 1 else length(fm$body)
    trimws(paste(fm$body[(h[1] + 1):end], collapse = "\n"))
  }
  skills <- basename(dirname(files))
  txt <- vapply(files, get_section, character(1), USE.NAMES = FALSE)
  key <- ifelse(is.na(txt), "<missing>", txt)
  grp <- split(seq_along(skills), key)
  out <- data.frame(
    n = lengths(grp),
    skills = vapply(grp, function(i) paste(skills[i], collapse = ", "), character(1)),
    text = vapply(grp, function(i) txt[i[1]], character(1)),
    stringsAsFactors = FALSE, row.names = NULL)
  out[order(-out$n), ]
}

# Top-level `name <- function(...)` definitions in an R script that share a name with an export
# of base R's default packages ("warn": breaks calls in every session) or of another installed
# package from `shadow_pkgs` ("info": only matters when that package is attached). Sourcing such a
# script into the global environment silently replaces the original. `%||%` is exempt (identical
# semantics in base R >= 4.4, purrr and rlang). Only installed packages are checked; non-function
# objects are ignored because R skips them when looking up a function call.
shadow_pkgs <- c("dplyr", "tidyr", "readr", "stringr", "purrr", "tibble", "ggplot2", "lubridate",
                 "forcats", "httr2", "httr", "rvest", "xml2", "jsonlite", "gh", "yaml", "cli",
                 "rlang", "withr", "fs", "glue", "knitr", "quarto", "targets", "tarchetypes",
                 "testthat", "devtools", "usethis", "patchwork", "glmmTMB", "lme4", "mgcv",
                 "gratia", "DHARMa", "emmeans", "performance", "effectsize", "openalexR")
.shadow_cache <- new.env(parent = emptyenv())
shadowed_names <- function(path) {
  if (!exists("exports", envir = .shadow_cache, inherits = FALSE)) {
    pk <- c(base = c("base", "stats", "utils", "graphics", "grDevices", "methods", "tools"),
            other = intersect(shadow_pkgs, rownames(utils::installed.packages())))
    ex <- lapply(pk, function(p) tryCatch(getNamespaceExports(p), error = function(e) character()))
    names(ex) <- pk
    .shadow_cache$exports <- ex
    .shadow_cache$core <- c("base", "stats", "utils", "graphics", "grDevices", "methods", "tools")
  }
  exprs <- tryCatch(parse(path, keep.source = FALSE), error = function(e) NULL)
  hits <- list()
  for (e in exprs) {
    if (!is.call(e) || !as.character(e[[1]])[1] %in% c("<-", "=") ||
        !(is.name(e[[2]]) || is.character(e[[2]])) ||
        !(is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function")))) next
    nm <- as.character(e[[2]])
    if (nm == "%||%") next
    where <- names(.shadow_cache$exports)[vapply(.shadow_cache$exports, function(x) nm %in% x, NA)]
    if (!length(where)) next
    core <- any(where %in% .shadow_cache$core)
    hits[[length(hits) + 1]] <- list(name = nm, level = if (core) "warn" else "info",
      where = paste0(paste0(where, "::", nm), collapse = ", "))
  }
  hits
}

lint_one_skill <- function(dir) {
  skill <- basename(dir)
  f <- new_findings()
  add <- function(level, check, msg) {
    f[nrow(f) + 1, ] <<- list(skill, level, check, msg)
  }
  # Tracked files stored as LF but CRLF or mixed in the working copy (breaks multi-line edits)
  eol <- suppressWarnings(tryCatch(system2("git", c("-C", shQuote(dir), "ls-files", "--eol", "."),
                                           stdout = TRUE, stderr = FALSE), error = function(e) character()))
  bad <- sub("^.*\\t", "", eol[grepl("^i/lf\\s+w/(crlf|mixed)\\s", eol)])
  if (length(bad))
    add("warn", "eol", sprintf("Working copy has CRLF or mixed line endings (index is LF) in %d file(s), including references/ and scripts/: %s. Run fix_eol() (this script) as the last step before commit.",
                               length(bad), paste(bad, collapse = ", ")))
  raw <- readLines(file.path(dir, "SKILL.md"), warn = FALSE, encoding = "UTF-8")
  fm <- split_frontmatter(raw)
  if (is.null(fm)) {
    add("error", "frontmatter", "SKILL.md has no closing '---' frontmatter block.")
    return(f)
  }
  meta <- tryCatch(yaml::yaml.load(fm$yaml), error = function(e) e)
  if (inherits(meta, "error")) {
    add("error", "frontmatter", paste("YAML does not parse:", conditionMessage(meta)))
    return(f)
  }

  # --- name ---
  nm <- meta$name
  if (is.null(nm) || !nzchar(nm)) {
    add("error", "name", "Missing name.")
  } else {
    if (nchar(nm) > 64) add("error", "name", "Longer than 64 characters.")
    if (!grepl("^[a-z0-9]+(-[a-z0-9]+)*$", nm))
      add("error", "name", "Must be lowercase letters, digits, single hyphens; no leading/trailing hyphen.")
    if (!identical(nm, skill)) add("error", "name", sprintf("name '%s' does not match folder '%s'.", nm, skill))
    if (grepl("anthropic|claude", nm)) add("warn", "name", "Contains a reserved word (best-practices guide).")
  }

  # --- description ---
  # In a plain (unquoted) YAML scalar, " #" starts a comment, so text such as
  # "Covers #SBATCH directives" is silently cut off at that point.
  dl <- grep("^description:", strsplit(fm$yaml, "\n")[[1]], value = TRUE)
  if (length(dl)) {
    val <- trimws(sub("^description:", "", dl[1]))
    if (nzchar(val) && !grepl("^[\"'>|]", val) && grepl("\\s#", val))
      add("error", "description", "Unquoted description contains ' #': YAML treats the rest as a comment and truncates it. Quote the value or reword.")
  }
  d <- meta$description
  if (is.null(d) || !nzchar(trimws(d))) {
    add("error", "description", "Missing or empty description.")
  } else {
    d <- gsub("\\s+", " ", trimws(d))
    if (nchar(d) > 1024) add("error", "description", sprintf("%d characters (limit 1024).", nchar(d)))
    if (nchar(d) > 950 && nchar(d) <= 1024) add("info", "description", sprintf("%d characters, close to the 1024 limit.", nchar(d)))
    if (grepl("<[A-Za-z/][^>]*>", d)) add("error", "description", "Contains XML-like tags.")
    if (grepl("\\bI (can|will|am|help)\\b|\\b[Mm]y\\b|\\b[Yy]ou (can|will)\\b", d)) add("warn", "description", "Not third person (best-practices guide).")
    if (!grepl("\\b[Uu]se (when|for|first|this)\\b|\\bwhen\\b", d))
      add("warn", "description", "No explicit 'Use when ...' trigger wording.")
  }

  # --- other frontmatter ---
  unk <- setdiff(names(meta), allowed_keys)
  if (length(unk)) add("warn", "frontmatter", paste("Unknown keys:", paste(unk, collapse = ", ")))
  if (!is.null(meta$compatibility) && nchar(meta$compatibility) > 500)
    add("error", "frontmatter", "compatibility longer than 500 characters.")
  if (!is.null(meta$metadata)) {
    ok <- is.list(meta$metadata) && all(vapply(meta$metadata, function(x) is.character(x) && length(x) == 1, logical(1)))
    if (!ok) add("warn", "frontmatter", "metadata values must be strings (quote numbers, e.g. version: \"1.0\").")
  }

  # --- file_signals (opt-in content trigger for scripts/skill-file-signal-hook.sh; see
  # research/skill-trigger-hooks-ledger.md section 6) ---
  fs <- meta$metadata$file_signals
  if (!is.null(fs)) {
    if (!is.character(fs) || length(fs) != 1) {
      add("error", "file_signals", "metadata.file_signals must be a single '|'-separated string, not a YAML list.")
    } else {
      compiled <- tryCatch({ grepl(fs, "", perl = FALSE); TRUE }, error = function(e) e)
      if (inherits(compiled, "error"))
        add("error", "file_signals", paste("Does not compile as an extended regex:", conditionMessage(compiled)))
      alts <- strsplit(fs, "\\|")[[1]]
      short <- alts[nchar(gsub("[^A-Za-z0-9_]", "", alts)) < 4 & !grepl("\\\\b", alts)]
      if (length(short))
        add("warn", "file_signals", paste("Alternative(s) with little specificity (risk of matching incidental text):", paste(short, collapse = ", ")))
      # grepl() has no option-parsing step, so a pattern starting with '-' compiles fine here
      # but the consuming hook calls grep, which parses a leading '-' as an option unless the
      # call uses an end-of-options marker (reported 2026-10-26; see skill-file-signal-hook.sh).
      # Skip the warning when the hook script already passes '--' to its grep call.
      hook <- file.path(dirname(normalizePath(dir)), "scripts", "skill-file-signal-hook.sh")
      hook_safe <- file.exists(hook) &&
        any(grepl("grep\\s+-[A-Za-z]*E[A-Za-z]*\\s+--\\s", readLines(hook, warn = FALSE)))
      dashy <- alts[grepl("^-", alts)]
      if (length(dashy) && !hook_safe)
        add("warn", "file_signals", paste("Alternative(s) starting with '-' can be parsed as a grep option by a consuming script unless it uses '--':", paste(dashy, collapse = ", ")))
    }
  }

  # --- prompt_signals (opt-in prompt-content trigger for scripts/skill-file-signal-hook.sh's
  # UserPromptSubmit handler; see research/staged-assistant-workflow-ledger.md section 9) ---
  ps <- meta$metadata$prompt_signals
  if (!is.null(ps)) {
    if (!is.character(ps) || length(ps) != 1) {
      add("error", "prompt_signals", "metadata.prompt_signals must be a single '|'-separated string, not a YAML list.")
    } else {
      compiled <- tryCatch({ grepl(ps, "", perl = FALSE); TRUE }, error = function(e) e)
      if (inherits(compiled, "error"))
        add("error", "prompt_signals", paste("Does not compile as an extended regex:", conditionMessage(compiled)))
      # Split on top-level '|' only (outside parentheses), so a nested alternation such as
      # "every (week|day|month)" stays one alternative instead of leaving a bare "day".
      # Escaped characters (e.g. "\\(") are skipped; bracket expressions are not parsed.
      chars <- strsplit(ps, "")[[1]]
      depth <- 0L; cut <- integer(); i <- 1L
      while (i <= length(chars)) {
        ch <- chars[i]
        if (ch == "\\") { i <- i + 2L; next }
        if (ch == "(") depth <- depth + 1L
        else if (ch == ")") depth <- max(depth - 1L, 0L)
        else if (ch == "|" && depth == 0L) cut <- c(cut, i)
        i <- i + 1L
      }
      starts <- c(1L, cut + 1L); ends <- c(cut - 1L, length(chars))
      alts <- mapply(function(s, e) paste(chars[s:e][seq_len(max(e - s + 1L, 0L))], collapse = ""), starts, ends)
      short <- alts[nchar(gsub("[^A-Za-z0-9_]", "", alts)) < 4 & !grepl("\\\\b", alts)]
      if (length(short))
        add("warn", "prompt_signals", paste("Alternative(s) with little specificity (risk of matching incidental text):", paste(short, collapse = ", ")))
      dashy <- alts[grepl("^-", alts)]
      hook <- file.path(dirname(normalizePath(dir)), "scripts", "skill-file-signal-hook.sh")
      hook_safe <- file.exists(hook) &&
        any(grepl("grep\\s+-[A-Za-z]*E[A-Za-z]*\\s+--\\s", readLines(hook, warn = FALSE)))
      if (length(dashy) && !hook_safe)
        add("warn", "prompt_signals", paste("Alternative(s) starting with '-' can be parsed as a grep option by a consuming script unless it uses '--':", paste(dashy, collapse = ", ")))
    }
  }

  # --- size ---
  n_body <- length(fm$body)
  if (n_body > 500) add("error", "size", sprintf("Body is %d lines (limit 500); move detail to references/.", n_body))
  else if (n_body > 400) add("info", "size", sprintf("Body is %d lines; approaching the 500-line limit.", n_body))

  # Byte budget: SKILL.md is loaded whole on activation; spec recommends under 5000 tokens
  n_bytes <- file.size(file.path(dir, "SKILL.md"))
  if (!is.na(n_bytes) && n_bytes > 16000) add("warn", "size_bytes", sprintf("SKILL.md is %s bytes (limit 16,000); move detail to references/.", format(n_bytes, big.mark = ",")))
  else if (!is.na(n_bytes) && n_bytes > 12000) add("info", "size_bytes", sprintf("SKILL.md is %s bytes; above the 12,000-byte soft budget.", format(n_bytes, big.mark = ",")))

  body <- paste(fm$body, collapse = "\n")
  prov <- regmatches(body, gregexpr("(?i)reported (once|by|in) |\\b(one|two|three) (report|reports|sessions|projects?)\\b", body, perl = TRUE))[[1]]
  if (length(prov)) add("info", "provenance", sprintf("%d provenance phrase(s) in SKILL.md (e.g. '%s'); who reported what belongs in the ledger or HISTORY.md.", length(prov), trimws(prov[1])))

  # --- links and paths ---
  if (grepl("(scripts|references|assets)\\\\", body)) add("warn", "paths", "Backslash path in SKILL.md; use forward slashes.")
  links <- regmatches(body, gregexpr("\\]\\((?!https?:|#|mailto:)[^)\\s]+\\)", body, perl = TRUE))[[1]]
  links <- sub("#.*$", "", gsub("^\\]\\(|\\)$", "", links))
  ticks <- regmatches(body, gregexpr("`((scripts|references|assets)/[^`\\s]+)`", body, perl = TRUE))[[1]]
  ticks <- gsub("`", "", ticks)
  # Strip trailing punctuation and skip glob/placeholder paths.
  cand <- unique(c(links, ticks))
  cand <- cand[!grepl("[*<>{}]", cand)]
  for (p in cand) {
    if (!file.exists(file.path(dir, p))) add("error", "links", sprintf("Referenced path does not exist: %s", p))
  }
  # Bundled files never mentioned in SKILL.md
  files <- list.files(dir, recursive = TRUE, full.names = FALSE)
  files <- files[grepl("^(references|scripts|assets)/", files) &
                   !grepl("(^|/)(__pycache__|\\.venv)/|\\.(pyc|png|jpg|jpeg|gif|pdf|h5|rds|RData)$", files)]
  for (p in files) {
    if (!grepl(p, body, fixed = TRUE) && !grepl(basename(p), body, fixed = TRUE) &&
        !grepl(dirname(p), body, fixed = TRUE))
      add("warn", "orphan", sprintf("Bundled file never mentioned in SKILL.md: %s", p))
  }

  # --- reference files ---
  for (p in files[grepl("^references/.*\\.md$", files)]) {
    ref <- readLines(file.path(dir, p), warn = FALSE, encoding = "UTF-8")
    if (length(ref) > 100 && !any(grepl("^#+\\s*(table of )?contents|^- \\[.*\\]\\(#", head(ref, 25), ignore.case = TRUE)))
      add("info", "reference-toc", sprintf("%s has %d lines and no table of contents near the top (add a '## Contents' heading or a list of anchor links; a plain 'Contents:' sentence does not count).", p, length(ref)))
    # Lost newlines: a heading or numbered bold item glued onto the end of a prose line
    fence <- cumsum(grepl("^\\s*```", ref)) %% 2 == 1
    glued <- which(!fence & !grepl("^\\s*\\|", ref) & !grepl("`[^`]*(#{2,4} |\\d\\. )[^`]*`", ref) &
                     grepl("[^|\\s].*\\s(#{2,4} [A-Z]|\\d\\. \\*\\*)", ref, perl = TRUE))
    if (length(glued)) add("warn", "lost-newlines", sprintf("%s line(s) %s look like a heading or list item joined to the previous line.", p, paste(head(glued, 5), collapse = ", ")))
    # Lost newlines in tables: two rows glued together read "... | cell || next row ..." (code spans removed first)
    trow <- which(!fence & grepl("^\\s*\\|", ref))
    gl_rows <- trow[grepl("\\|\\|", gsub("`[^`]*`", "", ref[trow]))]
    if (length(gl_rows)) add("warn", "lost-newlines", sprintf("%s line(s) %s contain table rows joined on one line ('||').", p, paste(head(gl_rows, 5), collapse = ", ")))
    nested <- regmatches(ref, regexpr("\\]\\((references/|\\./)[^)]+\\.md\\)", ref))
    if (length(nested)) add("info", "nesting", sprintf("%s links to other reference files; keep references one level deep from SKILL.md.", p))
  }

  # --- repo standing rules (AGENTS.md) ---
  if (!any(grepl("^#+\\s*Explain the reasoning", fm$body)))
    add("error", "repo-rule", "Missing section 'Explain the reasoning (teaching rule)'.")
  if (!identical(skill, "skill-lessons") && !any(grepl("^#+\\s*Capture lessons", fm$body)))
    add("error", "repo-rule", "Missing section 'Capture lessons (self-improvement rule)' (see skill-lessons).")
  script_files <- files[grepl("^(scripts|assets)/", files)]
  is_hpc <- grepl("^hpc-|-hpc$", skill) || any(vapply(script_files, function(p) {
    any(grepl("^\\s*#SBATCH\\s", readLines(file.path(dir, p), warn = FALSE)))
  }, logical(1)))
  if (is_hpc && !any(grepl("^#+\\s*Where this skill runs", fm$body)))
    add("error", "repo-rule", "HPC-related skill without a 'Where this skill runs' section.")

  # --- scripts: line endings, shebang, syntax, secrets ---
  for (p in script_files) {
    path <- file.path(dir, p)
    bytes <- readBin(path, "raw", file.size(path))
    if (as.raw(13) %in% bytes && grepl("\\.(sh|sbatch|py)$", p))
      add("error", "scripts", sprintf("%s has CRLF in the working copy (check `git ls-files --eol`; the index may be LF but a copied file breaks on Linux nodes).", p))
    txt <- readLines(path, warn = FALSE, encoding = "UTF-8")
    if (grepl("\\.(sh|sbatch)$", p) && !grepl("^#!", txt[1]))
      add("warn", "scripts", sprintf("%s has no shebang line.", p))
    if (grepl("\\.(sh|sbatch)$", p) && nzchar(Sys.which("bash"))) {
      st <- suppressWarnings(system2("bash", c("-n", shQuote(path)), stdout = FALSE, stderr = FALSE))
      if (!identical(st, 0L)) add("error", "scripts", sprintf("%s fails `bash -n` syntax check.", p))
    }
    if (grepl("\\.[Rr]$", p)) {
      for (h in shadowed_names(path))
        add(h$level, "shadowed-name", sprintf("%s defines top-level function `%s`, which masks %s; rename it (a skill prefix or a more specific verb) so sourcing the script cannot break other code.", p, h$name, h$where))
    }
    if (any(grepl("(api[_-]?key|token|secret|password)\\s*[:=]\\s*['\"][A-Za-z0-9_\\-]{16,}['\"]", txt, ignore.case = TRUE, perl = TRUE)))
      add("error", "secrets", sprintf("%s looks like it contains a literal credential.", p))
  }
  f
}
