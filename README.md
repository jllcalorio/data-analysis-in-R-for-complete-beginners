# **DMSFI-CRD R Workshop - 2027**

Welcome to my comprehensive R programming workshop! This intensive learning experience is designed to take you from complete beginner to confident R programmer with practical data analysis skills.

View this material online via [https://jllcalorio.github.io/data-analysis-in-R-for-complete-beginners/](https://jllcalorio.github.io/data-analysis-in-R-for-complete-beginners/).

# Workshop Overview

R has become one of the most widely used programming languages for statistics, data science, and research, enabling analysts and scientists to transform complex datasets into meaningful insights. This workshop provides a structured, hands-on introduction to the fundamentals of R programming and their application to real-world data analysis. We start from basic R concepts and data structures, move on to data manipulation and visualization, and finish with a complete statistical analysis of a clinical trial using the [pondeR](https://github.com/jllcalorio/pondeR) package.

The workshop has four parts:

| Part | Topics |
|:--|:--|
| **Beginning R** | Variables, data types, operators, vectors and lists, string formatting, control structures |
| **Intermediate R** | Writing functions, packages, errors and exception handling |
| **Data Analysis with R** | Data frames, reading data, querying, filtering and transforming with `dplyr`, visualization with `ggplot2`, first statistical tests in base R |
| **Data Analysis with pondeR** | Table 1, checking assumptions, t-tests, paired tests, one-way and Welch's ANOVA, repeated measures and mixed ANOVA, non-parametric tests, chi-square, Fisher's exact and McNemar's tests, correlation, linear and logistic regression, exporting tables and figures |

# Duration & Format

- **Duration:** 3-day intensive workshop
- **Format:** Hands-on learning with practical exercises (solutions are hidden behind a **View Solution** button)
- **Schedule:** 2027 (exact dates to be announced)
- **Delivery:** Interactive sessions with live coding demonstrations

# Learning Objectives

By the end of this workshop, participants will be able to:

## Technical Skills

- Master R Fundamentals: Understand variables, data types, vectors, factors, and basic programming concepts in R
- Write Reusable Code: Create custom functions and organize analyses using scripts and packages
- Work with Data Effectively: Import, clean, transform, and manage datasets using R
- Choose the Right Test: Check assumptions (normality, equal variances, sphericity) and choose between parametric and non-parametric tests
- Perform Data Analysis: Apply descriptive and inferential statistical methods to real-world data
- Create Data Visualizations: Generate informative and publication-ready graphs using R
- Debug and Troubleshoot: Identify and resolve common coding and data-related issues

## Practical Applications

- Import and export data from various file formats (CSV, Excel, text files)
- Filter, summarize, and transform datasets to extract meaningful insights
- Build a "Table 1" of participant characteristics for a research paper
- Perform statistical analyses such as t-tests, ANOVA (one-way, Welch's, repeated measures), non-parametric tests, chi-square tests, correlation, and linear and logistic regression
- Report effect sizes and confidence intervals, and create professional-quality tables and figures
- Build a strong foundation for advanced applications in data science, machine learning, and research analytics

# Target Audience

This workshop is designed for:

- Students in statistics, data science, computer science, biology, health sciences, business, or related fields
- Complete beginners with no prior programming experience
- Professionals looking to add R and data analysis skills to their toolkit
- Researchers who need to analyze and visualize data efficiently

# Prerequisites

- No programming experience required—we start from the fundamentals
- Basic computer literacy (file management and software installation)
- Willingness to learn and practice through hands-on activities
- A laptop with internet access for software installation and workshop exercises

# Who Will Benefit the Most

- Individuals seeking to develop data analysis and programming skills
- Students preparing for advanced coursework involving statistics or data science
- Researchers who want to perform reproducible analyses independently
- Professionals in business, healthcare, education, government, or research sectors who work with data
- Anyone interested in learning how to extract insights from data using R

# Expected Outcomes

## Immediate Skills (End of Workshop)

- Confidently write basic to intermediate R scripts
- Understand and apply fundamental programming concepts in R
- Import, clean, and manipulate datasets
- Choose, run, and interpret common statistical tests
- Create clear and effective data visualizations
- Debug common programming and data analysis errors independently

## Long-term Benefits

- **Career Advancement:** R is widely used in research, healthcare, government, finance, and data science industries
- **Research Capabilities:** Analyze your own datasets more efficiently and reproducibly
- **Problem-Solving:** Develop analytical and computational thinking skills
- **Foundation Building:** Prepare for advanced topics such as machine learning, predictive modeling, and bioinformatics
- **Automation:** Streamline repetitive data processing and reporting tasks

# Practical Projects

By workshop completion, participants will have:

- A collection of reusable R scripts and functions
- Several completed data analysis exercises and mini-projects
- A complete statistical analysis of a (simulated) clinical trial, from Table 1 to a forest plot
- A solid foundation for continued learning in R and data science

# Workshop Structure

## Day 1: Foundations of R

- Installing and setting up R and RStudio
- Introduction to the R environment
- Variables, data types, vectors, lists, and basic operations
- Basic programming concepts: `if` statements, loops, and functions

## Day 2: Programming and Data Wrangling

- Writing functions, using packages, and handling errors
- Working with data frames and tidy data principles
- Importing data, and querying, filtering, and transforming it with `dplyr`
- Data visualization using `ggplot2`

## Day 3: Statistical Analysis

- First statistical tests in base R
- Data Analysis with pondeR: descriptive statistics, assumption checks, group comparisons, associations, and regression
- Reproducible reporting: exporting tables and figures
- Capstone exercises and wrap-up

# What You'll Take Away

## Skills Portfolio

- Strong understanding of R programming fundamentals
- Experience using industry-standard tools for data analysis
- A portfolio of completed coding and data analysis exercises
- Confidence to independently explore and analyze new datasets

## Resources for Continued Learning

- Complete workshop materials and example scripts
- Recommended learning resources and references
- Guidance on next steps for advancing R skills
- Access to datasets and exercises for continued practice

### Certificate of Completion

Participants who complete all workshop activities will receive a certificate recognizing their achievement and newly acquired R programming and data analysis skills.

# Getting Started

Ready to begin your R journey? Let's explore the fundamentals of R programming and discover how data can be transformed into meaningful insights.

**Important:** Please install the required software **before** the workshop. Installation guidance will also be provided during the first session.

**Let's install R in your computer!**

1. **Install R.** Download R from the Comprehensive R Archive Network (CRAN): [https://cran.r-project.org/](https://cran.r-project.org/). Select your operating system (Windows, macOS, or Linux), download the installer, and follow the default installation steps.

2. **Install RStudio.** Download RStudio Desktop from: [https://posit.co/download/rstudio-desktop/](https://posit.co/download/rstudio-desktop/). RStudio provides an integrated development environment (IDE) that makes writing, running, and managing R code much easier.

3. **Install the workshop packages.** Open RStudio and run the following in the Console. This can take 10 to 20 minutes, so please do it with a good internet connection.

    ```r
    install.packages(c("tidyverse", "readxl", "reshape2", "patchwork", "pak"))
    pak::pak("jllcalorio/pondeR")
    ```

4. **Verify Installation.** Run the following command in the Console. If the message appears without errors, your installation is complete.

    ```r
    library(tidyverse)
    library(pondeR)
    print("Hello, R!")
    ```

5. **You're Ready!** You now have everything needed to start learning R and performing data analysis.

# Repository Layout

| Path | Contents |
|:--|:--|
| `content/beginning/`, `content/intermediate/`, `content/data analysis/`, `content/ponder/` | The lesson pages of the four parts |
| `content/intro.md`, `content/wrap_up.md` | The workshop introduction and wrap-up |
| `sample_patients.csv` | Data for **Data Analysis with R** |
| `data/hypertension_trial.csv` | Simulated trial data for **Data Analysis with pondeR** |
| `data/make_hypertension_trial.R` | The script that simulates the trial data (run it from the repository root to recreate the CSV) |
| `images/`, `images/ponder/` | Figures and tables shown on the pages |
| `scripts/make_ponder_images.R` | Recreates every image in `images/ponder/` after pondeR changes. With the repository folder as the working directory, run `source("scripts/make_ponder_images.R")` |
| `scripts/run_ponder_pages.R` | Runs all R code on the pondeR pages, reports errors, and saves the printed output to `ponder_page_outputs.txt`, so you can see which outputs on the pages need updating. Run it with `source("scripts/run_ponder_pages.R")` |
| `_includes/ponder_setup.md`, `_includes/patients_setup.md` | The "Setup for this page" code shared by many pages |

The site is built with Jekyll from the [Learn-Static lesson template](https://github.com/learn-static/lesson-template). To preview it locally, run `bundle exec jekyll serve`.

*This workshop is brought to you by the Senior Statistician from the Center for Research and Development. The center is committed to providing quality technical education and fostering innovation in data science and programming.*
