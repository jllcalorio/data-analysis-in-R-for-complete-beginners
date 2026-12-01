# Run every R code block on the "Data Analysis with pondeR" pages and save what it prints.
#
# Use this after pondeR changes (or after you edit a page) to check that all page code
# still runs and to see which printed outputs on the pages need refreshing.
# In RStudio or the R console, with the repository folder as the working directory:
#
#   setwd("C:/Users/you/Documents/GitHub/data-analysis-in-R-for-complete-beginners")  # if needed
#   source("scripts/run_ponder_pages.R")                        # all pages
#
# From a terminal (if Rscript is on your PATH), you can also pick pages:
#
#   Rscript scripts/run_ponder_pages.R                          # all pages
#   Rscript scripts/run_ponder_pages.R categorical exercises    # only these pages
#
# To see what changed after updating pondeR: run this once before updating, rename
# ponder_page_outputs.txt (e.g. to ponder_page_outputs_old.txt), update pondeR, run it
# again, and compare the two files (e.g. in RStudio with diffobj::diffFile(), or any
# text-compare tool).
#
# The console shows how many code blocks ran on each page and any errors.
# Everything the code prints goes to ponder_page_outputs.txt in the repository root
# (git ignores it). Each block's output is headed by its page, block number, and
# first line of code, so you can match it to the output box on the page.
#
# Notes
# - Each page starts fresh: the shared setup code (_includes/ponder_setup.md) runs
#   first on pages that include it, then the page's own blocks in order.
# - The pages read the data from GitHub. Here the local copies in data/ and the
#   repository root are used instead, so the script also works before you push.
# - Files the pages save (save_plots, save_excel, gtsave) go to a temporary folder.
# - install.packages() and pak::pak() lines are skipped.

if (!file.exists("_includes/ponder_setup.md")) {
  stop("Set the working directory to the repository folder first, then source(\"scripts/run_ponder_pages.R\")")
}

repo <- normalizePath(".", winslash = "/")
options(width = 80)

# gt::gtsave() needs Chrome for some formats; fall back to Edge when Chrome is missing.
edge <- "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
if (!nzchar(Sys.getenv("CHROMOTE_CHROME")) && file.exists(edge) &&
    requireNamespace("chromote", quietly = TRUE) &&
    is.null(suppressMessages(chromote::find_chrome()))) {
  Sys.setenv(CHROMOTE_CHROME = edge)
}

all_pages <- c("intro", "setup", "descriptives", "assumptions", "two_groups", "paired",
               "three_groups", "repeated_measures", "categorical", "correlation",
               "linear_regression", "logistic_regression", "exporting", "exercises", "summary")
args  <- commandArgs(trailingOnly = TRUE)
pages <- if (length(args)) args else all_pages

# All ```r blocks in a page, in order.
extract_blocks <- function(lines) {
  starts <- grep("^```r[[:space:]]*$", lines)
  lapply(starts, function(s) {
    end <- s + which(grepl("^```[[:space:]]*$", lines[(s + 1):length(lines)]))[1]
    lines[(s + 1):(end - 1)]
  })
}

# Output boxes are also ```r blocks; keep only the ones that are valid R code.
is_code <- function(block) {
  parsed <- tryCatch(parse(text = paste(block, collapse = "\n")), error = function(e) NULL)
  !is.null(parsed) && length(parsed) > 0 && !grepl("^[[:space:]]", block[1])
}

use_local_data <- function(txt) {
  txt <- gsub("https://raw.githubusercontent.com/jllcalorio/data-analysis-in-R-for-complete-beginners/main/",
              paste0(repo, "/"), txt, fixed = TRUE)
  gsub('read_csv("sample_patients.csv")', paste0('read_csv("', repo, '/sample_patients.csv")'),
       txt, fixed = TRUE)
}

setup_blocks <- extract_blocks(readLines("_includes/ponder_setup.md", encoding = "UTF-8"))
out_file <- file.path(repo, "ponder_page_outputs.txt")
con      <- file(out_file, "w", encoding = "UTF-8")
work_dir <- file.path(tempdir(), "ponder_pages")
total_errors <- 0

for (pg in pages) {
  page_file <- file.path("content/ponder", paste0(pg, ".md"))
  if (!file.exists(page_file)) {
    cat(sprintf("%-20s not found: %s\n", pg, page_file))
    next
  }
  lines  <- readLines(page_file, encoding = "UTF-8", warn = FALSE)
  blocks <- extract_blocks(lines)
  if (any(grepl("include ponder_setup.md", lines, fixed = TRUE))) blocks <- c(setup_blocks, blocks)
  code <- Filter(is_code, blocks)

  env <- new.env()
  dir.create(file.path(work_dir, pg), recursive = TRUE, showWarnings = FALSE)
  old_wd <- setwd(file.path(work_dir, pg))
  n_errors <- 0

  for (i in seq_along(code)) {
    txt <- use_local_data(paste(code[[i]], collapse = "\n"))
    if (grepl("install.packages|pak::pak", txt)) next
    failed  <- FALSE
    printed <- tryCatch(
      capture.output(suppressWarnings(suppressMessages(
        for (e in parse(text = txt)) {
          res <- withVisible(eval(e, envir = env))
          # Plots and gt/gtsummary tables are images on the pages, so they are not printed here.
          if (res$visible && !inherits(res$value, c("gg", "ggplot", "gt_tbl", "gtsummary"))) print(res$value)
        }
      ))),
      error = function(e) {
        failed <<- TRUE
        paste("ERROR:", conditionMessage(e))
      }
    )
    writeLines(c(sprintf("##### %s, block %d: %s", pg, i, code[[i]][1]), printed, ""), con)
    if (failed) {
      n_errors <- n_errors + 1
      cat(sprintf("  ERROR in %s, block %d (%s): %s\n", pg, i, code[[i]][1], sub("^ERROR: ", "", printed[1])))
    }
  }

  setwd(old_wd)
  while (!is.null(dev.list())) dev.off()
  total_errors <- total_errors + n_errors
  cat(sprintf("%-20s %2d code blocks, %d errors\n", pg, length(code), n_errors))
}

close(con)
cat("\nPrinted output saved to", out_file, "\n")
if (total_errors) cat(total_errors, "code block(s) failed; see above.\n")
