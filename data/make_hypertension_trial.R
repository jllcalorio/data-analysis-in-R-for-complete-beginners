# make_hypertension_trial.R
#
# Creates data/hypertension_trial.csv, the SIMULATED dataset used in the
# "Data Analysis with pondeR" section of the workshop.
#
# The patients, drugs and numbers are made up. The data were simulated so
# that each statistical test in the workshop has something to find:
#
#   - sbp_*        systolic blood pressure (mmHg) at baseline, week 4 and
#                  week 12. Drug A lowers it the most, Drug B a little less,
#                  Placebo hardly at all. Baseline SBP rises with age, BMI,
#                  male sex and smoking.
#   - hr_week12    heart rate (bpm) at week 12. Drug B lowers it, but
#                  patients respond very differently (unequal variances).
#   - crp_*        C-reactive protein (mg/L), a right-skewed inflammation
#                  marker. Higher in smokers; Drug A lowers it a little.
#   - dizziness    a common side effect, most frequent with Drug B.
#   - dry_cough    a rare side effect, mostly with Drug A.
#   - bmi          has three missing values, as real data often do.
#
# Run this script from the repository root to recreate the CSV exactly.

set.seed(11)

n_arm <- 40
n     <- 3 * n_arm

arm    <- rep(c("Placebo", "Drug A", "Drug B"), each = n_arm)
sex    <- sample(c("Female", "Male"), n, replace = TRUE)
age    <- pmin(pmax(round(rnorm(n, 55, 9)), 35), 75)
smoker <- sample(c("No", "Yes"), n, replace = TRUE, prob = c(0.7, 0.3))
bmi    <- round(rnorm(n, 26.5, 3.8), 1)

sbp_baseline <- round(103.5 + 0.35 * age + 0.9 * bmi + 5 * (sex == "Male") +
                        3 * (smoker == "Yes") + rnorm(n, 0, 8))

drop_week4  <- c(Placebo = 2, `Drug A` = 8,  `Drug B` = 6)[arm]
drop_week12 <- c(Placebo = 3, `Drug A` = 15, `Drug B` = 11)[arm]
sbp_week4   <- round(sbp_baseline - drop_week4  + rnorm(n, 0, 5))
sbp_week12  <- round(sbp_baseline - drop_week12 + rnorm(n, 0, 6))

hr_week12 <- round(ifelse(arm == "Drug B", rnorm(n, 67, 10),
                   ifelse(arm == "Drug A", rnorm(n, 75, 6), rnorm(n, 76, 6))))

crp_baseline <- round(exp(rnorm(n, log(2) + 0.5 * (smoker == "Yes") +
                                  0.04 * (bmi - 26.5), 0.7)), 1)
crp_week12   <- round(crp_baseline *
                        exp(rnorm(n, c(Placebo = 0, `Drug A` = -0.35, `Drug B` = -0.1)[arm], 0.3)), 1)

dizziness <- ifelse(runif(n) < c(Placebo = 0.10,  `Drug A` = 0.18, `Drug B` = 0.40)[arm], "Yes", "No")
dry_cough <- ifelse(runif(n) < c(Placebo = 0.025, `Drug A` = 0.22, `Drug B` = 0.05)[arm], "Yes", "No")

trial <- data.frame(
  patient_id = sprintf("P%03d", seq_len(n)),
  arm, sex, age, smoker, bmi,
  sbp_baseline, sbp_week4, sbp_week12,
  hr_week12,
  crp_baseline, crp_week12,
  dizziness, dry_cough,
  row.names = NULL
)

trial$bmi[c(17, 58, 103)] <- NA

write.csv(trial, "data/hypertension_trial.csv", row.names = FALSE, na = "")
