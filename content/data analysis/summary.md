---
section: Data Analysis with R
nav_order: 12
title: Summary
topics: summary, next steps
---

# **Congratulations!** 

You've completed the Data Analysis with R section and significantly expanded your data analysis capabilities. Let's review what you've accomplished:

In this section, you learned how to use R for real-world data analysis, focusing on tools like `dplyr`, `ggplot2`, and **base R**'s stats package. The goal was to equip you with practical skills to clean, transform, analyze, and visualize data effectively.

{% include question.html header="What You've Learned" text="

- **[Introduction to Data Frames](data_frame.html)** — Understanding vectors and data frames, the foundation of data manipulation in R.
- **[Reading and Loading Data](reading_data.html)** — Importing data from CSV, Excel, and other sources using `readr` and **base R**.
- **[Data Querying and Selection](query_select.html)** — Selecting specific rows, columns, and subsets using conditions and `dplyr` verbs.
- **[Data Filtering and Transformation](filter_transform.html)** — Grouping, aggregating with `summarise()`, and creating new variables with `mutate()`.
- **[Data Visualization](visualization.html)** — Creating effective visualizations using `ggplot2` to explore and communicate insights.
- **[Statistical Analysis](statistical_analysis.html)** — Applying `descriptive statistics`, `t-tests`, `ANOVA`, `chi-square` tests, `correlation`, and `regression` techniques.
- **[Exercises](exercises.html)** — Hands-on practice covering visualization, `t-tests`, and `logistic regression`.
" %}

{% include question.html header="Learning Outcomes" text="

By the end of this module, you were able to:

- Load and explore real-world datasets using data frames and `dplyr`.
- Perform data cleaning, transformation, and aggregation tasks.
- Create insightful visualizations to understand data patterns and trends.
- Conduct statistical analyses to test hypotheses and model relationships.
- Apply regression models for predictive insights.
" %}

{% include question.html header="Next Steps" text="

After mastering these foundational skills, you can continue by:

- Moving on to **[Data Analysis with pondeR](../ponder/intro.html)**, the next section of this workshop, where you will run a complete statistical analysis of a clinical trial with automatic assumption checks, effect sizes, and publication-ready tables and figures.
- Learning **Advanced Data Analysis** techniques such as multivariate regression, clustering, and time series analysis in R.
- Exploring **Machine Learning with R** using packages like `caret`, `tidymodels`, or `xgboost`.
- Practicing **Data Communication** using interactive dashboards with `shiny` or `flexdashboard`.
" %}

{% capture text %}
Remember:

The best way to master R is through consistent practice.

Type out the examples.

Experiment with your own variations.

Break your code. Fix it. Learn from it.

Every dataset you explore sharpens your analytical mindset — and every insight you uncover brings you one step closer to making data-driven decisions in healthcare and beyond.
{% endcapture %}
{% include alert.html text=text color=secondary %}