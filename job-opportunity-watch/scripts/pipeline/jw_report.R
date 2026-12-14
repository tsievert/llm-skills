# jw_report.R -- S0 preflight and S6 report (summary.md + a standard Quarto HTML report) for the staged pipeline.
# Load everything with: source("<skill-dir>/scripts/pipeline/jw_report.R"); jw_load()
# Needs: arrow, validate, jsonlite, quarto (R package + Quarto CLI), kableExtra, yaml.

jw_script_dir <- function() getOption("jobwatch.script_dir", file.path("job-opportunity-watch", "scripts", "pipeline"))
# Also records the folder in options(jobwatch.script_dir): jw_render_report() needs it, and the relative
# default only works when the working directory happens to be the skills repo root.
jw_load <- function(dir = jw_script_dir()) {
  source(file.path(dir, "jw_contracts.R")); source(file.path(dir, "jw_pipeline.R"))
  # jw_sources_attention() (the report) uses jw_search_session_token() from jw_links.R, one folder up
  links <- file.path(dir, "..", "jw_links.R"); if (file.exists(links)) source(links)
  options(jobwatch.script_dir = normalizePath(dir)); invisible(TRUE)
}

# Layout guard for scripts/jw_*.R: every concern file is listed in the jobwatch.R loader, every listed file exists,
# and no file is longer than `max_lines` (a new concern gets a new file instead of growing one). Returns messages.
jw_check_script_layout <- function(scripts_dir, max_lines = 400L) {
  loader <- file.path(scripts_dir, "jobwatch.R")
  if (!file.exists(loader)) return(character())
  txt <- paste(readLines(loader, warn = FALSE), collapse = "\n")
  listed <- unique(regmatches(txt, gregexpr('"jw_[a-z_]+[.]R"', txt))[[1]]); listed <- gsub('"', "", listed)
  have <- basename(list.files(scripts_dir, pattern = "^jw_[a-z_]+[.]R$"))
  out <- character()
  if (length(miss <- setdiff(have, listed))) out <- c(out, paste0("not loaded by jobwatch.R: ", paste(miss, collapse = ", ")))
  if (length(gone <- setdiff(listed, have))) out <- c(out, paste0("listed in jobwatch.R but missing: ", paste(gone, collapse = ", ")))
  for (f in have) {
    n <- length(readLines(file.path(scripts_dir, f), warn = FALSE))
    if (n > max_lines) out <- c(out, sprintf("%s has %d lines (limit %d): split it by concern", f, n, max_lines))
  }
  out
}

# ---- S0 preflight ---------------------------------------------------------------------------------
# Cheap checks before anything touches the network. Returns the problems it recorded.
jw_preflight <- function(week = jw_week_id(), root = jw_root(), run_tests = TRUE, tests_dir = NULL) {
  stage <- "s0"; rd <- jw_run_dir(week, root); dir.create(rd, showWarnings = FALSE, recursive = TRUE)
  jw_stage_begin(stage, week, root)
  on.exit(jw_lock_release(rd), add = TRUE)
  # a re-run re-checks everything, so rows from an earlier s0 attempt would only report causes that are fixed
  .problems_drop_stage(stage, week, root)
  prob <- function(code, msg, sev = "error") jw_problem(stage, code, msg, sev, 1L, week, root)

  need <- c("arrow", "validate", "jsonlite", "yaml", "httr2", "xml2", "rvest", "kableExtra", "quarto", "targets")
  miss <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss)) prob("pkg_missing", paste("missing packages:", paste(miss, collapse = ", ")))
  qv <- tryCatch(as.character(quarto::quarto_version()), error = function(e) NA_character_)
  if (is.na(qv)) prob("quarto_cli_missing", "Quarto CLI not found; the report stage cannot render")

  # contracts: every rule compiles (none silently dropped) and every schema round-trips (empty file)
  for (s in names(jw_contracts())) {
    r <- tryCatch({ jw_make_validator(jw_contracts()[[s]]$rules); NULL }, error = function(e) conditionMessage(e))
    if (!is.null(r)) prob(paste0("contract_rules_", s), r)
    f <- file.path(rd, "_selftest.parquet")
    r <- tryCatch({ jw_write_parquet(data.frame()[0, ], f, jw_contracts()[[s]]$schema); NULL }, error = function(e) conditionMessage(e))
    unlink(f)
    if (!is.null(r)) prob(paste0("contract_roundtrip_", s), r)
  }

  # data folder is writable; profile is complete YAML
  tf <- file.path(root, ".write-test"); ok <- tryCatch({ writeLines("x", tf); unlink(tf); TRUE }, error = function(e) FALSE, warning = function(w) FALSE)
  if (!ok) prob("data_dir_not_writable", "data folder is not writable from this R session")
  pf <- file.path(root, "job_profile.yml")
  if (!file.exists(pf)) prob("profile_missing", paste0("job_profile.yml not found in ", root, " (JW_ROOT must be the data folder, not the project root)"))
  else {
    raw <- readBin(pf, "raw", file.size(pf))
    if (length(raw) && raw[length(raw)] != as.raw(10)) prob("profile_no_final_newline", "profile does not end with a newline; it may be truncated", "warn")
    y <- tryCatch(suppressWarnings(yaml::read_yaml(pf)), error = function(e) NULL)
    if (is.null(y) || is.null(y$career_search_profile)) prob("profile_unparseable", "profile is not valid YAML or lacks career_search_profile")
  }
  if (!file.exists(file.path(root, "links.csv"))) prob("links_missing", paste0("links.csv not found in ", root, " (JW_ROOT must be the data folder; convert links.txt first)"))

  if (!is.null(tests_dir)) for (m in jw_check_script_layout(dirname(dirname(tests_dir)))) prob("script_layout", m, "warn")
  if (run_tests && !is.null(tests_dir) && dir.exists(tests_dir) && requireNamespace("testthat", quietly = TRUE)) {
    Sys.setenv(JW_PREFLIGHT = "1"); on.exit(Sys.unsetenv("JW_PREFLIGHT"), add = TRUE)  # lets slow tests skip themselves
    res <- as.data.frame(testthat::test_dir(tests_dir, reporter = "silent", stop_on_failure = FALSE))
    bad_t <- res[res$failed > 0 | res$error, ]
    if (nrow(bad_t)) prob("unit_tests_failed", sprintf("%d unit test(s) failed: %s", nrow(bad_t),
                          substr(paste0(bad_t$file, " / ", bad_t$test, collapse = "; "), 1, 300)))
  }
  jw_freeze_inputs(week, root)
  p <- jw_problems_read(week, root); p <- p[p$stage == stage, ]
  bad <- any(p$severity == "error")
  jw_manifest_update(rd, stage, status = if (bad) "failed" else "done", finished = .now(), n_problems = nrow(p),
                     versions = list(R = as.character(getRversion()), quarto = qv,
                                     arrow = as.character(utils::packageVersion("arrow")),
                                     validate = as.character(utils::packageVersion("validate"))))
  invisible(p)
}

