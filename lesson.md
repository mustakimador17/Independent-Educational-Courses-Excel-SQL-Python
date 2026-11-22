# Lesson 14: Capstone Project

## The scenario
You're given a synthetic dataset styled like a preventive-healthcare access survey across
coastal, riverine, and hilly districts — the same kind of data structure your real research
project deals with. The file is:

```
sample_data/coastal_health_survey.csv
```

Columns:
| Column | Meaning |
|---|---|
| respondent_id | unique ID |
| name | respondent name |
| age | age in years (some missing) |
| region | coastal / riverine / hilly (inconsistent capitalization/spacing on purpose) |
| district | district name |
| monthly_income_bdt | monthly income in BDT (some missing) |
| distance_to_clinic_km | distance to nearest clinic in km |
| visited_clinic_last_year | "Yes"/"No" |

The data has realistic problems on purpose: missing values, inconsistent text formatting, and a
few duplicate rows (as if the same paper form got entered twice).

## Your task
This capstone combines everything from Lessons 9–13. Work through `exercises.py` top to bottom —
each function builds on a clean version of the data. Unlike earlier lessons, you'll do the full
pipeline yourself: load → clean → analyze → visualize.

There's no separate "concept" to teach here — this is a checkpoint to prove you can do the whole
workflow independently. If you get stuck, revisit the relevant earlier lesson.md rather than
jumping straight to solutions.py.

## Suggested approach
1. Load the CSV.
2. Check how much data is missing, per column.
3. Clean: standardize the region column, remove duplicates, decide how to handle missing age/income.
4. Answer the analysis questions in exercises.py (e.g. average distance to clinic by region,
   clinic visit rate by region, relationship between income and clinic visits).
5. Produce at least one chart summarizing a key finding.

## What "done" looks like
Run `check.py`. It grades the pipeline and each analysis question. This is your final self-evaluation
for the course — matching how you evaluated your Excel workbook: you did the work, and the tool
tells you where you're right and where to revisit.
