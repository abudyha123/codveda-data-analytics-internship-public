# Level 2 · Task 1: Regression Analysis (Neighborhood Home Values)

**Notebook:** [`notebooks/level2_task1_regression.ipynb`](../notebooks/level2_task1_regression.ipynb) · **Charts:** `visualizations/level2_task1_regression/`

## Objective
Predict a neighborhood's median home value (`MEDV`, in $1,000s) from one other variable with simple linear regression. Split the data into training and test sets, interpret the coefficients and evaluate the model with R² and mean squared error.

## Business context
Property platforms, lenders and planners need quick, explainable estimates of how much one factor moves home values. Simple regression provides one interpretable number per unit of change and an honest measure of what it leaves unexplained.

## Data
`4_house_Prediction_Data_Set.csv`: 506 census tracts from the Boston area (1970s Boston Housing data). The file has **no header row and space-separated values**, so a default `read_csv` call produces a single text column. It was read with `sep=r"\s+"` and named columns.

## Data-quality and ethical issues (documented, not ignored)
- **Capped target:** 16 tracts are exactly $50k while no other tract exceeds $48.8k. Values above $50k were likely recorded as 50. A sensitivity check measured the impact.
- **Column `B` excluded:** it is derived from the proportion of Black residents, and using it would encode racial composition into a valuation model. scikit-learn removed this dataset for this reason (version 1.2).
- **`LSTAT` is socioeconomic:** acceptable for describing market patterns, not for decisions about people or neighborhoods.
- **Historical data:** results describe the 1970s market, not today's prices.

## Methodology
1. Correlation screening (B excluded): `LSTAT` (r = −0.74) and `RM` (r = +0.70) were the strongest candidates.
2. 80/20 train/test split (`random_state=42`): 404 training and 102 test tracts.
3. Simple linear regression on each candidate, compared with a baseline that predicts the training average.
4. Coefficient interpretation, residual diagnostics, a cap sensitivity check, then two improvements: log(LSTAT) and a three-feature multiple regression.

## Results

| Model (102 test tracts) | R² | MSE | RMSE ($k) | MAE ($k) |
|---|---|---|---|---|
| Baseline: training average | −0.02 | 75.05 | 8.66 | 6.26 |
| Simple regression on RM | 0.371 | 46.14 | 6.79 | 4.48 |
| **Simple regression on LSTAT (main model)** | **0.543** | **33.52** | **5.79** | **4.18** |
| Simple regression on log(LSTAT) | 0.668 | 24.32 | 4.93 | 3.49 |
| Multiple: log(LSTAT) + RM + PTRATIO | 0.705 | 21.64 | 4.65 | 2.96 |

**Main model:** `MEDV = 34.84 − 0.967 × LSTAT`
- **Slope:** each extra percentage point of lower-status residents is associated with about **$967 lower** median value (10% → $25.2k, 20% → $15.5k).
- **Intercept:** $34.8k at 0% LSTAT, an extrapolation (the lowest LSTAT in the data is 1.73%).
- Training R² 0.542 vs test R² 0.543: no overfitting.

![Residual diagnostics](../visualizations/level2_task1_regression/05_residual_diagnostics.png)

## Key insights
1. One variable explains **54%** of the variation in neighborhood home values on unseen data.
2. The relationship is **curved**: residuals form a U-shape and the line even predicts negative values for 2 tracts. Using log(LSTAT) fixes most of this (R² 0.668) while keeping one predictor.
3. **Rooms per dwelling generalized poorly** (test R² 0.371) despite a similar correlation.
4. The **$50k cap** makes the slope about **13% steeper** (−0.967 vs −0.859 without capped tracts).
5. Three interpretable features together explain **70.5%** of the variation.

## Recommendations
- Use the model for **screening and explanation**, not individual home pricing: average errors of $3.0k–$4.2k (MAE of the three regression models built on LSTAT) on values averaging about $22.5k are too large for valuation.
- Prefer the log or multiple model when accuracy matters, and keep the straight-line model for one-sentence explanations.
- Never use demographic variables to make decisions about people. Refresh the model with current data before any real use.

## Limitations
Only 506 observations, one random split, censored target values and 1970s data. Regression shows association, not causation.
