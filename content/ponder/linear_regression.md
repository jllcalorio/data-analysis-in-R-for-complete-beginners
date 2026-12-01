---
section: Data Analysis with pondeR
nav_order: 10
title: Linear Regression
topics: linear regression, multiple regression, lm, residuals, assumptions, ANCOVA, gtsummary
---

Correlation tells you **whether** two variables move together. **Linear regression** tells you **how much** the outcome changes for each unit of a predictor, and lets you include **several predictors at once**.

| Type | Example |
|:--|:--|
| **Simple** linear regression (1 predictor) | SBP = intercept + slope × BMI |
| **Multiple** linear regression (2+ predictors) | SBP = intercept + b₁ × age + b₂ × BMI + b₃ × sex + b₄ × smoker |

The outcome must be **numeric**. (For a Yes/No outcome, use **[logistic regression](logistic_regression.html)** on the next page.)

ℹ️ **pondeR does not have its own linear regression function.** Base R's `lm()` already does the job well, so this page uses `lm()`, plus the `performance` and `gtsummary` packages, which are installed together with pondeR.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

{% capture text %}
**Clinical question:** How much does baseline SBP increase per unit of BMI?

The formula `sbp_baseline ~ bmi` reads *"SBP predicted by BMI"*:

```r
model_simple <- lm(sbp_baseline ~ bmi, data = trial)
summary(model_simple)
```

```r
Call:
lm(formula = sbp_baseline ~ bmi, data = trial)

Residuals:
     Min       1Q   Median       3Q      Max 
-26.6103  -6.3911  -0.0488   6.5128  18.6224 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept) 121.4533     5.9410  20.443  < 2e-16 ***
bmi           1.0961     0.2244   4.884 3.38e-06 ***
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Residual standard error: 9.211 on 115 degrees of freedom
  (3 observations deleted due to missingness)
Multiple R-squared:  0.1718,	Adjusted R-squared:  0.1646 
F-statistic: 23.86 on 1 and 115 DF,  p-value: 3.385e-06
```

**How to read it:**

- **Slope (`bmi` Estimate) = 1.10:** each **1 kg/m²** increase in BMI is associated with **1.1 mmHg higher** SBP (p < 0.001).
- **Intercept = 121.5:** the predicted SBP when BMI = 0. It is needed to draw the line, but has no clinical meaning here (nobody has a BMI of 0).
- **R-squared = 0.17:** BMI explains **17%** of the variation in SBP. The other 83% comes from other factors.
- The p-value (3.385e-06) is **identical** to the Pearson correlation on the **[Correlation](correlation.html)** page: simple linear regression and Pearson's r test the same relationship.

Get the **95% confidence interval** of the slope with `confint()`:

```r
confint(model_simple)
```

```r
                  2.5 %     97.5 %
(Intercept) 109.6852591 133.221371
bmi           0.6515892   1.540667
```
{% endcapture %}
{% include question.html header="Simple linear regression" text=text %}

{% capture text %}
**Clinical question:** Which patient characteristics are **independently** associated with baseline SBP?

Add predictors with `+`:

```r
model_multi <- lm(sbp_baseline ~ age + bmi + sex + smoker, data = trial)
summary(model_multi)
```

```r
Call:
lm(formula = sbp_baseline ~ age + bmi + sex + smoker, data = trial)

Residuals:
     Min       1Q   Median       3Q      Max 
-23.3805  -5.8123   0.4887   5.6181  16.2608 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept) 97.66621    7.57294  12.897  < 2e-16 ***
age          0.38391    0.08684   4.421 2.28e-05 ***
bmi          1.08958    0.21002   5.188 9.56e-07 ***
sexMale      3.66462    1.58385   2.314   0.0225 *  
smokerYes    3.08072    1.73036   1.780   0.0777 .  
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Residual standard error: 8.284 on 112 degrees of freedom
  (3 observations deleted due to missingness)
Multiple R-squared:  0.3476,	Adjusted R-squared:  0.3243 
F-statistic: 14.92 on 4 and 112 DF,  p-value: 8.361e-10
```

Each coefficient is now **adjusted** for the other predictors, i.e., *holding the others constant*:

| Predictor | Interpretation | p |
|:--|:--|:--|
| `age` | each extra **year** adds **0.38 mmHg** | < 0.001 |
| `bmi` | each extra **kg/m²** adds **1.09 mmHg** | < 0.001 |
| `sexMale` | men are **3.7 mmHg higher** than women (the reference) | 0.023 |
| `smokerYes` | smokers are **3.1 mmHg higher** than non-smokers, but not significant | 0.078 |

**Adjusted R-squared = 0.32:** together, the four predictors explain about **32%** of the variation in SBP.

For categorical predictors, R compares each level with a **reference level** (the first level: `Female` for sex, `No` for smoker). That is why the rows are named `sexMale` and `smokerYes`.
{% endcapture %}
{% include question.html header="Multiple linear regression" text=text %}

{% capture text %}
Linear regression assumes:

1. **Linearity:** the relationship is a straight line.
2. **Independence:** each patient is counted once.
3. **Normality of residuals:** the prediction errors are normally distributed.
4. **Homoscedasticity:** the prediction errors have the same spread at all predicted values.
5. **No multicollinearity:** the predictors are not too strongly correlated with each other.

The `performance` package checks them in plain language:

```r
performance::check_normality(model_multi)
performance::check_heteroscedasticity(model_multi)
performance::check_collinearity(model_multi)
```

