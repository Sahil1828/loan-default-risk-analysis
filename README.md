# Loan Default Risk Analysis

**Business question:** Which borrowers are most likely to default, and what lending rule would reduce losses without turning away too many good borrowers?

**Tools:** Python (pandas, NumPy, Matplotlib, Seaborn), SQL Server (T-SQL), Power BI (DAX)

## Dashboard

![Overview](overview.png)
![Risk Rules](risk_rules.png)

## Data

[Credit Risk Dataset (Kaggle)](https://www.kaggle.com/datasets/laotse/credit-risk-dataset): 32,581 loans, 12 columns. `loan_status = 1` means the loan defaulted.

## Process

1. **Cleaning (Python):** removed 165 duplicate rows and 7 rows with impossible values (age above 100, or employment length longer than age minus 14). Filled 887 missing employment lengths with the median and 3,094 missing interest rates with the median for each loan grade. Added flag columns to show which values were filled. Final data: 32,409 rows. The default rate changed only from 21.82% to 21.87%.
2. **Visualization (Matplotlib, Seaborn):** charted default rate by loan grade against the overall default rate.
3. **Analysis (SQL Server):** default rates by loan grade, home ownership, previous default and loan size relative to income, using aggregations, CASE statements and CTEs.
4. **Risk flags:** each loan scores 1 point for loan grade D-G, loan above 30% of income, previous default on file, and renting (score 0 to 4).
5. **Dashboard (Power BI):** two pages, an overview and a page on risk flags and lending rules, built with DAX measures and slicers.

## Key findings

![Default rate by loan grade](default_rate_by_grade.png)

- Overall default rate: **21.87%** (about 1 in 5 loans).
- Default rate rises from **9.96%** (grade A) to **98.44%** (grade G), with the biggest jump between grades C and D.
- Renters default at **31.61%**, against 7.49% for owners and 12.62% for mortgage holders.
- Loans above 30% of income default at **65.56%**, against 11.59% for loans under 10%.
- Default rate climbs from **5.80%** (0 flags) to **98.57%** (4 flags). Borrowers with 2 or more flags are about 24% of loans but about 67% of defaults.

## Recommendation

| Rule | Loans rejected | Defaults avoided | Good loans lost |
|---|---|---|---|
| Reject at 2+ flags | 7,807 | 67.17% | 12.03% |
| Reject at 3+ flags | 2,142 | 23.55% | 1.87% |

Reject borrowers with 3+ flags, and send 2-flag borrowers for manual review.

## Limitations

- All four flags are weighted equally.
- The data covers approved loans only, so results may not apply to all applicants.
- There is no repayment or interest information, so profit cannot be measured.
- The home ownership category "OTHER" (106 loans) is excluded from the dashboard chart because it is too small to be reliable.

## Files

- `01_explore_data.ipynb`: data exploration, cleaning and chart
- `02_sql_analysis.sql`: SQL queries (Q1 to Q6)
- `loan_default_dashboard.pbix`: Power BI dashboard
- `default_rate_by_grade.png`, `overview.png`, `risk_rules.png`: charts and dashboard screenshots
