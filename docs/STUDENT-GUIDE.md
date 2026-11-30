# Welcome to Classroom RStudio

*Classroom RStudio packaged by Robert Bakyayita*

This `examples` folder is your own copy. Change it, break it, and learn from it.

## 1. Signing in
- Open the web address your lecturer gave you (for example `https://rstudio.umu.ac.ug`).
- Type your **username exactly as printed on your slip (lowercase)** and your password.
- **Change your password** the first time: **Tools → Terminal → New Terminal**, type `passwd`,
  then enter your old password once and your new password twice. Nothing appears as you type. That's normal.

## 2. The four panels
| Panel | What it is for |
|---|---|
| Top left: **Source** | Your scripts and reports. Open a file by clicking it in the Files panel. |
| Bottom left: **Console** | Where R runs. Results appear here. |
| Top right: **Environment** | The data you have loaded |
| Bottom right: **Files / Plots / Help** | Your files, your charts, and the help pages |

## 3. Try the examples, in order
| File | What you learn | How to run it |
|---|---|---|
| `01-first-steps.R` | Load data, summarise it, make a chart, run a chi-square test | Click **Source**, or press **Ctrl+Enter** line by line |
| `02-research-report.Rmd` | A complete reproducible report: Table 1, a mixed model, a survey-weighted estimate, survival analysis, a figure | Click **Knit**, then choose **PDF**, **Word** or **HTML** |
| `03-map-example.R` | Maps with `sf` and `tmap` | Click **Source** |

The data in `data/health_survey.csv` are **synthetic**, made up for teaching. They're not real people.

## 4. Doing your own work
- **Upload data:** Files panel → **Upload** (Excel, CSV, SPSS `.sav` and Stata `.dta` all work).
- **Read data:** `readxl::read_excel("file.xlsx")`, `readr::read_csv("file.csv")`, `haven::read_sav("file.sav")`
- **Start a report:** **File → New File → R Markdown…** (or **Quarto Document…**)
- **Download results:** Files panel → tick the files → **More → Export…**
- **Course materials** from your lecturer are in the `course-materials` folder. You can open and copy them,
  but not change them. Copy a file into your own folder first: Files panel → tick it → **More → Copy…**

## 5. Packages
Most packages you need are already installed (tidyverse, gtsummary, lme4, survey, survival, lavaan,
metafor, sf, tmap, tidymodels, shiny, ...). If one is missing: `install.packages("name")`. It is installed
just for you.

## 6. Good habits
- Your work is **private**: other students can't see your files.
- Save often (**Ctrl+S**). If you're idle for a long time, your R session is paused, but your files are safe.
- Forgot your password? Ask your lecturer or the IT office for a reset.
