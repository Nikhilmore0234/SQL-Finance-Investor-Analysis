# Finance Investor Analysis (SQL Server)

A SQL project analysing the investment behaviour of 40 investors: who they are, what they invest in, why, and for how long. Built as part of my Financial Analyst program at CoachX.

## Dataset

- 40 investors, 24 columns
- Includes age, gender, investment avenues, savings objective, investment purpose and duration, expected returns, monitoring frequency, reasons for choosing an avenue, and source of information
- Dataset provided as part of the course

## Tools

- Microsoft SQL Server (SSMS)

## SQL concepts used

| Level | Concepts |
|---|---|
| Basic | `COUNT`, `DISTINCT`, `AVG`, `GROUP BY`, `WHERE`, `ORDER BY`, `TOP` |
| Intermediate | `CASE`, `IN`, subqueries, `RANK() OVER`, views |
| Advanced | CTEs, window functions (`PARTITION BY`), views, cohort analysis |

## What is covered (26 questions)

- **Basic (10):** record counts, distinct avenues, average age by gender, investors per avenue, most preferred avenue, filtering by age and avenue, source of information
- **Intermediate (10):** age ranges, percentage contribution, Equity vs Fixed Deposit comparison, dominant decision factor, purpose vs duration, popularity ranking, monitoring frequency, objective vs avenue, top reason for Mutual Funds, long-term investors view
- **Advanced (6):** investor segmentation (CTE), risk-appetite ranking, window-function trends, reporting view, objective vs avenue inconsistencies, age cohort analysis

## Key findings

- **Mutual Funds are the most popular avenue:** 18 of 40 investors (45%), followed by Equity (25%), Fixed Deposits (22.5%) and PPF (7.5%).
- **Returns drive decisions:** 25 of 40 investors name returns as the main factor, ahead of risk (14).
- **Wealth creation dominates:** 32 of 40 investors invest for wealth creation, mostly over 1 to 5 years.
- **Retirement planning is the top savings goal:** 24 of 40 investors, ahead of health care (13) and education (3).
- **Safer choices rise with age:** Fixed Deposits are 33% of the Senior (31 to 35) cohort versus 10% of the Young (up to 25) cohort. Mutual Funds lead in every age group.
- **Most investors monitor monthly:** 29 of 40, with 11 checking weekly or daily.
- **Some goals and choices do not match:** 9 investors (22.5%) pick an avenue that conflicts with their stated objective, such as a Capital Appreciation goal with Fixed Deposits.

## Assumptions

- No `Safety` value exists in the `Objective` column, so that query correctly returns 0.
- "Frequent" monitoring = Weekly or Daily.
- "Long-term" = 3-5 years or More than 5 years.
- Risk appetite is approximated by expected return (`Expect`): higher expected return = higher risk appetite.
- Objective/avenue inconsistency rules: Capital Appreciation with Fixed Deposits or PPF, and Income with Equity.
- Age ranges / cohorts: Young (up to 25), Mid (26 to 30), Senior (31 to 35).

## How to run

1. Create a database named `FINANCE` in SQL Server.
2. Import the dataset into a table named `FINANCE` (SSMS: right-click the database, Tasks, Import Flat File).
3. Open `Finance_Project.sql` and run it section by section.

## Files

- `Finance_Project.sql`: all 26 queries with comments
- `README.md`: project summary

## About me

Aspiring Financial Analyst learning SQL, Advanced Excel, Power BI, Python and financial modeling.
