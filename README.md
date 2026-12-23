# Zippto Night Owl: should night delivery continue?

Zippto, a 10-minute grocery app, launched midnight to 4 AM delivery in 4 cities and waived the delivery fee for a random half of users. This project tests whether night delivery loses money or builds a habit.

**Recommendation: change it, don't stop it.** Charge ₹25 at night and test fewer night stores where demand is thin.

- Report: [REPORT.md](REPORT.md)
- Live dashboard: ADD YOUR STREAMLIT LINK HERE

## Key findings (since launch, 28 September 2026)
| Metric | Night | Day |
|---|---|---|
| Average order value | ₹475.08 | ₹575.30 |
| On-time delivery | 80.31% | 66.58% |
| Contribution margin per order | -₹21.52 | ₹97.17 |
| Refund rate | 2.719% | 1.810% |

- Night orders are 16.89% of all orders, and 85.72% of night customers ordered at night at least twice,
- Free delivery lifted night orders per user by 14.85%, but the lift fell to almost zero by week 8.
- Hyderabad has the worst night margin, at -₹52.14 per order.
- Margin does not deduct refunds. Deducting them in full gives -₹34.44 per night order.

## Data
About 340,000 raw order rows over 16 weeks, plus customers, stores, riders, experiment groups and costs. The dataset is not included in this repo.

## Cleaning
- Removed 3,702 duplicate rows and all test orders.
- Converted 1,02,224 UTC timestamps to IST.
- Standardised city names to four values.
- Kept delivered orders (316,981) and linked refunds to the original order.

## Tools
SQL (DuckDB), Python, pandas, Streamlit.

## Files
- `sql/01_clean.sql`: cleaning
- `sql/02_answers.sql`: the 12 business questions
- `sql/03_insights.sql`: experiment trend and store scenario
- `build.py`: runs the SQL and saves summary tables to `data/`
- `app.py`: dashboard

## Run it
1. `pip install -r requirements.txt`
2. Unzip the Zippto dataset into this folder.
3. `python build.py`
4. `streamlit run app.py`
