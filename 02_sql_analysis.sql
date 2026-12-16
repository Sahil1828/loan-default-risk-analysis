-- create database LoanDefaultDB;
use LoanDefaultDB;

-- Preview the data
SELECT top 10
FROM credit_risk;

-- Q1: How does the default rate differ by loan grade?

select loan_grade, sum(loan_status) as defaults, count(*) as total_loans,
cast(sum(loan_status) * 100.0 / count(*) as decimal(5,2)) as default_rate_pct
from credit_risk
group by loan_grade
order by loan_grade;

-- Finding: default rate climbs from ~10% (grade A) to ~98% (grade G).
-- Biggest jump is from grade C to D (21% to 59%).


-- Q2: How does the default rate differ by home ownership?


select person_home_ownership, sum(loan_status) as defaults, count(*) as total_loans,
cast(sum(loan_status) * 100.0 / count(*) as decimal(5,2)) as default_rate_pct
from credit_risk
group by person_home_ownership
order by default_rate_pct desc;

-- Finding: renters default at 31.6% vs 7.5% for owners and 12.6% for mortgage holders.
-- Renters are about half of all loans but about 73% of defaults.
-- "OTHER" has only 106 loans, so its rate is not reliable.


-- Q3: Do people with a previous default, default again more often?

select cb_person_default_on_file, sum(loan_status) as defaults ,count(*) as total_loans, 
cast(sum(loan_status)*100.0 / count(*) as decimal(5,2)) as default_rate_pct
from credit_risk
group by cb_person_default_on_file;

-- Finding: borrowers with a previous default on file default at about 38% vs about 18.5% for those without.
-- Previous default history is a strong risk signal.


-- Q4: Does default rise as the loan takes up more of income?

select case when loan_percent_income < 0.10 then '1. Under 10%'
when loan_percent_income < 0.20 then '2. 10-20%'
when loan_percent_income < 0.30 then '3. 20-30%'
else '4. 30% and above'
end as loan_to_income_pct,
sum(loan_status) as defaults, count(*) as total_loans,
cast(sum(loan_status)*100.0 / count(*) as decimal(5,2)) as default_rate_pct
from credit_risk
group by case when loan_percent_income < 0.10 then '1. Under 10%'
when loan_percent_income < 0.20 then '2. 10-20%'
when loan_percent_income < 0.30 then '3. 20-30%'
else '4. 30% and above'
end
order by loan_to_income_pct;

-- Finding: default rate rises from 11.6% (loan under 10% of income) to 65.6% (30% or more).
-- Sharpest jump is above 30%.


-- Q5: How does default rate change as risk flags stack up?

with flagged as (
select loan_status,
(case when loan_grade in ('D', 'E', 'F', 'G') then 1 else 0 end
+ case when loan_percent_income >= 0.30 then 1 else 0 end
+ case when cb_person_default_on_file = 1 then 1 else 0 end
+ case when person_home_ownership = 'RENT' then 1 else 0 end) as risk_flags
from credit_risk
)
select risk_flags, sum(loan_status) as defaults, count(*) as total_loans,
cast(sum(loan_status)*100.0/ count(*) as decimal(5,2)) as default_rate_pct
from flagged
group by risk_flags
order by risk_flags;

-- Finding: default rate rises from 5.8% (0 flags) to 98.6% (4 flags).
-- Sharpest jump is from 1 to 2 flags (12.6% to 54.6%).
-- Borrowers with 2+ flags are about 24% of loans but about 67% of defaults.


-- Q6a: If we reject loans with 2 or more risk flags, what do we gain and lose?

with flagged as (
select loan_status,
(case when loan_grade in ('D','E','F','G') then 1 else 0 end
+ case when loan_percent_income >= 0.30 then 1 else 0 end
+ case when cb_person_default_on_file = 1 then 1 else 0 end
+ case when person_home_ownership = 'RENT' then 1 else 0 end) as risk_flags
from credit_risk
)
select
sum(case when risk_flags >= 2 then 1 else 0 end) as loans_rejected,
sum(case when risk_flags >= 2 and loan_status = 1 then 1 else 0 end) as defaults_avoided,
sum(case when risk_flags >= 2 and loan_status = 0 then 1 else 0 end) as good_loans_lost,
cast(sum(case when risk_flags >= 2 and loan_status = 1 then 1 else 0 end) * 100.0
/ sum(case when loan_status = 1 then 1 else 0 end) as decimal(5,2)) as pct_defaults_avoided,
cast(sum(case when risk_flags >= 2 and loan_status = 0 then 1 else 0 end) * 100.0
/ sum(case when loan_status = 0 then 1 else 0 end) as decimal(5,2)) as pct_good_loans_lost
from flagged;

-- Finding: rejecting loans with 2+ risk flags avoids 67.2% of defaults (4,761)
-- but also rejects 12.0% of good loans (3,046).

-- Q6b: Now, if we reject loans with 3 or more risk flags.

with flagged as (
select loan_status,
(case when loan_grade in ('D','E','F','G') then 1 else 0 end
+ case when loan_percent_income >= 0.30 then 1 else 0 end
+ case when cb_person_default_on_file = 1 then 1 else 0 end
+ case when person_home_ownership = 'RENT' then 1 else 0 end) as risk_flags
from credit_risk
)
select
sum(case when risk_flags >= 3 then 1 else 0 end) as loans_rejected,
sum(case when risk_flags >= 3 and loan_status = 1 then 1 else 0 end) as defaults_avoided,
sum(case when risk_flags >= 3 and loan_status = 0 then 1 else 0 end) as good_loans_lost,
cast(sum(case when risk_flags >= 3 and loan_status = 1 then 1 else 0 end) * 100.0
/ sum(case when loan_status = 1 then 1 else 0 end) as decimal(5,2)) as pct_defaults_avoided,
cast(sum(case when risk_flags >= 3 and loan_status = 0 then 1 else 0 end) * 100.0
/ sum(case when loan_status = 0 then 1 else 0 end) as decimal(5,2)) as pct_good_loans_lost
from flagged;

-- Recommendation: reject borrowers with 3+ risk flags (avoids 23.6% of defaults, loses only 1.9% of good loans).
-- Send 2-flag borrowers for manual review rather than rejecting them outright.
