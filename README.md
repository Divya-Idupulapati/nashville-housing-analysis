# Nashville Housing Market Analysis

## Overview
This project performs an end-to-end analysis of Nashville's real estate market using SQL, Python, and Power BI. Starting with 56,000+ raw property records, the project covers data cleaning, exploratory data analysis, business question answering, machine learning price prediction, and an interactive Power BI dashboard — all built to uncover actionable insights for real estate investors and decision-makers.

---

## Tools Used
- **SQL (MySQL)** — data cleaning and business analysis
- **Python** — EDA, statistical analysis, and machine learning
- **Pandas, Matplotlib, Seaborn** — data manipulation and visualization
- **Scikit-learn** — Linear Regression and Random Forest models
- **Power BI** — interactive dashboard
- **Jupyter Notebook** — development environment

---

## Dataset
- **nashville_housing_clean.csv** — cleaned dataset exported from SQL
- 56,000+ raw property records cleaned down to 24,000 quality records
- Features include: sale price, property city, land use, year built, bedrooms, bathrooms, acreage, land value, building value, vacancy status, and ownership type
- Time range: 2013 – 2018

---

## Project Pipeline

```
Raw Data → SQL Cleaning → Python EDA & ML → Power BI Dashboard
```

---

## Phase 1 — SQL Data Cleaning
- Standardized date formats
- Populated missing property addresses using self-join on ParcelID
- Parsed address fields into separate street, city, and state columns
- Standardized SoldAsVacant field (Y/N → Yes/No)
- Removed duplicate records using ROW_NUMBER() and CTEs
- Dropped unused columns
- Created optimized SQL Views as Power BI data sources

---

## Phase 2 — Python EDA & Business Questions
After loading the SQL-cleaned data into Python, further validation was performed and ~30,000 rows with excessive nulls were dropped to retain 24,000 high-quality records.

**Business questions answered:**
1. How has the Nashville housing market grown over time?
2. Which cities and property types command the highest prices?
3. Are buyers overpaying or getting deals?
4. What property features drive sale price the most?
5. Where are the best investment opportunities?
6. Can we predict a property's sale price from its features?

---

## Phase 3 — Machine Learning
Built and compared two models to predict property sale prices:

| Model | R² Score | MAE |
|---|---|---|
| Linear Regression | 0.727 | $72,363 |
| Random Forest | 0.755 | $64,895 |

**Random Forest outperformed** with R² of 0.755 and MAE of $64,895.

**Top price drivers identified:**
- Building Value
- Land Value
- Property City

---

## Phase 4 — Power BI Dashboard
Interactive dashboard visualizing:
- Market trends and avg sale price by year
- City-level price and volume comparisons
- Deal categorization (Overpaid / Fair Value / Good Deal)
- Property era pricing analysis
- Vacant land investment opportunities

> **Note:** `.pbix` file is included. Open with Power BI Desktop and reconnect to the CSV data source locally.

---

## Key Findings
- Nashville avg sale price grew significantly from 2013 to 2018
- Building value and land value are the strongest predictors of sale price
- New builds (2010+) command the highest average prices
- Majority of transactions fell within fair market value range

---

## How to Run
1. Import raw data into MySQL and run `SQL_Nashville_FullProject.sql`
2. Open `nashville_Housing_Analysis.ipynb` in Jupyter Notebook and run all cells
3. Open `Nashville_Housing.pbix` in Power BI Desktop and connect to `nashville_housing_clean.csv`

**Required Python libraries:**
```
pip install pandas numpy matplotlib seaborn scikit-learn
```

---

## Author
**Divya Idupulapati**
- Email: idupulapatidivya07@gmail.com
