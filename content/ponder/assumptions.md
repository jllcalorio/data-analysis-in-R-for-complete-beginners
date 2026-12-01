---
section: Data Analysis with pondeR
nav_order: 3
title: Checking Assumptions
topics: assumptions, normality, Shapiro-Wilk, Lilliefors, Levene, Q-Q plot, test selection
---

Every statistical test makes **assumptions** about the data. If the assumptions are badly violated, the p-value can be wrong. Choosing the right test therefore starts with **checking the assumptions**.

This page shows how to check them **by hand**, and then how pondeR checks them **for you**.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

# **The three assumptions you will meet most often**

{% capture text %}
| Assumption | Plain meaning | How to check |
|:--|:--|:--|
| **Independence** | Each patient is counted once and does not affect the others | From the **study design**, not from a test |
| **Normality** | The values (or the model's residuals) follow a bell-shaped curve | Histogram, Q-Q plot, Shapiro-Wilk or Lilliefors test |
| **Equal variances** (homogeneity of variance) | The groups have a similar spread | Compare SDs, Levene's test |

For **repeated measurements** of the same patients, there is a fourth: **sphericity**, which you will meet on the page **[Repeated Measures](repeated_measures.html)**.
{% endcapture %}
{% include question.html header="Independence, normality, equal variances" text=text %}

{% capture text %}
**Always look at your data before running a test.** A histogram shows the shape, and a **Q-Q plot** compares your data with a perfect normal distribution: if the points follow the red line, the data are approximately normal.

```r
library(patchwork)

p1 <- ggplot(trial, aes(x = sbp_baseline)) +
  geom_histogram(bins = 15, fill = "#2C7FB8", color = "white") +
  labs(title = "A. Baseline SBP: histogram", x = "Systolic BP (mmHg)", y = "Count") +
  theme_classic()

p2 <- ggplot(trial, aes(sample = sbp_baseline)) +
  stat_qq() +
  stat_qq_line(color = "red") +
  labs(title = "B. Baseline SBP: Q-Q plot", x = "Theoretical quantiles", y = "Sample quantiles") +
  theme_classic()

p3 <- ggplot(trial, aes(x = crp_baseline)) +
  geom_histogram(bins = 15, fill = "#D95F02", color = "white") +
  labs(title = "C. Baseline CRP: histogram", x = "CRP (mg/L)", y = "Count") +
  theme_classic()

p4 <- ggplot(trial, aes(sample = crp_baseline)) +
  stat_qq() +
  stat_qq_line(color = "red") +
  labs(title = "D. Baseline CRP: Q-Q plot", x = "Theoretical quantiles", y = "Sample quantiles") +
  theme_classic()

(p1 + p2) / (p3 + p4)
```

{% include figure.html img="ponder/normality_plots.png" alt="Histograms and Q-Q plots of baseline SBP and baseline CRP" width="100%" %}

- **Baseline SBP (A, B):** bell-shaped, and the points hug the line. **Approximately normal.**
- **Baseline CRP (C, D):** most values are low with a long tail to the right, and the points curve away from the line. **Right-skewed, not normal.** This is typical of inflammation markers and many lab values.
{% endcapture %}
{% include question.html header="Normality: look first" text=text %}

{% capture text %}
A **normality test** puts a number on what the plots show.

- **H₀ (null hypothesis):** the data come from a normal distribution.
- A **small p-value (< 0.05)** means the data are **not** normal.

The **Shapiro-Wilk test** is built into R:

```r
shapiro.test(trial$sbp_baseline)
shapiro.test(trial$crp_baseline)
```

```r
	Shapiro-Wilk normality test

data:  trial$sbp_baseline
W = 0.99099, p-value = 0.6259


	Shapiro-Wilk normality test

data:  trial$crp_baseline
W = 0.76927, p-value = 1.882e-12
```

SBP: p = 0.63, so normality is **not rejected**. CRP: p < 0.001, so CRP is **not normal**. The tests agree with the plots.

For larger samples, pondeR uses the **Lilliefors** test (from the `nortest` package, installed with pondeR):

```r
nortest::lillie.test(trial$sbp_baseline)
```

```r
	Lilliefors (Kolmogorov-Smirnov) normality test

data:  trial$sbp_baseline
D = 0.068182, p-value = 0.1866
```
{% endcapture %}
{% include question.html header="Normality: test it" text=text %}

{% capture text %}
When you **compare groups**, normality is checked **within each group**, not on the whole column. Combine `group_by()` and `summarise()`:

```r
trial |>
  group_by(sex) |>
  summarise(n = n(), shapiro_p = shapiro.test(sbp_baseline)$p.value)
```

```r
# A tibble: 2 × 3
  sex        n shapiro_p
  <chr>  <int>     <dbl>
1 Female    58     0.856
2 Male      62     0.398
```

Both groups look normal, so a **t-test** is appropriate for comparing SBP between women and men.
{% endcapture %}
{% include question.html header="Check normality within each group" text=text %}

{% capture text %}
Parametric tests such as Student's t-test and one-way ANOVA also assume that the groups have **similar spread**. First, compare the standard deviations:

```r
trial |>
  group_by(arm) |>
  summarise(mean_hr = mean(hr_week12), sd_hr = sd(hr_week12))
```

```r
# A tibble: 3 × 3
  arm     mean_hr sd_hr
  <fct>     <dbl> <dbl>
1 Placebo    74.9  6.66
2 Drug A     74.7  5.86
3 Drug B     67.2 10.0 
```

Heart rates in the Drug B arm are **much more spread out**: some patients respond strongly to the drug and others barely respond. **Levene's test** confirms it (the `car` package is installed with pondeR):

```r
car::leveneTest(hr_week12 ~ arm, data = trial)
```

```r
Levene's Test for Homogeneity of Variance (center = median)
       Df F value  Pr(>F)  
group   2  4.7004 0.01088 *
      117                  
```

- **H₀:** the variances are equal.
- p = 0.011, so the variances are **not** equal. A one-way ANOVA would be inappropriate here, and **Welch's ANOVA** should be used instead.
{% endcapture %}
{% include question.html header="Equal variances: Levene's test" text=text %}

# **How pondeR decides**

{% capture text %}
When you call `run_diff()` with the default `test_type = "auto"`, pondeR follows these rules:

| Design | Assumption checks | If normality fails | If only variances differ | If all OK |
|:--|:--|:--|:--|:--|
| **2 independent groups** | normality in each group, Levene's test | Mann-Whitney U | Welch's t-test | Student's t-test |
| **2 paired measurements** | normality of the **differences** | Wilcoxon signed-rank | (not needed) | Paired t-test |
| **3+ independent groups** | normality of the **residuals**, Levene's test | Kruskal-Wallis + Dunn's test | Welch's ANOVA + Games-Howell | One-way ANOVA + Tukey HSD |
| **3+ repeated measurements** | normality of residuals, **sphericity** (Mauchly) | (see Repeated Measures) | Greenhouse-Geisser correction | Repeated measures ANOVA |

**Normality test used:** Shapiro-Wilk when a group has fewer than 50 values, Lilliefors when it has 50 or more.

For **categorical** outcomes, `run_assoc()` uses the **chi-square test** when all expected counts are at least 5, and **Fisher's exact test** otherwise.
{% endcapture %}
{% include question.html header="The decision rules" text=text %}

{% capture text %}
Every `run_diff()` result stores the checks in `$assumptions`. Here is heart rate across the three arms:

```r
res_hr <- run_diff(trial, outcome = "hr_week12", group = "arm")
res_hr$assumptions
res_hr$test_used
```

```r
                    Check                Result    p-value Decision
1    Normality: residuals Lilliefors (K-S) test 0.44031289       OK
2 Homogeneity of variance         Levene's test 0.01087704 VIOLATED
[1] "Welch's ANOVA"
```

Normality was fine but the variances were not, so pondeR chose **Welch's ANOVA**. That is the same conclusion we reached by hand, and the Levene p-value (0.0109) is identical.

And here is CRP compared between smokers and non-smokers:

```r
res_crp <- run_diff(trial, outcome = "crp_baseline", group = "smoker")
res_crp$assumptions
res_crp$test_used
```

```r
                    Check                Result      p-value Decision
1           Normality: No Lilliefors (K-S) test 1.203637e-07 VIOLATED
2          Normality: Yes     Shapiro-Wilk test 7.145545e-03 VIOLATED
3 Homogeneity of variance         Levene's test 6.648759e-02       OK
[1] "Mann-Whitney U test (Wilcoxon rank-sum)"
```

Notice that pondeR used **Lilliefors** for the 87 non-smokers and **Shapiro-Wilk** for the 33 smokers. CRP is skewed in both groups, so it chose the non-parametric **Mann-Whitney U test**.
{% endcapture %}
{% include question.html header="See pondeR's checks with $assumptions" text=text %}

{% capture text %}
If you have a good reason (for example, a pre-registered analysis plan), you can **force** the type of test:

```r
res_forced <- run_diff(trial, outcome = "crp_baseline", group = "smoker",
                       test_type = "parametric")
res_forced$test_used
```

```r
[1] "Student's t-test (forced)"
```

pondeR adds **"(forced)"** to the name so that you, and your readers, know the assumptions were not met.

⚠️ **Normality tests have limits.** With very large samples, they flag tiny, harmless departures from normality. With very small samples, they miss large ones. **Always look at the histogram or Q-Q plot too**, and think about whether a result makes clinical sense.
{% endcapture %}
{% include question.html header="Overriding the automatic choice" text=text %}

{% capture text %}
1. Check whether `sbp_change` is normally distributed **within each treatment arm** using `shapiro.test()`.
2. Check whether the variance of `sbp_week12` is equal across the arms using `car::leveneTest()`.
3. Based on your answers, which test should be used to compare `sbp_week12` across the three arms? Confirm with `run_diff()`.
{% endcapture %}
{% capture solution %}
```r
# 1. Normality within each arm
trial |>
  group_by(arm) |>
  summarise(shapiro_p = shapiro.test(sbp_change)$p.value)
```

```r
# A tibble: 3 × 2
  arm     shapiro_p
  <fct>       <dbl>
1 Placebo     0.932
2 Drug A      0.109
3 Drug B      0.127
```

All p-values are above 0.05: `sbp_change` looks normal in every arm.

```r
# 2. Equal variances
car::leveneTest(sbp_week12 ~ arm, data = trial)
```

```r
Levene's Test for Homogeneity of Variance (center = median)
       Df F value Pr(>F)
group   2  0.7789 0.4613
      117               
```

p = 0.46: the variances are similar.

```r
# 3. Let pondeR confirm
res <- run_diff(trial, outcome = "sbp_week12", group = "arm")
res$assumptions
res$test_used
```

```r
                    Check                Result   p-value Decision
1    Normality: residuals Lilliefors (K-S) test 0.4217573       OK
2 Homogeneity of variance         Levene's test 0.4612934       OK
[1] "One-way ANOVA"
```

Both assumptions hold, so a **one-way ANOVA** is appropriate.
{% endcapture %}
{% include question.html header="Exercise: Check the assumptions yourself" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- Check **independence** from the study design, **normality** with plots and Shapiro-Wilk or Lilliefors tests, and **equal variances** with Levene's test.
- Check normality **within each group** (or on the residuals), not on the whole column.
- `run_diff()` runs these checks automatically, picks the test, and records everything in `$assumptions`.
- You can override the choice with `test_type`, but pondeR will label the test as **forced**.
{% endcapture %}
{% include alert.html text=text color=secondary %}