# ---- S6 summary (small markdown the next conversation reads instead of the HTML) -------------------
jw_summary_data <- function(week = jw_week_id(), root = jw_root(), today = Sys.Date()) {
  rd <- jw_run_dir(week, root); m <- jw_manifest_read(rd)
  stt <- vapply(jw_stages$stage, function(s) .stage_status(m, s), "")
  led <- jw_ledger_read(root); rd_exists <- function(s) file.exists(jw_stage_file(s, week, root))
  new <- led[led$first_week == week, ]; new <- new[order(new$class, decreasing = TRUE), ]
  openlike <- led$status %in% c("Verified open", "Probably open", "Deadline conflict")
  soon <- led[openlike & !is.na(led$deadline) & led$deadline >= today & led$deadline <= today + 14, ]
  s4 <- if (rd_exists("s4")) jw_read_stage("s4", week, root) else NULL
  new$why <- if (!is.null(s4)) s4$why[match(new$opp_id, s4$opp_id)] else NA_character_   # reason shown for every row, class A included
  s1 <- if (rd_exists("s1")) jw_read_stage("s1", week, root) else NULL
  s5 <- if (rd_exists("s5")) jw_read_stage("s5", week, root) else NULL
  incomplete <- character()
  for (s in c("s0", "s1", "s2", "s3", "s4")) if (stt[[s]] != "done") incomplete <- c(incomplete, sprintf("stage %s is %s", s, stt[[s]]))
  if (!stt[["s5"]] %in% c("done", "skipped")) incomplete <- c(incomplete, "discovery (s5) neither run nor skipped")
  prob <- jw_problems_read(week, root)
  list(week = week, today = today, stage_status = stt, incomplete = incomplete, new = new, soon = soon,
       near_miss = if (!is.null(s4)) s4[!is.na(s4$near_miss) & s4$near_miss, ] else NULL,
       sources = s1, s4 = s4, s5 = s5, problems = prob, ledger = led, baseline = !any(led$first_week < week, na.rm = TRUE) && nrow(led) > 0,
       lessons_pending = sum(!prob$reported & prob$severity %in% c("warn", "error")))
}

# Lines listing sources that were not read (blocked, HTTP error, error) or are search links with a session token, so the user
# can decide on a replacement; empty vector when there are none.
jw_sources_attention <- function(s1, max_lines = 15) {
  bad <- s1[s1$status %in% c("blocked", "http_error", "error") |
              (s1$status == "search_engine" & jw_search_session_token(s1$url)), , drop = FALSE]
  if (!nrow(bad)) return(character())
  c("", sprintf("Needing a decision (%d): replace the link (`jw_find_replacement()`), or accept.", nrow(bad)),
    utils::head(sprintf("- %s | %s%s | %s", bad$status, ifelse(is.na(bad$http), "", paste0("HTTP ", bad$http, " | ")),
                        substr(bad$url, 1, 90), substr(ifelse(is.na(bad$note), "", bad$note), 1, 80)), max_lines))
}

