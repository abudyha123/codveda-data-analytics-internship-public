# Codveda Data Analytics Internship

Work completed during a one-month **Data Analytics Internship at Codveda Technologies**. The internship asks for two of the three tasks offered at each of three levels. This repository holds all six completed tasks, each with a notebook, a written report and its charts, built on the datasets provided for the internship.

**Intern:** Abudy Hamawy · [github.com/abudyha123](https://github.com/abudyha123)

---

## Featured Portfolio Project

The churn work from this internship (Level 1 EDA and Level 3 classification and dashboard) was developed further into a standalone, end-to-end portfolio case study: churn drivers, a locked risk score, a capacity-limited retention plan, DuckDB SQL checks and a five-page Power BI dashboard.

- **Website:** https://abudyha123.github.io/telecom-churn-retention-analysis-public/
- **GitHub:** https://github.com/abudyha123/telecom-churn-retention-analysis-public

The flagship backtest uses only the 2,666 development customers (14.6% churn) and keeps the 667 holdout customers for the locked model's final evaluation. This repository's Power BI dashboard describes all 3,333 customers (14.5% churn), so some descriptive figures differ between the two projects by design.

---

## Deliverables

| Level | Task | Report | Notebook | Headline result |
|---|---|---|---|---|
| 1 · Basic | Data Cleaning and Preprocessing | [report](reports/level1_task1_data_cleaning.md) | [notebook](notebooks/level1_task1_data_cleaning.ipynb) | Posts 732 → 709 (23 duplicates removed), 115 country spellings → 32 countries. Prices 497,472 → 497,449 rows (11 with missing prices, 12 breaking price logic) |
| 1 · Basic | Exploratory Data Analysis | [report](reports/level1_task2_eda.md) | [notebook](notebooks/level1_task2_eda.ipynb) | 14.6% churn, rising from 10–14% at 0–3 service calls to 48.1% at the 4th call |
| 2 · Intermediate | Regression Analysis | [report](reports/level2_task1_regression.md) | [notebook](notebooks/level2_task1_regression.ipynb) | Simple regression on LSTAT: test R² 0.543 and MSE 33.52. Each extra point of LSTAT ≈ $967 lower median home value |
| 2 · Intermediate | Time Series Analysis | [report](reports/level2_task2_time_series.md) | [notebook](notebooks/level2_task2_time_series.ipynb) | AAPL 2014–2017: +114.2% with a 32.1% drawdown, and multiplicative decomposition shows weak seasonality (strength 0.22) |
| 3 · Advanced | Predictive Modeling (Classification) | [report](reports/level3_task1_classification.md) | [notebook](notebooks/level3_task1_classification.ipynb) | Random Forest, tuned with grid search and locked before the final evaluation: holdout F1 0.933, precision 1.000, recall 0.874 (83 of 95 churners caught, no false alarms) |
| 3 · Advanced | Power BI Dashboard | [report](reports/level3_task2_powerbi_dashboard.md) | [data prep](notebooks/level3_task2_powerbi_data_prep.ipynb) | Two pages, 5 KPIs, 12 DAX measures and 4 synced slicers ([PDF](powerbi/churn_dashboard.pdf), [screenshots](powerbi/screenshots/)), with every value checked against Python |

Each report covers the objective, data, method, results, insights, recommendations and limitations of its task.

## Datasets

All datasets were provided by Codveda and are kept unchanged in [`data/raw/`](data/README.md).

| File | Contents | Used in |
|---|---|---|
| `3_Sentiment_dataset.csv` | 732 social media posts with emotion labels | Level 1 · Task 1 |
| `2_Stock_Prices_Data_Set.csv` | Daily prices for 505 S&P 500 tickers, 2014–2017 | Level 1 · Task 1, Level 2 · Task 2 |
| `churn-bigml-80.csv`, `churn-bigml-20.csv` | Telecom customer churn, pre-split 80/20 | Level 1 · Task 2, Level 3 · Tasks 1 and 2 |
| `4_house_Prediction_Data_Set.csv` | Boston Housing data (1970s census tracts), no header row | Level 2 · Task 1 |
| `1_iris.csv` | Iris measurements, provided for the clustering task, which was not selected | — |

## Tools demonstrated

- **Python:** pandas and NumPy for loading, cleaning and feature engineering
- **Visualization:** matplotlib and seaborn (histograms, boxplots, scatter plots, heatmaps, time series charts)
- **Statistics:** SciPy (chi-square and t-tests) and statsmodels (seasonal decomposition)
- **Machine learning:** scikit-learn (linear regression, logistic regression, decision tree, random forest, pipelines, cross-validation and grid search)
- **Business intelligence:** Power BI Desktop (Power Query, DAX measures, synced slicers)
- **Environment:** Jupyter notebooks, with pinned package versions

## Repository structure

```
├── reports/          one report per task: start here
├── notebooks/        one notebook per task, saved with all outputs
├── visualizations/   every chart, exported as PNG by the notebooks
├── powerbi/          the dashboard as a PDF, screenshots, Power Query script, DAX measures and theme
├── models/           the locked churn model and its decision record
├── data/
│   ├── raw/          the original datasets, unchanged
│   └── processed/    outputs written by the notebooks
└── requirements.txt  package versions used for the results
```

[`data/README.md`](data/README.md) describes every data file.

## How to run

```bash
git clone https://github.com/abudyha123/codveda-data-analytics-internship-public.git
cd codveda-data-analytics-internship-public
python -m venv .venv
.venv\Scripts\activate          # Windows; on macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
jupyter notebook notebooks/
```

Run the notebooks in level order. The time series notebook reads the price file cleaned in Level 1 · Task 1, and the Power BI data preparation runs only after the classification notebook has locked the churn model in `models/`. With the pinned package versions, the notebooks reproduce every committed output exactly.

The dashboard was built in Power BI Desktop from `data/processed/churn_dashboard_data.csv`. This repository holds it as a two-page PDF (`powerbi/churn_dashboard.pdf`) and screenshots, together with the Power Query script, the DAX measures and the theme used to build it. The native `.pbix` file is not part of this public copy and is kept with the internship submission files. To rebuild the dashboard, import the CSV with `powerbi/power_query_customers.m` (set its `FilePath` step to your copy of the repository) and add the measures from `powerbi/dax_measures.dax`.

## Method notes

- **Raw data is never edited.** Every change is made in code and documented with its reason.
- **A final holdout evaluation.** In the final workflow, every decision is made on the 80% file with cross-validation and locked in `models/` before the 20% file is evaluated. Holdout results were visible in earlier development runs, and the threshold search range was widened afterwards, while the selected threshold stayed at 0.50. The holdout result is therefore a final check rather than a fully independent test, and the [classification report](reports/level3_task1_classification.md) documents this history.
- **Ethics are part of the analysis.** The housing dataset's `B` column, derived from the share of Black residents, was excluded and the reason documented.

## How this work was produced

The tasks were completed with AI-assisted development tools, mainly Claude (Anthropic) for code, analysis and documentation. Abudy Hamawy set the direction, made the portfolio and presentation decisions, reviewed the outputs, gave feedback and checked the user-facing experience.
