# Level 1 · Task 1: Data Cleaning and Preprocessing

**Notebook:** [`notebooks/level1_task1_data_cleaning.ipynb`](../notebooks/level1_task1_data_cleaning.ipynb)

## Objective
Turn raw CSV files into analysis-ready datasets: load them with pandas, identify and handle missing values, remove duplicates and standardize inconsistent formats. Every decision is documented so the result can be trusted and reproduced.

## Why it matters
Dirty data produces charts that look right and are wrong. A country stored as `"USA"` and `"USA "` becomes two bars, and a post stored twice doubles its engagement. Cleaning is the step that makes every later analysis trustworthy.

## Data
Codveda describes this task as cleaning a raw dataset that contains **missing values, duplicates and inconsistent formats**. No provided file has all three: the social media file has duplicates and inconsistent formats but no missing values, and the stock price file is the only one with real missing values. Both were therefore cleaned in this task. No errors were added artificially.

| Part | File | Size | Problems found |
|---|---|---|---|
| A | `3_Sentiment_dataset.csv` | 732 posts × 15 columns | leftover index columns, padded text, inconsistent categories, wrong data types, duplicates |
| B | `2_Stock_Prices_Data_Set.csv` | 497,472 rows × 7 columns | missing prices, impossible price records, extreme moves to investigate |

The stock price file is also the input of Level 2 · Task 2 (time series). It is cleaned once, here. The time series notebook starts from the cleaned output and repeats no cleaning, so all cleaning results below belong to this task.

## Requirement coverage
| Codveda requirement | Part A: social media posts | Part B: stock prices |
|---|---|---|
| Load the data with pandas | ✓ | ✓ |
| Identify and handle missing values | Checked NaN, blank text and placeholder words: none found | 11 rows with missing prices removed (not imputed) |
| Remove duplicate rows | 23 duplicate posts removed | Checked on `(symbol, date)`: none found |
| Standardize inconsistent formats | Stray spaces, country names, platforms, sentiment labels, timestamp and count data types | Text dates parsed with an explicit format |

## Methodology
1. **Measure first:** a data-quality audit (missing values, blanks, padded values, duplicates, distinct category counts) runs before and after cleaning.
2. **Part A, social media posts**
   - Dropped two leftover index columns (row counters from earlier exports).
   - Stripped leading/trailing spaces from all text columns.
   - Standardized countries to full names at one geographic level (`USA` became United States, and `UK` and `Scotland` became United Kingdom).
   - Kept the 191 original emotion labels and added a `Sentiment_Group` column (Positive / Negative / Neutral) through an explicit, asserted mapping saved for review.
   - Converted `Timestamp` to datetime and counts to integers, after verifying they were whole numbers, and checked that Year/Month/Day/Hour agree with the timestamp.
   - Defined a duplicate as *same text, user, time and platform*, which removes true copies but keeps genuine cross-posts on different platforms.
3. **Part B, stock prices**
   - Parsed dates with an explicit format and checked duplicates on the natural key `(symbol, date)`.
   - Removed rows with missing open/high/low prices instead of imputing them.
   - Removed rows that break price logic (open and close must lie between the day's low and high).
   - Flagged, investigated and **kept** extreme daily moves (> 40%) that reflect real corporate events.

## Results

**Part A: social media posts**

| Measure | Raw | Clean |
|---|---|---|
| Posts | 732 | 709 |
| Text values with stray spaces | 4,379 | 0 |
| Distinct platforms | 4 | 3 |
| Distinct countries | 115 | 32 |
| Detectable duplicates | 0 (hidden by index columns) | 0 (23 removed) |
| Missing values | 0 | 0 |

Sentiment mix after cleaning: **60.8% Positive, 26.9% Negative, 12.3% Neutral**.

**Part B: stock prices**

| Measure | Raw | Clean |
|---|---|---|
| Rows | 497,472 | 497,449 |
| Rows with missing prices | 11 | 0 |
| Rows breaking price logic | 12 | 0 |
| Duplicate `(symbol, date)` pairs | 0 | 0 |

505 tickers over 1,007 trading days. After cleaning, 470 tickers have a complete history.

## Key insights
1. **Cleaning order matters.** `duplicated()` found 0 duplicates on the raw file, 20 once the index columns were dropped, and 22 after spaces were stripped.
2. **One function call fixed a large inconsistency:** stripping spaces collapsed 115 "countries" into 33 and 279 sentiment labels into 191.
3. **Business rules beat default functions.** Defining "the same post" explicitly removed a conflicting copy (one post recorded in two countries at the same time) while keeping legitimate cross-posts.
4. **Missing values were removed, not invented.** The 11 incomplete price rows were 0.002% of the data, and imputing them would have created prices that never traded.
5. **Not every outlier is an error.** Eight extreme price moves (for example, eBay's −57% on the day it spun off PayPal) are real events and were documented instead of deleted.

## Recommendations
- Export data with `index=False` and validate text fields at entry (trimmed, picked from a fixed list) to prevent these problems at the source.
- Keep the audit and the `assert` checks as an automated quality gate for future data loads.
- Store prices adjusted for splits and spin-offs when long-term per-ticker analysis is needed.

## Limitations
- The Positive/Negative/Neutral mapping of 191 emotions is a documented judgment call. Ambiguous emotions (such as Nostalgia or Curiosity) were classed as Neutral.
- The sentiment data appears synthetic (Likes ≈ 2 × Retweets, correlation 0.998), so its patterns should not be generalized.

## Files
- Input: `data/raw/3_Sentiment_dataset.csv`, `data/raw/2_Stock_Prices_Data_Set.csv`
- Output: `data/processed/sentiment_clean.csv`, `data/processed/sentiment_label_mapping.csv`, `data/processed/stock_prices_clean.csv.gz`
