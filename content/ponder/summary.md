---
section: Data Analysis with pondeR
nav_order: 14
title: Summary and Test Cheat Sheet
topics: summary, cheat sheet, which test, next steps
---

# **Congratulations!**

You have analysed a complete clinical trial: you described the patients, checked assumptions, compared groups, tested associations, fitted regression models, and exported publication-ready tables and figures.

{% capture text %}
Click a question to open the page that covers it.

| Your question | Outcome | Groups / design | Parametric test | Non-parametric test | pondeR | Base R |
|:--|:--|:--|:--|:--|:--|:--|
| [Describe the sample](descriptives.html) | any | any | mean ± SD | median (IQR) | `run_summarytable()` | `summary()`, `group_by()` + `summarise()` |
| [Do 2 groups differ?](two_groups.html) | numeric | 2 independent | Student's t (equal variances), Welch's t (unequal) | Mann-Whitney U | `run_diff()` | `t.test()`, `wilcox.test()` |
| [Did it change?](paired.html) | numeric | same patients, 2 times | Paired t | Wilcoxon signed-rank | `run_diff(paired = TRUE, subject_id = )` | `t.test(paired = TRUE)`, `wilcox.test(paired = TRUE)` |
| [Do 3+ groups differ?](three_groups.html) | numeric | 3+ independent | One-way ANOVA + Tukey; Welch's ANOVA + Games-Howell | Kruskal-Wallis + Dunn | `run_diff()` | `aov()` + `TukeyHSD()`, `oneway.test()`, `kruskal.test()` |
| [Did it change over time?](repeated_measures.html) | numeric | same patients, 3+ times | Repeated measures ANOVA | Friedman | `run_diff(within = , subject_id = )` | `friedman.test()` |
| [Do groups change differently over time?](repeated_measures.html) | numeric | groups × times | Mixed ANOVA | (advanced) | `run_diff(group = , within = , subject_id = )` | |
| [Are two categories linked?](categorical.html) | categorical | independent | Chi-square (expected counts ≥ 5) | Fisher's exact (expected < 5) | `run_assoc()` | `chisq.test()`, `fisher.test()` |
| [Did a Yes/No change?](categorical.html) | categorical | same patients, 2 times | McNemar | | `run_assoc(paired = TRUE)` | `mcnemar.test()` |
| [Do two numbers move together?](correlation.html) | numeric × numeric | | Pearson's r | Spearman's rho, Kendall's tau | `run_correl()`, `plot_heatmap()` | `cor.test()` |
| [What predicts a number?](linear_regression.html) | numeric | several predictors | Linear regression | | (use `lm()`) | `lm()` |
| [What predicts Yes/No?](logistic_regression.html) | binary | several predictors | Logistic regression | | `run_logreg()`, `plot_oddsratio()` | `glm(family = binomial)` |
{% endcapture %}
{% include question.html header="Which test should I use?" text=text %}

{% capture text %}
| Task | Function | Key arguments |
|:--|:--|:--|
| Table 1 | `run_summarytable()` | `summarize_what`, `split_by`, `rename_variables`, `add_inferential_pvalues` |
| Compare groups (numeric) | `run_diff()` | `outcome`, `group`, `paired`, `subject_id`, `within`, `test_type`, `summary_table` |
| Plot group comparisons | `plot_diff()` | same as `run_diff()`, plus `plot_type`, `plot_title`, `xlab`, `ylab` |
| Compare groups (categorical) | `run_assoc()` | `var1`, `var2`, `paired` |
| Bar charts | `plot_bar()` | `x_axis`, `by`, `plot_type`, `show_y_as`, `arrange_x` |
| Correlations | `run_correl()` | `y`, `z`, `method`, `summary_table_only`, `interpretation` |
| Correlation heatmap | `plot_heatmap()` | `show_coef`, `plot_title` |
| Logistic regression | `run_logreg()` | `y`, `indep`, `confounders`, `ref`, `crude`, `ref_levels` |
| Forest plot | `plot_oddsratio()` | `or`, `low`, `high`, `feature_col` |
| Save figures | `save_plots()` | `filename`, `folder`, `format` |
| Save tables | `save_excel()` | `filename`, `folder` |
| Data helpers | `has_na()`, `select_numvars()`, `select_catvars()` | |

Look up any function with `?run_diff` in R, or browse the [pondeR reference pages](https://jllcalorio.github.io/pondeR/reference/).
{% endcapture %}
{% include question.html header="pondeR functions you have used" text=text %}

{% capture text %}
1. **Look** at the data: `glimpse()`, `has_na()`, histograms, and scatter plots.
2. **Describe** it: `run_summarytable()`.
3. **Check assumptions** (pondeR does this, but read `$assumptions`).
4. **Test**, choosing paired or independent based on the **study design**.
5. Report the **effect size** and **confidence interval**, not just the p-value.
6. **Visualize** the result.
7. **Export** tables and figures for your report.
{% endcapture %}
{% include question.html header="The analysis workflow" text=text %}

{% capture text %}
- **Use your own data.** Take a dataset from your research or a class project and repeat this workflow.
- **Read the help pages.** Every pondeR function has examples: `example(run_diff)`.
- **Learn more statistics:** sample size calculation, survival analysis, mixed-effects models, and ROC curves (`run_auc()` in pondeR).
- **Coming in a future edition of this workshop:** pondeR's tools for **metabolomics** and **metagenomics** data (fold change, volcano plots, PCA, PLS-DA, and LEfSe).
{% endcapture %}
{% include question.html header="Next steps" text=text %}

{% capture text %}
Statistics software makes calculations easy. **Thinking** remains your job: Was the study designed well? Are the groups truly comparable? Is the effect large enough to matter to a patient? pondeR gives you more time to answer those questions.
{% endcapture %}
{% include alert.html text=text color=secondary %}
