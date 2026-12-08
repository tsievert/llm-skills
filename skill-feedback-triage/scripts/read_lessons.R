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
#
# Layout: this file only loads the concern files next to it, in this order (see scripts/lessons_*.R):
# lessons_read.R (parsing), lessons_state.R (usage log, watermark, disposition ledger), lessons_report.R
# (listings), lessons_analysis.R (duplicates, parked re-check, target scan). Add new functions to the file for
# their concern, not here. The concern files are found next to this file when it is loaded with source(); for
# other loaders set options(lessons.scripts = "<skill-dir>/scripts") first.

.lessons_script_dir <- local({
  d <- NULL
  for (i in rev(seq_len(sys.nframe()))) {
    of <- sys.frame(i)$ofile
    if (is.character(of) && length(of) == 1L && file.exists(of)) { d <- dirname(normalizePath(of)); break }
  }
  if (is.null(d)) d <- getOption("lessons.scripts")
  if (is.null(d) || !file.exists(file.path(d, "lessons_read.R")))
    stop("read_lessons.R cannot find its lessons_*.R files: load it with source(), or set options(lessons.scripts = \"<skill-dir>/scripts\")")
  d
})

for (.lessons_f in c("lessons_read.R", "lessons_state.R", "lessons_report.R", "lessons_analysis.R"))
  source(file.path(.lessons_script_dir, .lessons_f), local = environment())
