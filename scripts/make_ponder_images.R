# Recreate the figures and table images on the "Data Analysis with pondeR" pages
# (images/ponder/*.png).
#
# Run this after pondeR changes or after you edit the code behind a figure.
# In RStudio or the R console, with the repository folder as the working directory:
#
#   setwd("C:/Users/you/Documents/GitHub/data-analysis-in-R-for-complete-beginners")  # if needed
#   source("scripts/make_ponder_images.R")
#
# To write the images to another folder first (e.g. to compare old and new):
#
#   Sys.setenv(PONDER_IMG = "new_images")
#   source("scripts/make_ponder_images.R")
#   Sys.unsetenv("PONDER_IMG")
#
# From a terminal (if Rscript is on your PATH): Rscript scripts/make_ponder_images.R
#
# Each block below repeats the code shown on the page named in its heading, so the
# images match what learners get when they run that code.
#
# Packages needed besides pondeR and the tidyverse: patchwork, gt, gtsummary, webshot2.
# Table images are rendered by a Chromium-based browser. If Google Chrome is not
# installed, the script uses Microsoft Edge on Windows.
#
# The current images were checked against pondeR commit 98741ba on GitHub (R 4.5.2).

if (!file.exists("data/hypertension_trial.csv")) {
  stop("Set the working directory to the repository folder first, then source(\"scripts/make_ponder_images.R\")")
}

suppressPackageStartupMessages({
  library(pondeR)
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(patchwork)
})

IMG <- Sys.getenv("PONDER_IMG", "images/ponder")
dir.create(IMG, recursive = TRUE, showWarnings = FALSE)

# gt::gtsave() needs Chrome for PNG output; fall back to Edge when Chrome is missing.
edge <- "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
if (!nzchar(Sys.getenv("CHROMOTE_CHROME")) && file.exists(edge) &&
    is.null(suppressMessages(chromote::find_chrome()))) {
  Sys.setenv(CHROMOTE_CHROME = edge)
}

save_fig <- function(p, name, w = 7, h = 5) {
  ggsave(file.path(IMG, name), p, width = w, height = h, dpi = 150, bg = "white")
  cat("saved", name, "\n")
}
save_tab <- function(t, name, ...) {
  gt::gtsave(t, file.path(IMG, name), zoom = 1.5, expand = 10, ...)
  cat("saved", name, "\n")
}

# Same data preparation as _includes/ponder_setup.md, but reading the local copy.
trial <- read_csv("data/hypertension_trial.csv", show_col_types = FALSE) |>
  mutate(
    arm               = factor(arm, levels = c("Placebo", "Drug A", "Drug B")),
    sbp_change        = sbp_week12 - sbp_baseline,
    controlled_week4  = if_else(sbp_week4  < 140, "Yes", "No"),
    controlled_week12 = if_else(sbp_week12 < 140, "Yes", "No")
  )


# ---- descriptives.md ---------------------------------------------------------

tab_quick <- run_summarytable(
  trial,
  summarize_what = c("age", "sex", "smoker", "bmi", "sbp_baseline", "crp_baseline")
)
save_tab(tab_quick, "table_overall.png")

table1 <- run_summarytable(
  trial,
  summarize_what   = c("age", "sex", "smoker", "bmi", "sbp_baseline", "crp_baseline"),
  split_by         = "arm",
  split_by_header  = "Treatment arm",
  rename_variables = list(
    age          ~ "Age (years)",
    sex          ~ "Sex",
    smoker       ~ "Current smoker",
    bmi          ~ "BMI (kg/m²)",
    sbp_baseline ~ "Systolic BP (mmHg)",
    crp_baseline ~ "CRP (mg/L)"
  ),
  table_name = "Table 1. Baseline characteristics by treatment arm"
)
save_tab(table1, "table1_by_arm.png")

tab_med <- run_summarytable(
  trial,
  summarize_what        = c("crp_baseline", "crp_week12"),
  split_by              = "arm",
  continuous_statistics = "medianIQR",
  rename_variables      = list(crp_baseline ~ "CRP at baseline (mg/L)",
                               crp_week12   ~ "CRP at week 12 (mg/L)"),
  table_name            = "CRP by treatment arm, median (IQR)"
)
save_tab(tab_med, "table_crp_median.png")

table2 <- run_summarytable(
  trial,
  summarize_what   = c("sbp_change", "hr_week12", "crp_week12", "dizziness", "dry_cough", "controlled_week12"),
  split_by         = "arm",
  split_by_header  = "Treatment arm",
  rename_variables = list(
    sbp_change        ~ "Change in SBP, week 12 minus baseline (mmHg)",
    hr_week12         ~ "Heart rate at week 12 (bpm)",
    crp_week12        ~ "CRP at week 12 (mg/L)",
    dizziness         ~ "Dizziness",
    dry_cough         ~ "Dry cough",
    controlled_week12 ~ "BP controlled at week 12 (< 140 mmHg)"
  ),
  add_inferential_pvalues = TRUE,
  table_name = "Table 2. Outcomes at week 12 by treatment arm"
)
save_tab(table2, "table2_outcomes.png")

