# Bank CRM Churn Analysis

End-to-end customer churn analysis for a retail bank using MySQL, Excel, and Power BI.  
The project answers three core questions: Who is leaving?, Why do they leave?, and What should the bank do about it?

---

## Business Problem

The bank is losing 1 in 5 customers. Leadership needs clear answers on the drivers of churn and prioritised actions to reduce losses.

---

## Headline Results

| Metric                      | Value                                      |
|-----------------------------|--------------------------------------------|
| Customers analysed          | 10,000 (France, Germany, Spain)            |
| Customers who left          | 2,037 (20.4% churn)                        |
| Account balances lost       | 185.6M (24% of total balances)             |
| Highest-risk country        | Germany – 32.4% churn (vs ~16% FR/ES)      |
| Highest-risk age group      | 50+ – 45.5% churn                          |
| Immediate opportunity       | 1,020 current high-risk customers holding 135.3M |

---

## Dataset

Seven tables modelled as a star schema:

| Table                          | Type       | Description                                      |
|--------------------------------|------------|--------------------------------------------------|
| Bank_Churn                     | Fact       | Credit score, tenure, balance, products, status, exit flag |
| Customer_Info                  | Dimension  | Age, gender, salary, geography, join date        |
| Gender, Geography, CreditCard, Active_Customer, Exit_Customer | Lookups | Category labels |

---

## Data Quality Highlights

- 10,000 unique customers, no nulls, clean referential integrity
- Fixed critical conflict: 735 customers marked both “exited” and “active” → reclassified as inactive (active rate corrected from 51.5% → 44.2%)
- Zero balances (36% of customers) treated as real values
- NumOfProducts timing unknown → treated with caution

---

## Approach

1. Data audit (keys, nulls, duplicates, logical conflicts)
2. Star schema modelling in MySQL
3. Deep analysis with SQL (joins, CTEs, window functions)
4. Correlation analysis in Excel
5. Interactive Power BI dashboard
6. Actionable recommendations with opportunity sizing and limitations

---

## Key Findings

- Germany accounts for only 25% of customers but 52.8% of lost balances and has ~2× the churn rate of France/Spain
- Product count is the strongest controllable driver:
  - 1 product → 27.7% churn
  - 2 products → 7.6% churn
  - 3–4 products → 86% churn (small sample – needs review)
- Age & gender: churn rises sharply with age (7.5% → 18.9% → 45.5%); women churn higher than men (25.1% vs 16.5%)
- Inactive members leave almost twice as often
- Tenure, salary and credit-card ownership show no meaningful effect on churn
- New customer acquisition grew 70% (2016–2019); 42% of joins happen in Sep–Dec

---

## Recommendations

1. Cross-sell a second product to the 3,675 single-product customers (potential ~1,000 retained customers / ~92M)
2. Run a focused retention programme in Germany (1,695 current customers)
3. Priority outreach to 1,020 watch-list customers (inactive + 1 product + balance ≥ 100k)
4. Review 3–4 product bundle strategy before expanding
5. Start collecting the missing data listed in Limitations

---

## Limitations & Data Gaps

| Question                              | Missing Data                  | Recommended Collection                  |
|---------------------------------------|-------------------------------|-----------------------------------------|
| Campaign effectiveness                | No campaign records           | Campaign, date, control group, cost     |
| Exact reasons for leaving             | No exit reasons               | Short exit survey                       |
| Card rewards impact                   | No reward/spend data          | Reward tier, points, spend              |
| Local economic effects                | No macro data                 | Country-level indicators by year        |
| Lifetime value & exit timing          | No exit dates or revenue      | Exit date, revenue & cost per customer  |
| High zero-balance rate (36%)          | Status unclear                | Account status flag                     |

Findings show associations, not proven causality.

---

# Bank CRM Churn Analysis

End-to-end customer churn analysis for a retail bank using MySQL, Excel, and Power BI.  
The project answers three core questions: Who is leaving?, Why do they leave?, and What should the bank do about it?

---

## Business Problem

The bank is losing 1 in 5 customers. Leadership needs clear answers on the drivers of churn and prioritised actions to reduce losses.

---

## Headline Results

| Metric                      | Value                                      |
|-----------------------------|--------------------------------------------|
| Customers analysed          | 10,000 (France, Germany, Spain)            |
| Customers who left          | 2,037 (20.4% churn)                        |
| Account balances lost       | 185.6M (24% of total balances)             |
| Highest-risk country        | Germany – 32.4% churn (vs ~16% FR/ES)      |
| Highest-risk age group      | 50+ – 45.5% churn                          |
| Immediate opportunity       | 1,020 current high-risk customers holding 135.3M |

---

## Dataset

Seven tables modelled as a star schema:

| Table                          | Type       | Description                                      |
|--------------------------------|------------|--------------------------------------------------|
| Bank_Churn                     | Fact       | Credit score, tenure, balance, products, status, exit flag |
| Customer_Info                  | Dimension  | Age, gender, salary, geography, join date        |
| Gender, Geography, CreditCard, Active_Customer, Exit_Customer | Lookups | Category labels |

---

## Data Quality Highlights

- 10,000 unique customers, no nulls, clean referential integrity
- Fixed critical conflict: 735 customers marked both “exited” and “active” → reclassified as inactive (active rate corrected from 51.5% → 44.2%)
- Zero balances (36% of customers) treated as real values
- NumOfProducts timing unknown → treated with caution

---

## Approach

1. Data audit (keys, nulls, duplicates, logical conflicts)
2. Star schema modelling in MySQL
3. Deep analysis with SQL (joins, CTEs, window functions)
4. Correlation analysis in Excel
5. Interactive Power BI dashboard
6. Actionable recommendations with opportunity sizing and limitations

---

## Key Findings

- Germany accounts for only 25% of customers but 52.8% of lost balances and has ~2× the churn rate of France/Spain
- Product count is the strongest controllable driver:
  - 1 product → 27.7% churn
  - 2 products → 7.6% churn
  - 3–4 products → 86% churn (small sample – needs review)
- Age & gender: churn rises sharply with age (7.5% → 18.9% → 45.5%); women churn higher than men (25.1% vs 16.5%)
- Inactive members leave almost twice as often
- Tenure, salary and credit-card ownership show no meaningful effect on churn
- New customer acquisition grew 70% (2016–2019); 42% of joins happen in Sep–Dec

---

## Recommendations

1. Cross-sell a second product to the 3,675 single-product customers (potential ~1,000 retained customers / ~92M)
2. Run a focused retention programme in Germany (1,695 current customers)
3. Priority outreach to 1,020 watch-list customers (inactive + 1 product + balance ≥ 100k)
4. Review 3–4 product bundle strategy before expanding
5. Start collecting the missing data listed in Limitations

---

## Limitations & Data Gaps

| Question                              | Missing Data                  | Recommended Collection                  |
|---------------------------------------|-------------------------------|-----------------------------------------|
| Campaign effectiveness                | No campaign records           | Campaign, date, control group, cost     |
| Exact reasons for leaving             | No exit reasons               | Short exit survey                       |
| Card rewards impact                   | No reward/spend data          | Reward tier, points, spend              |
| Local economic effects                | No macro data                 | Country-level indicators by year        |
| Lifetime value & exit timing          | No exit dates or revenue      | Exit date, revenue & cost per customer  |
| High zero-balance rate (36%)          | Status unclear                | Account status flag                     |

Findings show associations, not proven causality.

---

© Mahesh Nagargoje

