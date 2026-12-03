# Level 1 · Task 2: Exploratory Data Analysis of Telecom Customer Churn

**Notebook:** [`notebooks/level1_task2_eda.ipynb`](../notebooks/level1_task2_eda.ipynb) · **Charts:** `visualizations/level1_task2_eda/`

## Objective
Understand who churns and which customer characteristics are associated with churn, using summary statistics (mean, median, mode, standard deviation), histograms, boxplots, scatter plots and correlations, before building any model.

## Business context
A telecom company loses revenue with every customer who leaves. Before investing in a predictive model, the business needs to know how large the problem is, which behaviors are associated with churn and which data columns are useful.

## Data
`churn-bigml-80.csv`: 2,666 customers, 20 columns (usage by time of day, plans, customer service calls, churn flag). No missing values or duplicates. **Only the 80% file was explored:** the 20% file is the final holdout set for Level 3, so it must not influence any decision.

## Methodology
1. Data checks and a data dictionary.
2. Summary statistics for all 15 numeric columns, including skewness.
3. Distributions (histograms) of key features.
4. Churned vs retained comparison (group means and boxplots).
5. Churn **rates** by plan, area code, customer service calls, bill size and combined risk factors.
6. Scatter plots and a correlation matrix.
7. Statistical tests: chi-square (categorical) and Welch's t-test (numeric).

## Results

![Churn by service calls](../visualizations/level1_task2_eda/05_churn_by_service_calls.png)

| Finding | Evidence |
|---|---|
| 14.6% of customers churned | 388 of 2,666. Always predicting "no churn" would be 85.4% accurate |
| Churn jumps at the 4th service call | 10–14% for 0–3 calls → 48.1% at 4, 59.2% at 5, 64.3% at 6+ |
| 4+ calls: 7.9% of customers, 28.6% of churners | 111 of 388 churners |
| International plan holders churn ~4× as often | 43.7% vs 11.3% (chi-square p < 0.001) |
| Higher bills go with higher churn | 6.0% at $60–70 → 35.9% at $70–80 → 78.2% above $80 |
| Risk factors compound | International plan + 4+ calls: 68.2% (22 customers) vs 7.9% with neither |
| Voice mail plan holders churn less | 8.9% vs 16.7% |
| Not related to churn | Area code (p = 0.906), account length (p = 0.367) |
| Redundant columns | Each charge = minutes × a fixed rate (r = 1.00) |

## Key insights
1. **Customer service contact is the clearest warning sign:** churn jumps from about 10% at 1–3 calls to 48.1% at the 4th call.
2. **The international plan has a retention problem:** every plan holder with fewer than 3 international calls (54 customers), and every one with more than 13 international minutes (50 customers), churned.
3. **Customers with the highest bills are the most likely to leave:** churn is highest above $70.
4. **Linear correlation understates these patterns:** the strongest correlation with churn is only 0.20 (customer service calls), yet churn rates differ several-fold between groups (43.7% vs 11.3% by international plan and 78.2% vs 6.0% between bill bands), because the patterns look like thresholds rather than straight lines.

## Business recommendations
- Treat the **4th customer service call as an escalation trigger** and route these customers to a retention specialist.
- **Review the international plan's pricing** for light users (paying for little use) and heavy users (who may find cheaper rates elsewhere).
- **Protect high-bill customers** with loyalty discounts or bundled minutes, and test the offers with a control group.

## Implications for the Level 3 model
Drop the charge columns, `Area code` and `State`. Add **Total charge** and a **4+ service calls** flag. Expect tree-based models to outperform linear ones, and evaluate with F1, precision and recall.

## Limitations
The data is a single snapshot without dates. Correlations do not prove causation, and state-level rates rest on only 24–88 customers per state.