# Exercise solution
tab_sex <- run_summarytable(
  trial,
  summarize_what          = c("age", "smoker", "bmi", "sbp_baseline"),
  split_by                = "sex",
  add_inferential_pvalues = TRUE,
  rename_variables        = list(age          ~ "Age (years)",
                                 smoker       ~ "Current smoker",
                                 bmi          ~ "BMI (kg/m²)",
                                 sbp_baseline ~ "Systolic BP (mmHg)")
)
save_tab(tab_sex, "table_ex_by_sex.png")


# ---- assumptions.md ----------------------------------------------------------

p1 <- ggplot(trial, aes(x = sbp_baseline)) +
  geom_histogram(bins = 15, fill = "#2C7FB8", color = "white") +
  labs(title = "A. Baseline SBP: histogram", x = "Systolic BP (mmHg)", y = "Count") +
  theme_classic(base_size = 11)
p2 <- ggplot(trial, aes(sample = sbp_baseline)) +
  stat_qq() + stat_qq_line(color = "red") +
  labs(title = "B. Baseline SBP: Q-Q plot", x = "Theoretical quantiles", y = "Sample quantiles") +
  theme_classic(base_size = 11)
p3 <- ggplot(trial, aes(x = crp_baseline)) +
  geom_histogram(bins = 15, fill = "#D95F02", color = "white") +
  labs(title = "C. Baseline CRP: histogram", x = "CRP (mg/L)", y = "Count") +
  theme_classic(base_size = 11)
p4 <- ggplot(trial, aes(sample = crp_baseline)) +
  stat_qq() + stat_qq_line(color = "red") +
  labs(title = "D. Baseline CRP: Q-Q plot", x = "Theoretical quantiles", y = "Sample quantiles") +
  theme_classic(base_size = 11)
save_fig((p1 + p2) / (p3 + p4), "normality_plots.png", w = 8, h = 6)


# ---- two_groups.md -----------------------------------------------------------

placebo_vs_b <- trial |>
  filter(arm %in% c("Placebo", "Drug B")) |>
  mutate(arm = droplevels(arm))

p <- plot_diff(placebo_vs_b, outcome = "hr_week12", group = "arm", plot_type = "violin",
               xlab = "Treatment arm", ylab = "Heart rate at week 12 (bpm)")$plots[[1]]
save_fig(p, "two_groups_hr_violin.png", 6, 5)

p <- plot_diff(trial, outcome = "crp_baseline", group = "smoker",
               xlab = "Current smoker", ylab = "Baseline CRP (mg/L)")$plots[[1]]
save_fig(p, "two_groups_crp_smoker.png", 6, 5)


# ---- paired.md ---------------------------------------------------------------

drug_a_long <- trial |>
  filter(arm == "Drug A") |>
  select(patient_id, sbp_baseline, sbp_week12) |>
  pivot_longer(cols = c(sbp_baseline, sbp_week12), names_to = "time",
               names_prefix = "sbp_", values_to = "sbp") |>
  mutate(time = factor(time, levels = c("baseline", "week12")))

p <- plot_diff(drug_a_long, outcome = "sbp", group = "time", paired = TRUE,
               plot_title = "Drug A: systolic BP before and after 12 weeks",
               xlab = "Time point", ylab = "Systolic BP (mmHg)")$plots[[1]]
save_fig(p, "paired_sbp_drugA.png", 6, 5)

p <- ggplot(drug_a_long, aes(x = time, y = sbp, group = patient_id)) +
  geom_line(color = "grey60") +
  geom_point(color = "#2C7FB8", size = 2) +
  labs(title = "Each line is one Drug A patient", x = "Time point", y = "Systolic BP (mmHg)") +
  theme_classic(base_size = 11)
save_fig(p, "paired_spaghetti_drugA.png", 6, 5)


# ---- three_groups.md ---------------------------------------------------------

p <- plot_diff(trial, outcome = "sbp_change", group = "arm",
               plot_title = "Change in systolic BP after 12 weeks",
               xlab = "Treatment arm", ylab = "Week 12 minus baseline (mmHg)")$plots[[1]]
save_fig(p, "three_groups_sbp_change.png", 6.5, 5)

p <- plot_diff(trial, outcome = "hr_week12", group = "arm",
               plot_title = "Heart rate at week 12",
               xlab = "Treatment arm", ylab = "Heart rate (bpm)")$plots[[1]]
save_fig(p, "three_groups_hr.png", 6.5, 5)

res_multi <- run_diff(trial, outcome = c("sbp_change", "hr_week12", "crp_week12"),
                      group = "arm", summary_table = TRUE)
# A wide browser window, so the table is not cut off on the right.
save_tab(as_gt(res_multi$summary_table), "three_groups_summary_table.png",
         vwidth = 1900, vheight = 600)


# ---- repeated_measures.md ----------------------------------------------------

