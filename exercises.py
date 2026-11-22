"""
Lesson 14 Capstone Exercises
Dataset: sample_data/coastal_health_survey.csv
Work through these in order — each later function receives the CLEANED
DataFrame you're expected to produce in ex3_clean_data.
"""
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


def ex1_load_data(path):
    """Load the CSV at path into a DataFrame and return it."""
    # TODO
    pass


def ex2_missing_summary(df):
    """Return a dict of missing-value counts per column (df.isna().sum().to_dict())."""
    # TODO
    pass


def ex3_clean_data(df):
    """
    Produce a cleaned DataFrame:
    1. Standardize 'region': strip whitespace, convert to lowercase.
    2. Convert 'age' and 'monthly_income_bdt' to numeric (errors="coerce").
    3. Drop exact duplicate rows.
    4. Fill any remaining missing 'age' with the column mean.
    5. Fill any remaining missing 'monthly_income_bdt' with the column mean.
    Return the cleaned DataFrame.
    """
    # TODO
    pass


def ex4_avg_distance_by_region(clean_df):
    """Return average 'distance_to_clinic_km' per region, as a pandas Series."""
    # TODO
    pass


def ex5_visit_rate_by_region(clean_df):
    """
    Return the fraction of respondents with visited_clinic_last_year == "Yes",
    per region, as a pandas Series (values between 0 and 1).
    """
    # TODO
    pass


def ex6_avg_income_by_visit_status(clean_df):
    """
    Return average monthly_income_bdt grouped by visited_clinic_last_year
    ("Yes" vs "No"), as a pandas Series.
    """
    # TODO
    pass


def ex7_region_with_highest_distance(clean_df):
    """
    Return the name (string) of the region with the highest average
    distance_to_clinic_km. Hint: use ex4_avg_distance_by_region, then find
    the index of the maximum value (.idxmax()).
    """
    # TODO
    pass


def ex8_visit_rate_chart(clean_df):
    """
    Create a bar chart of clinic visit rate per region (use
    ex5_visit_rate_by_region to get the data). Return the matplotlib Axes.
    """
    # TODO
    pass
