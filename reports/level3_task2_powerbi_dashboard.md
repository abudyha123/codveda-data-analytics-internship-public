# Level 3 · Task 2: Interactive Dashboard with Power BI

**Dashboard (PDF):** [`powerbi/churn_dashboard.pdf`](../powerbi/churn_dashboard.pdf) · **Screenshots:** [`powerbi/screenshots/`](../powerbi/screenshots/) · **Data preparation:** [`notebooks/level3_task2_powerbi_data_prep.ipynb`](../notebooks/level3_task2_powerbi_data_prep.ipynb)

A two-page dashboard built in Power BI Desktop, checked value by value against the Python analysis, and shared through this repository as a PDF and screenshots, with the Power Query script and DAX measures that build it.

## Objective
Import and clean a dataset in Power BI, create interactive visualizations, set up filters and slicers, and publish and share the dashboard.

## Business question
*How many customers are we losing, who are they, and where should the retention team act first?* The audience is a retention or customer-experience manager.

## Data
`data/processed/churn_dashboard_data.csv`: all 3,333 telecom customers (development and holdout files combined, with a `Dataset` column) and 32 business-friendly columns: readable plan values, state names, usage totals, service-call groups, bill and usage bands, `Churn Status` and `Churn Flag`. Because it covers all 3,333 customers, its churn rate (14.5%) and other figures differ slightly from the development-only figures in the EDA (14.6%). Combining the files is safe because the dashboard is descriptive and the churn model was locked (`models/churn_model_lock.json`) before the 20% holdout file is used here, and the data-prep notebook checks this in code.

In Power BI the data is imported and cleaned in **Power Query** with the script `powerbi/power_query_customers.m`: it sets every column's type (for example, `Area Code` as text, read with the en-US locale) and trims the text columns. Column quality was validated on the entire dataset: 100% valid, 0 errors, 0 empty values, 3,333 rows.

## Data model and measures
- **One table** (`Customers`), so no relationships or date table are needed.
- **12 DAX measures** (`powerbi/dax_measures.dax`), for example Churn Rate, Overall Churn Rate (used for the reference line), Share of Charges from Churned and Avg Service Calls. Overall Churn Rate ignores slicers on purpose, so the gray line always marks the company-wide 14.5%.

## The dashboard

**Page 1 · Overview:** five KPI cards, churn rate by service calls, international plan, voice mail plan and bill band, and the top 10 states.

![Page 1: Overview](../powerbi/screenshots/page1_overview.png)

**Page 2 · Drivers & Segments:** a risk matrix (international plan × service calls), a scatter of day vs evening minutes colored by churn, churn by daily usage band, a state table with data bars, and a box of key insights and actions.

![Page 2: Drivers & Segments](../powerbi/screenshots/page2_drivers.png)

**Interactivity:** four slicers (International Plan, Voice Mail Plan, Service Calls Group, State Name) are synced across both pages, and clicking a bar or matrix row cross-filters the other visuals on the page. Example with International Plan = Yes: the cards switch to 323 customers, 137 churned, a 42.4% churn rate, 43.6% of charges and 1.46 average service calls.

![Page 1 filtered to international plan holders](../powerbi/screenshots/page1_filtered_international_plan.png)

## Validation
Every value on the dashboard was compared with the figures computed in Python (`notebooks/level3_task2_powerbi_data_prep.ipynb`). All of them matched:

| Metric (no filters) | Dashboard value |
|---|---|
| Customers / churned | 3,333 / 483 |
| Churn rate | 14.5% |
| Share of total charges from churned customers | 15.9% |
| Churn with 4+ service calls vs 0–3 | 51.7% vs 11.3% |
| Churn with vs without international plan | 42.4% vs 11.5% |
| Churn for bills of $80+ (81 customers) | 77.8% |
| International plan + 4+ calls (28 customers) | 67.9% |
| Churn in the 250–299 and 300+ day-minute bands | 42.8% and 74.4% |
| States table | 51 states, California highest (26.5%), Hawaii lowest (5.7%) |

Slicer test: International Plan = Yes gave 323 · 137 · 42.4% · 43.6% · 1.46 on page 1, and the same selection was active on page 2 (sync works).

## Insights for the business
1. **Repeated support contact is the clearest warning sign.** Customers with four or more service calls churn at 51.7%, against 11.3% for those with fewer calls.
2. **Risk factors compound.** International plan holders who also made 4+ calls churn at 67.9% (19 of 28 customers). Without the plan and with 0–3 calls, the rate is 8.2%.
3. **Heavy daytime users and customers with high bills churn most.** Churn reaches 42.8% at 250–299 day minutes and 74.4% above 300, and customers with bills of $80+ churn at 77.8%. Churned customers were billed more on average ($65.36 vs $58.45), so they account for 15.9% of charges while being 14.5% of customers.
4. **State differences are uncertain.** Rates range from 5.7% to 26.5%, but each state has only 34–106 customers, so much of the spread may be chance. The dashboard shows customer counts beside every rate and does not single states out for action.

## Recommended actions
1. Escalate any customer reaching their 4th service call to a retention specialist.
2. Review the international plan's pricing and value, starting with plan holders who contact support.
3. Test loyalty offers for high-bill, heavy-usage customers against a control group.

## Design decisions
- **Rates, not counts:** groups differ hugely in size (3,010 vs 323 customers), so only rates are comparable. Counts appear in tooltips and tables.
- **Orange only for high-risk groups (churn rate ≥ 30%), gray for context,** with a gray reference line at the overall rate. The same colors are used in the Python charts.
- **KPIs → drivers → detail:** the layout follows the order a manager asks questions.
- **No map:** with 34–106 customers per state, a map would make small-sample noise look like a geographic pattern.
- **Synced slicers** give one consistent filter context across both pages.

## Sharing
The dashboard is shared through this repository: the PDF and screenshots can be viewed anywhere, and `powerbi/` holds the Power Query script, the DAX measures and the theme used to build it. The PDF is a two-page snapshot captured from Power BI Desktop with no filters applied. The native `.pbix` file is not in this public copy and is kept with the internship submission files. Publishing to the Power BI Service needs a work or school Microsoft account and was not done for this project.

## Limitations
- The dataset is a static snapshot, so the dashboard has no time dimension and cannot show trends over months.
- The Power Query script reads a local CSV path (`C:\Projects\codveda-data-analytics-internship\data\processed\churn_dashboard_data.csv`). To build the dashboard from another folder, change the script's `FilePath` step.
