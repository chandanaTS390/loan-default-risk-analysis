-- Business queries for the Loan Default project
-- Table: loans (cleaned credit risk data, one row per loan)

-- Query 1: Default rate by loan grade
SELECT
    loan_grade,
    COUNT(*) AS total_loans,
    ROUND(AVG(loan_status) * 100, 1) AS default_rate
FROM loans
GROUP BY loan_grade
ORDER BY loan_grade;


-- Query 2: Default risk by loan burden (loan as a share of income)
SELECT
    CASE
        WHEN loan_percent_income > 0.30 THEN 'High (above 30%)'
        WHEN loan_percent_income > 0.20 THEN 'Medium (20-30%)'
        ELSE 'Low (up to 20%)'
    END AS burden_level,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(AVG(loan_status) * 100, 1) AS default_rate,
    ROUND(SUM(loan_status) * 100.0 / (SELECT SUM(loan_status) FROM loans), 1) AS share_of_all_defaults
FROM loans
GROUP BY burden_level
ORDER BY default_rate DESC;


-- Query 3: Riskiest loan purposes within each home ownership group (window function)
SELECT
    person_home_ownership,
    loan_intent,
    COUNT(*) AS total_loans,
    ROUND(AVG(loan_status) * 100, 1) AS default_rate,
    RANK() OVER (
        PARTITION BY person_home_ownership
        ORDER BY AVG(loan_status) DESC
    ) AS risk_rank
FROM loans
GROUP BY person_home_ownership, loan_intent
HAVING COUNT(*) >= 30
ORDER BY person_home_ownership, risk_rank;

-- Query 4: Share of total defaults by loan grade, with running total (CTE + window functions)
WITH grade_stats AS (
    SELECT
        loan_grade,
        COUNT(*) AS total_loans,
        SUM(loan_status) AS defaults
    FROM loans
    GROUP BY loan_grade
)
SELECT
    loan_grade,
    total_loans,
    defaults,
    ROUND(defaults * 100.0 / SUM(defaults) OVER (), 1) AS pct_of_all_defaults,
    ROUND(SUM(defaults) OVER (ORDER BY loan_grade) * 100.0 / SUM(defaults) OVER (), 1) AS cumulative_pct
FROM grade_stats
ORDER BY loan_grade;

-- Query 5: Simple risk tiers combining loan grade and loan burden (CTE + CASE)
WITH tiered AS (
    SELECT
        *,
        CASE
            WHEN loan_grade IN ('D', 'E', 'F', 'G') OR loan_percent_income > 0.30 THEN 'High'
            WHEN loan_grade = 'C' OR loan_percent_income > 0.20 THEN 'Medium'
            ELSE 'Low'
        END AS risk_tier
    FROM loans
)
SELECT
    risk_tier,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(AVG(loan_status) * 100, 1) AS default_rate,
    ROUND(SUM(loan_status) * 100.0 / (SELECT SUM(loan_status) FROM loans), 1) AS share_of_all_defaults
FROM tiered
GROUP BY risk_tier
ORDER BY default_rate DESC;