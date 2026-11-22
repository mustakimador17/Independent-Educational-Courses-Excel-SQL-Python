"""Lesson 14 Capstone Solutions"""
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


def ex1_load_data(path):
    return pd.read_csv(path)


def ex2_missing_summary(df):
    return df.isna().sum().to_dict()


def ex3_clean_data(df):
    df = df.copy()
    df["region"] = df["region"].str.strip().str.lower()
    df["age"] = pd.to_numeric(df["age"], errors="coerce")
    df["monthly_income_bdt"] = pd.to_numeric(df["monthly_income_bdt"], errors="coerce")
    df = df.drop_duplicates()
    df["age"] = df["age"].fillna(df["age"].mean())
    df["monthly_income_bdt"] = df["monthly_income_bdt"].fillna(df["monthly_income_bdt"].mean())
    return df


def ex4_avg_distance_by_region(clean_df):
    return clean_df.groupby("region")["distance_to_clinic_km"].mean()


def ex5_visit_rate_by_region(clean_df):
    df = clean_df.copy()
    df["visited_flag"] = df["visited_clinic_last_year"] == "Yes"
    return df.groupby("region")["visited_flag"].mean()


def ex6_avg_income_by_visit_status(clean_df):
    return clean_df.groupby("visited_clinic_last_year")["monthly_income_bdt"].mean()


def ex7_region_with_highest_distance(clean_df):
    avg_distance = ex4_avg_distance_by_region(clean_df)
    return avg_distance.idxmax()


def ex8_visit_rate_chart(clean_df):
    rates = ex5_visit_rate_by_region(clean_df)
    fig, ax = plt.subplots()
    ax.bar(rates.index, rates.values)
    ax.set_title("Clinic Visit Rate by Region")
    ax.set_ylabel("Fraction Visited")
    return ax
