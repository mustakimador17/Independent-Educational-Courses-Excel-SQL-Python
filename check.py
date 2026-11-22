"""Lesson 14 Capstone Checker."""
import os
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import exercises as ex

BASE = os.path.dirname(os.path.abspath(__file__))
CSV_PATH = os.path.join(BASE, "sample_data", "coastal_health_survey.csv")

results = []


def test(name, passed, actual=None, expected=None):
    results.append((name, passed, actual, expected))


raw = ex.ex1_load_data(CSV_PATH)
test("ex1_load_data returns DataFrame", isinstance(raw, pd.DataFrame))
test("ex1_load_data has expected row count (155)", len(raw) == 155, len(raw), 155)

missing = ex.ex2_missing_summary(raw)
test("ex2_missing_summary is a dict", isinstance(missing, dict))
test("ex2_missing_summary detects missing age", missing.get("age", 0) > 0, missing.get("age"), "> 0")
test("ex2_missing_summary detects missing income", missing.get("monthly_income_bdt", 0) > 0, missing.get("monthly_income_bdt"), "> 0")

clean = ex.ex3_clean_data(raw)
test("ex3_clean_data no missing age", clean["age"].isna().sum() == 0)
test("ex3_clean_data no missing income", clean["monthly_income_bdt"].isna().sum() == 0)
test(
    "ex3_clean_data region standardized to 3 values",
    set(clean["region"].unique()) == {"coastal", "riverine", "hilly"},
    set(clean["region"].unique()),
    {"coastal", "riverine", "hilly"},
)
test("ex3_clean_data removed duplicates (< 155 rows)", len(clean) < 155, len(clean), "< 155")

dist_by_region = ex.ex4_avg_distance_by_region(clean)
test("ex4_avg_distance_by_region is a Series with 3 regions", isinstance(dist_by_region, pd.Series) and len(dist_by_region) == 3)
test(
    "ex4 coastal has highest avg distance (data was built that way)",
    dist_by_region.idxmax() == "coastal",
    dist_by_region.idxmax(),
    "coastal",
)

visit_rates = ex.ex5_visit_rate_by_region(clean)
test("ex5_visit_rate_by_region values between 0 and 1", visit_rates.between(0, 1).all())

income_by_visit = ex.ex6_avg_income_by_visit_status(clean)
test("ex6_avg_income_by_visit_status has Yes/No index", set(income_by_visit.index) == {"Yes", "No"}, set(income_by_visit.index), {"Yes", "No"})

top_region = ex.ex7_region_with_highest_distance(clean)
test("ex7_region_with_highest_distance == 'coastal'", top_region == "coastal", top_region, "coastal")

ax = ex.ex8_visit_rate_chart(clean)
test("ex8_visit_rate_chart returns an Axes with 3 bars", hasattr(ax, "patches") and len(ax.patches) == 3, len(ax.patches) if ax else None, 3)

print("\n===== CAPSTONE RESULTS =====\n")
passed_count = 0
for name, passed, actual, expected in results:
    status = "PASS" if passed else "FAIL"
    if passed:
        passed_count += 1
    print(f"[{status}] {name}")
    if not passed:
        print(f"       Your output: {actual!r}   Expected: {expected!r}")
print(f"\nScore: {passed_count}/{len(results)}")
if passed_count == len(results):
    print("\nAll checks passed — you've completed the full course. Well done!")
    print("Next step: try this exact pipeline on your own real survey export.")
else:
    print("Fix the FAILs above, then re-run this file.")
