# Loan Default Risk Analysis

An end-to-end analysis of loan default risk using **SQL, Python and Power BI**. It finds which borrower segments default the most and turns the findings into lending recommendations.

> The business scenario is illustrative. The data is a public credit risk dataset, not real bank records.

## Project Overview

This project analyzes a portfolio of about 32,400 personal loans to understand why loans default and where a lender should tighten its rules. It combines Python for cleaning and exploration, SQL for business analysis, and Power BI for a two-page dashboard, and ends with practical lending recommendations.

## Dashboard

**Executive Overview**

![Executive Overview](images/dashboard_overview.png)

**Risk Segments**

![Risk Segments](images/dashboard_segments.png)

## Business Problem

A retail lender needs to understand why loans default, and where it should tighten approval rules to reduce losses without turning away too many good customers.

**Questions answered**
- Which customer segments default the most?
- How much of the default problem comes from the riskiest segments?
- What lending rules would reduce defaults, and what do they cost?

## Key Objectives

- Measure the overall default rate and the size of the problem.
- Find the borrower segments with the highest default risk (loan grade, loan burden, home ownership, loan purpose).
- Show how much of total defaults the riskiest segments cause.
- Build a simple High / Medium / Low risk tier from the findings.
- Turn the findings into lending recommendations, including their trade-offs.

## Dataset

- **Source:** Kaggle, "Credit Risk Dataset" (simulated credit bureau data)
- **Size:** 32,581 loans and 12 columns, reduced to **32,401 loans** after cleaning
- **Target:** `loan_status` (1 = default, 0 = repaid)

| Column | Description |
|---|---|
| person_age | Applicant's age in years |
| person_income | Annual income |
| person_home_ownership | RENT, OWN, MORTGAGE or OTHER |
| person_emp_length | Years of employment |
| loan_intent | Purpose of the loan |
| loan_grade | Lender's risk grade, A (safest) to G (riskiest) |
| loan_amnt | Loan amount requested |
| loan_int_rate | Interest rate on the loan |
| loan_status | **Target:** 1 = default, 0 = repaid |
| loan_percent_income | Loan amount as a share of income |
| cb_person_default_on_file | Y/N: prior default recorded by the credit bureau |
| cb_person_cred_hist_length | Length of credit history in years |

## Data Analysis Workflow

Raw data → Data cleaning (Python) → Exploratory analysis (Python) → Business analysis (SQL) → Dashboard (Power BI) → Insights and recommendations

1. **Data cleaning:** removed duplicates and impossible values (ages over 100, 60+ years of employment, 9 extreme incomes). Filled missing employment length with the median and missing interest rate with the median of the same loan grade.
2. **Exploratory analysis:** default rate by grade, home ownership, loan purpose and loan-to-income band.
3. **Business analysis:** 5 SQL queries using GROUP BY, CASE, subqueries, CTEs and window functions (`sql/business_queries.sql`).
4. **Dashboard:** 2 pages with KPI cards, gradient charts, a risk heatmap and slicers.
5. **Insights:** findings, recommendations and limitations.

## Key Findings

- **Overall default rate is 21.9%** (7,088 defaults out of 32,401 loans).
- **Risk rises sharply with loan grade:** 10% (A), 16% (B), 21% (C), then **59% (D)** and up to **98% (G)**. The big jump is between C and D.
- **Grades D to G are about 15% of loans but cause about 42% of all defaults.**
- **Loans above 30% of income default at 70%**, against 14% for loans up to 20% of income. These loans are 12% of the portfolio but cause **38% of defaults**.
- **Renters default at 31.6%**, versus 12.6% for borrowers with a mortgage and 7.5% for owners.
- **Debt consolidation (28.7%), medical (26.8%) and home improvement (26.2%) loans are the riskiest purposes.** Venture loans are the safest (14.9%).
- **Age has almost no effect** on default.
- A simple rule-based risk tier (grade D or worse, or loans above 30% of income = High) puts 24% of loans in the High tier, with a 63% default rate. It holds **71% of all defaults**.

### Key Charts

**Default rate by loan grade**

![Default rate by loan grade](images/default_rate_by_grade.png)

**Default rate by loan-to-income band**

![Default rate by loan-to-income band](images/default_rate_by_loan_to_income.png)

**Default rate by home ownership**

![Default rate by home ownership](images/default_rate_by_home_ownership.png)

**Default rate by loan purpose**

![Default rate by loan purpose](images/default_rate_by_loan_purpose.png)

## Recommendations

1. Tighten approval or raise pricing for loans in grade D and below.
2. Cap loans at about 30% of the applicant's income, or require extra checks above that level.
3. Review renters applying for debt consolidation, medical or home improvement loans more closely.

**Trade-off:** about 37% of loans in the High tier were actually repaid. A strict rule avoids many defaults but also turns away good customers, so the cut-offs should be tested against the lender's cost of default versus its lost interest income.

## Limitations

- The analysis shows associations, not causes.
- Some segment combinations have very few loans (for example grade G with OTHER home ownership), so their rates are unreliable or blank.
- Loan grade is assigned by the lender, so it already reflects risk.
- No predictive model was built in this version.

## Project Structure

```
loan-default-risk-analysis/
├── data/
│   ├── credit_risk_dataset.csv    # raw data
│   └── loan_data_clean.csv        # cleaned data
├── notebooks/
│   └── loan_analysis.ipynb        # cleaning and EDA
├── sql/
│   └── business_queries.sql       # 5 business queries
├── dashboard/
│   └── loan_dashboard.pbix        # Power BI dashboard
├── images/                        # charts and dashboard screenshots
└── README.md
```

## How to Run

1. Install the libraries: `pip install pandas matplotlib seaborn`
2. Open `notebooks/loan_analysis.ipynb` and run the cells in order. This also creates `data/loans.db` for the SQL queries.
3. Open `dashboard/loan_dashboard.pbix` in Power BI Desktop (it loads `data/loan_data_clean.csv`).

## Tools

Python (pandas, matplotlib), SQL (SQLite), Power BI, Git and GitHub.

## Possible Next Steps

- Add a logistic regression model to predict default.
- Test the cost of different approval cut-offs.