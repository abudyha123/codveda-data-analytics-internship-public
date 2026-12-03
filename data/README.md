# Data

## `raw/`: original files (never modified)
These are the datasets provided by Codveda for the internship, kept exactly as received. They are included so the work can be reproduced. This repository grants no license for them, so check the original sources' terms before reusing them.

| File | Rows × columns | Notes |
|---|---|---|
| `1_iris.csv` | 150 × 5 | Iris measurements provided for the K-Means clustering task. That task was not selected, and the file is kept for completeness. |
| `2_Stock_Prices_Data_Set.csv` | 497,472 × 7 | Daily open/high/low/close/volume for 505 S&P 500 tickers, 2014-01-02 to 2017-12-29. Contains 11 rows with missing prices and 12 rows that break price logic. |
| `3_Sentiment_dataset.csv` | 732 × 15 | Social media posts with emotion labels, platform, country and engagement. Contains leftover index columns, padded text, inconsistent categories and duplicates. |
| `4_house_Prediction_Data_Set.csv` | 506 × 14 | Boston Housing data (1970 census tracts). **No header row, and values are separated by spaces.** Read with `pd.read_csv(path, sep=r"\s+", header=None)`. |
| `churn-bigml-80.csv` | 2,666 × 20 | Telecom churn, development file: the only file used for the EDA and every modeling decision. |
| `churn-bigml-20.csv` | 667 × 20 | Telecom churn, **final holdout set**, used to evaluate the locked classification model. Holdout results were also visible in earlier development runs (see the Level 3 classification report). After the model was locked, the file is also included in the descriptive Power BI dashboard. |

## `processed/`: files created by the notebooks

| File | Created by | Contents |
|---|---|---|
| `sentiment_clean.csv` | L1 T1 | 709 cleaned posts: index columns removed, text trimmed, countries standardized, `Sentiment_Group` added, correct data types, duplicates removed |
| `sentiment_label_mapping.csv` | L1 T1 | The 191 original emotion labels and the Positive / Negative / Neutral group each one was mapped to |
| `stock_prices_clean.csv.gz` | L1 T1 | 497,449 cleaned price rows (gzip-compressed, which `pd.read_csv` opens directly) |
| `housing_clean.csv` | L2 T1 | Housing data with column names, `B` removed for ethical reasons |
| `aapl_daily.csv`, `aapl_monthly.csv` | L2 T2 | The AAPL series used for the time series analysis |
| `churn_holdout_predictions.csv` | L3 T1 | The locked model's predictions and churn probabilities for the 667 holdout customers |
| `churn_dashboard_data.csv` | L3 T2 | 3,333 customers × 32 business-friendly columns for Power BI |

## `../models/`: the locked churn model (created by L3 T1)

| File | Contents |
|---|---|
| `churn_model_lock.json` | Every decision of the classification task, written before the holdout file is opened: model, hyperparameters, threshold, features, the development file's checksum and the cross-validated scores |
| `churn_final_model.joblib` | The fitted final model (scaling + Random Forest pipeline), trained on the 80% file only |