jw_write_summary <- function(week = jw_week_id(), root = jw_root(), today = Sys.Date(), max_lines = 15) {
  d <- jw_summary_data(week, root, today)
  # Expired with a future deadline is a stale listing: show the s4 note so it does not look like a data error
  fmt <- function(x) sprintf("- [%s] %s%s | %s | %s | deadline %s | %s", x$class, x$status,
                             ifelse(x$status == "Expired" & !is.na(x$deadline) & x$deadline >= d$today & !is.na(x$notes), paste0(" (", x$notes, ")"), ""), x$employer, x$title,
                             ifelse(is.na(x$deadline), "n/a", format(x$deadline)), x$url)
  lines <- c(sprintf("# Job watch %s", d$week), "",
    if (length(d$incomplete)) c(sprintf("**INCOMPLETE:** %s.", paste(d$incomplete, collapse = "; ")), "") else "Complete: all required stages done.",
    if (isTRUE(d$baseline)) "This is the first run with a ledger: treat everything as a baseline, not as news." else NULL, "",
    sprintf("New opportunities: %d. Closing within 14 days: %d. Near-misses: %d.", nrow(d$new), nrow(d$soon), if (is.null(d$near_miss)) 0L else nrow(d$near_miss)), "",
    "## New (best class first)", if (nrow(d$new)) head(fmt(d$new), max_lines) else "none",
    "", "## Closing within 14 days", if (nrow(d$soon)) head(fmt(d$soon), max_lines) else "none",
    "", "## Near-misses (fail exactly one hard rule)",
    if (!is.null(d$near_miss) && nrow(d$near_miss)) head(sprintf("- %s | %s | rule: %s", d$near_miss$employer, d$near_miss$title, d$near_miss$near_miss_rule), max_lines) else "none",
    "", "## Sources",
    if (!is.null(d$sources)) sprintf("%d sources; flags: %s; statuses: %s.", nrow(d$sources),
      paste(sprintf("%s %d", names(table(d$sources$flag)), table(d$sources$flag)), collapse = ", "),
      paste(sprintf("%s %d", names(table(d$sources$status)), table(d$sources$status)), collapse = ", ")) else "no probe data",
    if (!is.null(d$sources)) jw_sources_attention(d$sources, max_lines),
    "", "## Discovery", if (!is.null(d$s5)) sprintf("%d leads, %d verified.", nrow(d$s5), sum(d$s5$lead_status == "verified")) else paste("stage s5:", d$stage_status[["s5"]]),
    "", "## Run log", sprintf("%d problem(s) recorded; %d not yet turned into lessons.", nrow(d$problems), d$lessons_pending))
  writeLines(lines, file.path(jw_run_dir(week, root), "summary.md"), useBytes = TRUE)
  invisible(d)
}

# ---- S6 report: summary.md first (independent of Quarto), then the HTML report -----------------------
jw_render_report <- function(week = jw_week_id(), root = jw_root(), today = Sys.Date(),
                             template = file.path(dirname(jw_script_dir()), "..", "assets", "pipeline", "report.qmd")) {
  sd <- jw_script_dir()
  if (!file.exists(file.path(sd, "jw_report.R")))
    stop("jobwatch.script_dir does not point at the pipeline scripts: ", sd, " (jw_load() sets it)", call. = FALSE)
  jw_stage_begin("s6", week, root); rd <- jw_run_dir(week, root); on.exit(jw_lock_release(rd), add = TRUE)
  jw_write_summary(week, root, today)
  qmd <- file.path(rd, "report.qmd"); file.copy(template, qmd, overwrite = TRUE)
  html <- file.path(rd, "report.html"); t0 <- Sys.time() - 1
  err <- tryCatch({
    quarto::quarto_render(qmd, quiet = TRUE, execute_params = list(root = normalizePath(root), week = week,
      script_dir = normalizePath(sd), today = format(today)))
    NULL }, error = function(e) conditionMessage(e))
  # quiet = TRUE hides quarto's own error text, so also check that a fresh html file exists
  if (is.null(err) && (!file.exists(html) || file.mtime(html) < t0)) err <- "render returned no error but report.html was not updated"
  if (!is.null(err)) {
    jw_problem("s6", "report_render_failed", err, "error", 1L, week, root)
    warning("report render failed (", jw_scrub(err), "); report.html is missing or stale. Re-run ",
            "quarto::quarto_render('", qmd, "', quiet = FALSE) to see quarto's output.", call. = FALSE)
  }
  jw_manifest_update(rd, "s6", status = if (is.null(err)) "done" else "failed", finished = .now(), n_rows = NA_integer_,
                     md5 = .md5(file.path(rd, "summary.md")))
  invisible(file.path(rd, "report.html"))
}
