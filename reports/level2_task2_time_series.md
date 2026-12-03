# Level 2 · Task 2: Time Series Analysis of Apple Stock, 2014–2017

**Notebook:** [`notebooks/level2_task2_time_series.ipynb`](../notebooks/level2_task2_time_series.ipynb) · **Charts:** `visualizations/level2_task2_time_series/`

## Objective
Plot a time series and identify its patterns, decompose it into trend, seasonality and residuals with statsmodels, and apply moving average smoothing.

## Business context
Finance and planning teams must tell lasting trends from calendar effects and noise before forecasting or reporting. Mistaking noise for a pattern leads to bad decisions, and so does missing a turning point.

## Data and ticker selection
The input is the price file already cleaned in Level 1 · Task 1, Part B (497,449 rows, 505 tickers). No cleaning is repeated here: the notebook is split into **Part A, data preparation** (choosing and checking one series, without changing any values) and **Part B, time series analysis**. The ticker was chosen with explicit criteria:
1. A complete history on all 1,007 trading days (470 tickers qualify).
2. No daily move above 40%, which would signal an unadjusted corporate event (463 tickers remain).
3. Highest average daily dollar volume among those.

**AAPL** ranks first at about **$5.0 billion traded per day**, roughly 1.8 times the runner-up (FB). Its largest daily move is 8.2%, and its June 2014 7-for-1 split is already adjusted in the data (+1.6% on the first post-split day).

## Methodology
**Part A: data preparation**
1. Ticker selection with the three criteria above.
2. Series checks: no missing values, no missing trading days (gaps are weekends and holidays), split adjustment verified.

**Part B: time series analysis**
3. Price and drawdown chart, plus calendar-year returns.
4. Moving averages: a 20-day average for smoothing and 50- and 200-day averages for trend, including crossover dates and their lag.
5. Decomposition of **monthly average prices** with a **multiplicative** model and a 12-month period. Multiplicative was chosen because swings grew with the price ($4.04 → $6.40 monthly standard deviation from 2014 to 2017) while percentage swings stayed flat (4.49% → 4.60%).
6. A seasonal strength score with a daily robustness check over a 252-day period, and rolling volatility.

## Results

![Price and drawdown](../visualizations/level2_task2_time_series/01_price_and_drawdown.png)

| Pattern | Evidence |
|---|---|
| Long-term uptrend | $79.02 → $169.23 (+114.2%). The trend line rose from $94 (Jul 2014) to $120 (Jun 2015), eased to $104 (Jun 2016) and then climbed to $148 (Jun 2017) |
| One major correction | −32.1% from $133.00 (23 Feb 2015) to $90.34 (12 May 2016), back above the peak on 13 Feb 2017 |
| Uneven years | 2014 +39.7%, 2015 −4.6%, 2016 +10.0%, 2017 +46.1% |
| Trend signals | Death cross on 26 Aug 2015 (184 calendar days after the peak) and golden cross on 2 Sep 2016 (113 days after the trough) |
| Smoothing | Typical day-to-day change $1.64 (raw) → $0.36 (20-day average) |
| Seasonality | Weak, with a seasonal strength of 0.22 (daily check 0.25). January −5.7%, March +3.4% and April +3.9% vs trend |
| Volatility | 22.7% annualized. The 21-day volatility peaked at 48.5% (8 Sep 2015), and the calmest year was 2017 (18.3%) |

## Key insights
1. The **trend dominates**, and calendar month explains little of the movement.
2. **Moving averages confirm turning points but lag them by months**: useful for reporting direction, not for predicting it.
3. A +114% period still contained a **year-long 32% loss**, so returns should always be reported with drawdown and volatility.
4. January was below trend in all three years where the trend can be measured (2015–2017), but three observations cannot establish a reliable pattern.

## Recommendations
- Report trend with 50/200-day averages instead of daily prices, presented as confirmation, not prediction.
- Do not build calendar-based decisions on four years of data.
- Include drawdown and volatility in performance reports.
- For forecasting, use time-ordered validation (never a random split) and models that handle trend and changing volatility.

## Limitations
The analysis covers one stock over four years, and prices exclude dividends. Four seasonal cycles leave the seasonal estimate uncertain, and past patterns do not reliably predict future prices.
