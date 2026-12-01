---
section: Data Analysis with pondeR
nav_order: 12
title: Exporting Tables and Figures
topics: save_plots, save_excel, gtsave, Word, Excel, customize plots
---

An analysis is only useful once you can **share** it: in a thesis, a manuscript, a poster, or a report to your adviser. This page shows how to **polish** pondeR figures and **save** figures and tables to files.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

{% capture text %}
Every pondeR plot function accepts arguments for titles, labels, colours, and text size:

```r
fig1 <- plot_diff(
  trial,
  outcome        = "sbp_change",
  group          = "arm",
  plot_type      = "violin",                            # or "boxplot"
  colors         = c("grey70", "#0072B2", "#E69F00"),   # one colour per group
  show_p_numeric = TRUE,                                 # exact p-values instead of stars
  plot_title     = "Figure 1. Change in systolic BP after 12 weeks",
  xlab           = "Treatment arm",
  ylab           = "Week 12 minus baseline (mmHg)"
)$plots[[1]]
```

And because the result is an ordinary **ggplot2** object, you can keep adding layers with `+`:

```r
fig1 <- fig1 + labs(caption = "Simulated data for teaching purposes")
fig1
```

{% include figure.html img="ponder/export_custom_plot.png" alt="Customized violin plot with exact p-values and a caption" width="85%" %}

| Argument | What it changes |
|:--|:--|
| `plot_title`, `plot_subtitle`, `xlab`, `ylab` | text labels |
| `colors` | fill colours, one per group |
| `plot_type` | `"boxplot"` or `"violin"` |
| `show_p_numeric` | exact p-values instead of stars |
| `show_global_p` | adds the overall (omnibus) p-value |
| `base_size` | the size of **all** text (default 11) |
| `horizontal` | `TRUE` flips the plot sideways |
{% endcapture %}
{% include question.html header="Customize a pondeR plot" text=text %}

{% capture text %}
`save_plots()` saves one plot, or a whole list of plots, to a folder. The folder is created if it does not exist:

```r
save_plots(fig1, filename = "figure1_sbp_change", folder = "results")
```

```r
Plot saved [1/1]: C:\Users\you\Documents\results\figure1_sbp_change.png
```

- The default is **PNG at 300 dpi, 7 × 5 inches**, which is suitable for most journals.
- For a vector PDF (sharp at any size), add `format = "pdf"`. For PowerPoint, PNG works well.
- Change the size with `width = 8, height = 6` (in inches).
- To save **every plot** from a multi-outcome `plot_diff()`, pass the whole list: `save_plots(all_plots$plots, folder = "results")`. Each file is named after its outcome.

⚠️ You must give `filename`, `folder`, or both. pondeR never writes files to your computer unless you ask.

With plain `ggplot2`, the equivalent is `ggsave("results/figure1.png", fig1, width = 7, height = 5, dpi = 300)`.
{% endcapture %}
{% include question.html header="Save figures with save_plots()" text=text %}

{% capture text %}
`save_excel()` writes tables to an Excel workbook. Give it a **named list**, and each element becomes a **sheet**:

```r
res_anova <- run_diff(trial, outcome = "sbp_change", group = "arm")
adjusted  <- run_logreg(trial, y = "controlled_week12",
                        indep = c("arm", "age", "sex", "bmi", "smoker"), ref = "No")

save_excel(
  list(
    sbp_change = res_anova$data_summary,
    posthoc    = res_anova$posthoc_result,
    logistic   = adjusted
  ),
  filename = "trial_results",
  folder   = "results"
)
```

```r
File saved: C:\Users\you\Documents\results\trial_results.xlsx
```

The workbook has three sheets: `sbp_change`, `posthoc`, and `logistic`.

You can also pass a pondeR result **directly**. pondeR then saves each of its tables to a separate sheet:

```r
save_excel(res_anova, filename = "anova_full", folder = "results")
```

This workbook gets the sheets `posthoc_result`, `assumptions`, `data_summary`, and `raw_data`.

💡 If the file already exists, pondeR does not overwrite it. It adds a number instead, e.g. `trial_results (1).xlsx`. Use `overwrite = TRUE` to replace it.
{% endcapture %}
{% include question.html header="Save tables to Excel with save_excel()" text=text %}

{% capture text %}
`run_summarytable()` returns a **gt** table, and `as_gt()` turns a multi-outcome `run_diff()` summary into one. Save them with `gt::gtsave()`. The **file extension** decides the format:

```r
table1 <- run_summarytable(
  trial,
  summarize_what = c("age", "sex", "smoker", "bmi", "sbp_baseline"),
  split_by       = "arm"
)

gt::gtsave(table1, "results/table1.docx")   # Microsoft Word
gt::gtsave(table1, "results/table1.html")   # web page
```

The Word file opens as an **editable table** that you can paste into your manuscript.

ℹ️ Saving as an image (`"results/table1.png"`) also works, but it needs the **Google Chrome** browser (or another Chromium-based browser) on your computer.
{% endcapture %}
{% include question.html header="Save tables to Word with gt::gtsave()" text=text %}

{% capture text %}
| What | Function | Common formats |
|:--|:--|:--|
| Any pondeR or ggplot2 figure | `save_plots(plot, filename = , folder = )` | png, pdf, svg, jpeg, tiff |
| Data frames and pondeR results | `save_excel(list(...), filename = , folder = )` | xlsx |
| Summary tables (gt) | `gt::gtsave(table, "file.docx")` | docx, html, png, pdf |
{% endcapture %}
{% include question.html header="Summary: what to save, and how" text=text %}

{% capture text %}
1. Make a box plot of **heart rate at week 12** by arm with a proper title and axis labels, exact p-values, and `base_size = 14`.
2. Save it as a **PDF** called `figure2_heart_rate` in a folder called `results`.
3. Save the `$posthoc_result` and `$assumptions` of the heart-rate `run_diff()` to one Excel file, one sheet each.
{% endcapture %}
{% capture solution %}
```r
# 1. Plot
fig2 <- plot_diff(
  trial,
  outcome        = "hr_week12",
  group          = "arm",
  show_p_numeric = TRUE,
  plot_title     = "Figure 2. Heart rate at week 12",
  xlab           = "Treatment arm",
  ylab           = "Heart rate (bpm)",
  base_size      = 14
)$plots[[1]]
fig2

# 2. Save as PDF
save_plots(fig2, filename = "figure2_heart_rate", folder = "results", format = "pdf")

# 3. Save tables to Excel
res_hr <- run_diff(trial, outcome = "hr_week12", group = "arm")

save_excel(
  list(posthoc = res_hr$posthoc_result, assumptions = res_hr$assumptions),
  filename = "heart_rate_results",
  folder   = "results"
)
```
{% endcapture %}
{% include question.html header="Exercise: Export your results" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- pondeR plots accept titles, labels, colours, and `base_size`, and they are **ggplot2** objects you can extend with `+`.
- `save_plots()` saves figures; `save_excel()` saves tables to Excel sheets; `gt::gtsave()` saves summary tables to Word or HTML.
- pondeR only writes files when you give a `filename` or `folder`.
{% endcapture %}
{% include alert.html text=text color=secondary %}