```r
OK: residuals appear as normally distributed (p = 0.348).
OK: Error variance appears to be homoscedastic (p = 0.649).
# Check for Multicollinearity

Low Correlation

   Term  VIF   VIF 95% CI adj. VIF Tolerance Tolerance 95% CI
    age 1.02 [1.00, 1.08]     1.01      0.98     [0.93, 1.00]
    bmi 1.08 [1.00, 1.20]     1.04      0.92     [0.84, 1.00]
    sex 1.07 [1.00, 1.17]     1.03      0.94     [0.85, 1.00]
 smoker 1.01 [1.00, 1.06]     1.01      0.99     [0.94, 1.00]
```

All checks pass. **VIF** (variance inflation factor) values below **5** mean the predictors are not too strongly related to each other.

Base R's **diagnostic plots** show the same things visually:

```r
par(mfrow = c(2, 2))   # 2 × 2 grid of plots
plot(model_multi)
par(mfrow = c(1, 1))   # back to one plot at a time
```

{% include figure.html img="ponder/linreg_diagnostics.png" alt="Four diagnostic plots of the multiple linear regression model" width="85%" %}

- **Residuals vs Fitted:** points scattered randomly around 0 with a flat red line, so the relationship is **linear**.
- **Q-Q Residuals:** points close to the diagonal, so the residuals are **normal**.
- **Scale-Location:** a roughly flat line, so the spread is **constant** (homoscedastic).
- **Residuals vs Leverage:** no points beyond the dashed Cook's distance lines, so **no single patient** dominates the model.
{% endcapture %}
{% include question.html header="Checking the assumptions of linear regression" text=text %}

{% capture text %}
`tbl_regression()` from the `gtsummary` package turns a model into a report-ready table:

```r
gtsummary::tbl_regression(
  model_multi,
  label = list(age ~ "Age (years)", bmi ~ "BMI (kg/m²)",
               sex ~ "Sex", smoker ~ "Current smoker")
)
```

{% include figure.html img="ponder/linreg_table.png" alt="Regression table with coefficients, confidence intervals and p-values" width="60%" %}
{% endcapture %}
{% include question.html header="A publication-ready regression table" text=text %}

{% capture text %}
On **Two Independent Groups**, a Student's t-test comparing SBP between women and men gave **t = 3.08, p = 0.0025**. Now fit a regression with `sex` as the only predictor:

```r
summary(lm(sbp_baseline ~ sex, data = trial))$coefficients
```

```r
              Estimate Std. Error    t value      Pr(>|t|)
(Intercept) 147.413793   1.264683 116.561829 1.078292e-123
sexMale       5.424917   1.759448   3.083305  2.549393e-03
```

The **same t and p-value**. The intercept is the mean for women (147.4) and the `sexMale` coefficient is the difference for men (+5.4). A t-test, ANOVA, and linear regression are all members of the **same family of models**.
{% endcapture %}
{% include question.html header="Regression and the t-test are the same model" text=text %}

{% capture text %}
On **Three or More Groups**, you compared the arms using the **change** in SBP. An even better analysis for a trial is to predict **week-12 SBP** from the **arm**, while **adjusting for baseline SBP**. This is called **ANCOVA** (analysis of covariance).

1. Fit `lm(sbp_week12 ~ sbp_baseline + arm, data = trial)`.
2. By how many mmHg did each drug lower SBP compared with placebo, after adjusting for baseline?
3. Check the normality and homoscedasticity of the residuals.
{% endcapture %}
{% capture solution %}
```r
model_ancova <- lm(sbp_week12 ~ sbp_baseline + arm, data = trial)
summary(model_ancova)
round(confint(model_ancova), 2)
```

```r
Call:
lm(formula = sbp_week12 ~ sbp_baseline + arm, data = trial)

Residuals:
     Min       1Q   Median       3Q      Max 
-19.1625  -3.6031  -0.1621   3.8651  12.8718 

Coefficients:
              Estimate Std. Error t value Pr(>|t|)    
(Intercept)   -2.28804    8.10731  -0.282    0.778    
sbp_baseline   0.99810    0.05337  18.703  < 2e-16 ***
armDrug A    -11.27576    1.29405  -8.714 2.41e-14 ***
armDrug B     -7.27842    1.29743  -5.610 1.40e-07 ***
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Residual standard error: 5.786 on 116 degrees of freedom
Multiple R-squared:  0.7912,	Adjusted R-squared:  0.7858 
F-statistic: 146.5 on 3 and 116 DF,  p-value: < 2.2e-16

              2.5 % 97.5 %
(Intercept)  -18.35  13.77
sbp_baseline   0.89   1.10
armDrug A    -13.84  -8.71
armDrug B     -9.85  -4.71
```

After adjusting for baseline SBP, compared with placebo:

- **Drug A** lowered week-12 SBP by **11.3 mmHg** (95% CI 8.7 to 13.8, p < 0.001).
- **Drug B** lowered week-12 SBP by **7.3 mmHg** (95% CI 4.7 to 9.9, p < 0.001).

Because `arm` is a factor with **Placebo first**, Placebo is the reference level. This is why you set the factor levels on **Getting Ready**.

```r
performance::check_normality(model_ancova)
performance::check_heteroscedasticity(model_ancova)
```

```r
OK: residuals appear as normally distributed (p = 0.651).
OK: Error variance appears to be homoscedastic (p = 0.984).
```

Both assumptions hold.
{% endcapture %}
{% include question.html header="Exercise: Adjusting for baseline (ANCOVA)" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- Use `lm(outcome ~ predictor1 + predictor2, data = )` for a **numeric** outcome.
- Each **slope** is the change in the outcome per unit of the predictor, **holding the other predictors constant**.
- **R-squared** is the proportion of variation explained.
- Check the assumptions with `performance::check_normality()`, `check_heteroscedasticity()`, `check_collinearity()`, and `plot(model)`.
- `gtsummary::tbl_regression()` makes a publication-ready table.
{% endcapture %}
{% include alert.html text=text color=secondary %}