sbp_long <- trial |>
  select(patient_id, arm, sbp_baseline, sbp_week4, sbp_week12) |>
  pivot_longer(cols = c(sbp_baseline, sbp_week4, sbp_week12), names_to = "time",
               names_prefix = "sbp_", values_to = "sbp") |>
  mutate(time = factor(time, levels = c("baseline", "week4", "week12")))

sum_df <- sbp_long |>
  group_by(arm, time) |>
  summarise(mean_sbp = mean(sbp), se = sd(sbp) / sqrt(n()), .groups = "drop")

p <- ggplot(sum_df, aes(x = time, y = mean_sbp, color = arm, group = arm)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  geom_errorbar(aes(ymin = mean_sbp - se, ymax = mean_sbp + se), width = 0.1) +
  labs(title = "Mean systolic BP over time by treatment arm",
       subtitle = "Points are means; error bars are \u00b1 1 standard error",
       x = "Time point", y = "Systolic BP (mmHg)", color = "Arm") +
  theme_classic(base_size = 11)
save_fig(p, "rm_profile_plot.png", 7, 5)


# ---- categorical.md ----------------------------------------------------------
# arrange_x is needed because plot_bar() sorts the bars alphabetically.

p <- plot_bar(trial, x_axis = "arm", by = "dizziness", plot_type = "filled",
              show_y_as = "p", show_values = TRUE,
              arrange_x = c("Placebo", "Drug A", "Drug B"),
              x_axis_label = "Treatment arm", legend = "Dizziness",
              title = "Dizziness by treatment arm")
save_fig(p, "categorical_dizziness_bar.png", 6.5, 5)

p <- plot_bar(trial, x_axis = "arm", by = "dry_cough", plot_type = "dodged",
              show_values = TRUE,
              arrange_x = c("Placebo", "Drug A", "Drug B"),
              x_axis_label = "Treatment arm", legend = "Dry cough",
              title = "Dry cough by treatment arm")
save_fig(p, "categorical_cough_bar.png", 6.5, 5)


# ---- correlation.md ----------------------------------------------------------

p <- ggplot(trial, aes(x = bmi, y = sbp_baseline)) +
  geom_point(color = "#2C7FB8", alpha = 0.7) +
  geom_smooth(method = "lm", color = "black") +
  labs(title = "Baseline SBP rises with BMI",
       x = "BMI (kg/m²)", y = "Baseline systolic BP (mmHg)") +
  theme_classic(base_size = 11)
suppressMessages(suppressWarnings(save_fig(p, "corr_scatter_bmi_sbp.png", 6, 4.5)))

clinical_vars <- trial |> select(age, bmi, sbp_baseline, hr_week12, crp_baseline)
# Full matrix on purpose: show_triangle = "lower" currently keeps the upper triangle.
p <- plot_heatmap(clinical_vars, show_coef = TRUE,
                  plot_title = "Correlations among clinical variables")
save_fig(p, "corr_heatmap_ponder.png", 6.5, 5.5)


# ---- linear_regression.md ----------------------------------------------------

model_multi <- lm(sbp_baseline ~ age + bmi + sex + smoker, data = trial)

png(file.path(IMG, "linreg_diagnostics.png"), width = 8, height = 7, units = "in", res = 150)
par(mfrow = c(2, 2))
plot(model_multi)
invisible(dev.off())
cat("saved linreg_diagnostics.png\n")

tbl <- gtsummary::tbl_regression(
  model_multi,
  label = list(age ~ "Age (years)", bmi ~ "BMI (kg/m²)", sex ~ "Sex", smoker ~ "Current smoker")
) |>
  gtsummary::as_gt()
save_tab(tbl, "linreg_table.png")


# ---- logistic_regression.md --------------------------------------------------

adjusted <- run_logreg(trial, y = "controlled_week12",
                       indep = c("arm", "age", "sex", "bmi", "smoker"), ref = "No")
or_data <- adjusted |> filter(Predictor != "(Intercept)")

p <- plot_oddsratio(or_data, or = "OR", low = "95% CI lower", high = "95% CI upper",
                    feature_col = "Predictor",
                    plot_title = "Adjusted odds of BP control at week 12")
save_fig(p, "logreg_oddsratio.png", 6.5, 4.5)


# ---- exporting.md ------------------------------------------------------------

fig1 <- plot_diff(
  trial,
  outcome        = "sbp_change",
  group          = "arm",
  plot_type      = "violin",
  colors         = c("grey70", "#0072B2", "#E69F00"),
  show_p_numeric = TRUE,
  plot_title     = "Figure 1. Change in systolic BP after 12 weeks",
  xlab           = "Treatment arm",
  ylab           = "Week 12 minus baseline (mmHg)"
)$plots[[1]]
fig1 <- fig1 + labs(caption = "Simulated data for teaching purposes")
save_fig(fig1, "export_custom_plot.png", 7, 5)

cat("\nDone:", length(list.files(IMG, pattern = "[.]png$")), "PNG files in", IMG, "\n")
