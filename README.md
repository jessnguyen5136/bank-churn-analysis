# Bank Customer Churn Analysis

**Tools:** SQL (DuckDB) · Python (pandas, matplotlib) · Tableau
**Dashboard:** [Tableau Public link](https://public.tableau.com/app/profile/jess.nguyen8010/viz/BankCustomerChurnOverview_17962040054400/Dashboard1) · **Notebook:** [`notebooks/churn_analysis.ipynb`](notebooks/churn_analysis.ipynb) · **SQL:** [`sql/analysis.sql`](sql/analysis.sql)

## Business problem
A European retail bank loses about one in five customers. Management needs to know **who leaves, what they take with them, and which customers a retention programme should target first.**

## Data
10,000 customers, 11 attributes (country, gender, age, tenure, balance, number of products, credit card, activity, salary, credit score) and a churn flag (`Exited`). Public dataset from Kaggle ("Bank Customer Churn Prediction").

## Key insights
1. **20.4% of customers churned, taking 185.6m in deposits, or 24.3% of all balances.**
2. **Age 41–60 is the problem zone.** These customers are 31% of the base but churn at 39.7% and account for 60% of lost deposits. Churn reaches 56.2% at 51–60, against 7.5% for 18–30.
3. **Germany churns twice as often as France and Spain** (32.4% vs 16.2% and 16.7%). It has 25% of customers but 52.8% of lost deposits. Women churn more than men in every country.
4. **Two products is the sweet spot.** Two-product customers churn at 7.6%, one-product customers at 27.7%, and holders of 3+ products at 86%.
5. **Inactive customers churn almost twice as often** as active ones (26.9% vs 14.3%).

![Churn drivers](images/churn_drivers.png)

![Dashboard](images/Dashboard%20Bank%20Churn.png)

## Retention segments
A simple rule set the business can apply without a model:

| Segment | Rule | Customers | Churn | Share of lost deposits |
|---|---|---|---|---|
| High risk | Age 41–60 and inactive, **or** 3+ products | 17.8% | 54.8% | 47.4% |
| Medium risk | Everyone else | 57.7% | 16.0% | 45.7% |
| Low risk | 2 products and active | 24.5% | 5.6% | 6.9% |

The high-risk group still holds **58.3m** with customers who have not left yet.

![Risk segments](images/risk_segments.png)

## Recommendations
1. **Start retention with the high-risk segment:** relationship-manager calls and re-activation offers for inactive customers aged 41–60.
2. **Investigate Germany separately.** Churn is high for both genders, which points to a market-level cause (pricing, competition, service).
3. **Cross-sell a second product to one-product customers.** It is a retention lever as well as a revenue one.
4. **Review 3+ product holders.** Churn above 80% suggests mis-selling or unwanted bundles; check product and data quality before any campaign.

## Approach
1. **Clean:** check missing values and duplicates, drop non-analytical columns, add age, balance and risk bands.
2. **SQL:** six queries using aggregation, `CASE WHEN`, CTEs and window functions (`RANK`, `SUM() OVER`, `AVG() OVER PARTITION BY`).
3. **Verify:** headline numbers recomputed in pandas and matched against the SQL output.
4. **Visualise:** charts in Python and an interactive dashboard in Tableau.

## Limitations
- A single snapshot with no dates: the analysis shows association, not cause.
- The 3+ product group is small (326 customers).
- Segments are rule-based for transparency; a predictive model could rank individual customers next.

## AI usage
AI assistants were used to help write code. Every reported number was checked by computing it two ways (SQL and pandas).

## How to run
```bash
pip install -r requirements.txt
jupyter notebook notebooks/churn_analysis.ipynb
```
