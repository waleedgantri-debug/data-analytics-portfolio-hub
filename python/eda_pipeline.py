#!/usr/bin/env python3
"""
Exploratory Data Analysis (EDA) & Data Quality Assurance Pipeline
Author: Waleed Algantri (Google Certified Data Analyst)
"""

import pandas as pd
import numpy as np

def run_data_quality_audit(df: pd.DataFrame) -> dict:
    """Calculates comprehensive missingness and anomaly metrics."""
    summary = {
        "row_count": len(df),
        "column_count": len(df.columns),
        "null_counts": df.isnull().sum().to_dict(),
        "duplicate_rows": int(df.duplicated().sum()),
        "memory_usage_mb": round(df.memory_usage(deep=True).sum() / (1024 * 1024), 2)
    }
    return summary

def remove_iqr_outliers(df: pd.DataFrame, numeric_columns: list) -> pd.DataFrame:
    """Filters outliers based on Interquartile Range (IQR) rule."""
    cleaned_df = df.copy()
    for col in numeric_columns:
        if col in cleaned_df.columns:
            q1 = cleaned_df[col].quantile(0.25)
            q3 = cleaned_df[col].quantile(0.75)
            iqr = q3 - q1
            lower_bound = q1 - (1.5 * iqr)
            upper_bound = q3 + (1.5 * iqr)
            cleaned_df = cleaned_df[(cleaned_df[col] >= lower_bound) & (cleaned_df[col] <= upper_bound)]
    return cleaned_df

if __name__ == "__main__":
    print("EDA Pipeline Utility loaded successfully.")
