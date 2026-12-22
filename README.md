# Smartphone Market & Pricing Analysis

An end-to-end data analysis project on **1,020 smartphones** (specs, price and rating).
It covers data cleaning, EDA, feature engineering, statistical testing, SQL analysis and data preparation for Power BI.

Everything is written in simple Python with comments, and runs inside Jupyter Notebook.

---

## Project Structure

```
Smartphone_Market_Pricing_Analysis/
│
├── data/
│   ├── smartphone_raw.csv            # original raw data
│   ├── smartphone_cleaned.csv        # output of notebook 01
│   ├── smartphone_features.csv       # output of notebook 03
│   ├── smartphone_model_ready.csv    # encoded data for machine learning (notebook 03)
│   ├── dropped_rows.csv              # rows removed during cleaning (kept for reference)
│   └── smartphone.db                 # SQLite database (notebook 05)
│
├── images/                           # all charts saved by the notebooks
│
├── notebooks/
│   ├── 01_data_cleaning.ipynb
│   ├── 02_eda.ipynb
│   ├── 03_feature_engineering.ipynb
│   ├── 04_statistical_testing.ipynb
│   ├── 05_sql_analysis.ipynb
│   └── 06_powerbi_data_prep.ipynb
│
├── powerbi/                          # csv files ready to load in Power BI (notebook 06)
│
├── sql/
│   └── queries.sql                   # 15 SQL queries used in notebook 05
│
├── README.md
└── requirements.txt
```

---

## How to Run

1. Install the libraries:
   ```
   pip install -r requirements.txt
   ```
2. Open the `notebooks` folder in Jupyter Notebook or VS Code.
3. Run the notebooks **in order, from 01 to 06** (each notebook uses the file made by the previous one).
   Use **Run All** inside each notebook.

> All file paths are relative (`../data/...`), so run the notebooks from inside the `notebooks` folder.

---

## What Each Notebook Does

| # | Notebook | What it does |
|---|----------|--------------|
| 01 | Data Cleaning | Removes hidden characters, fixes shifted columns, turns long text columns (processor, RAM, battery, display, camera ...) into clean numeric columns |
| 02 | EDA | 15 charts: price distribution, brand analysis, specs vs price, 5G, OS, ratings, correlation heatmap |
| 03 | Feature Engineering | Fills missing values, creates price segments, PPI, spec score, value score, and an encoded file for ML |
| 04 | Statistical Testing | Shapiro-Wilk, Spearman correlation, Mann-Whitney U, Kruskal-Wallis, Chi-square, plus a simple price prediction model |
| 05 | SQL Analysis | Builds a SQLite database and runs 15 queries (GROUP BY, CASE WHEN, CTE, window function) |
| 06 | Power BI Data Prep | Creates 5 tidy csv files in the `powerbi` folder (no dashboard is built here) |

---

## Key Findings

- **Data size:** 943 of the 1,020 raw rows were normal smartphones. The other 77 (feature phones, foldables and a few iPhone rows with a different layout) were removed and saved in `data/dropped_rows.csv`.
- **Price is very skewed:** the median price is about Rs 19,988 but the average is about Rs 29,804, because a few luxury phones are very costly.
- **5G matters:** the median price of 5G phones is Rs 28,999 against Rs 12,499 for non-5G phones (the difference is statistically significant).
- **NFC phones** have a median price of Rs 39,990 against Rs 14,499 for phones without NFC.
- **Strongest links with price (Spearman):** rating (about 0.79), clock speed, RAM and storage (about 0.77 each), fast charging power (about 0.70).
- **Battery size is not a price driver:** it has a small negative correlation with price, because cheap phones already have 5000 mAh batteries and iPhones have smaller ones.
- **Brands (with 10+ phones):** Apple has the highest average price (about Rs 1.03 lakh); itel, Tecno and Infinix sit at the budget end.
- **Prediction:** a simple Linear Regression and a Random Forest both explain about 86% to 88% of the variation in log price using specs only, with an average error of about 15% in the predicted price.
- **Best value (spec points per Rs 10,000, phones above Rs 10,000):** Motorola Moto G32, Tecno Pova 4 and Realme 10s are at the top.

---

## Important Notes and Assumptions

- **Missing rating:** 86 phones had no rating. In notebook 03 they are filled with the median rating of their price segment. A flag column `rating_missing` keeps track of them, and the statistical tests and Power BI files use only the original ratings. `rating` is **not** used in the prediction model because it would leak price into the features.
- **Outliers:** very costly phones (collector and luxury editions) are **kept** and flagged with `is_price_outlier`.
- **Brand names:** `Redmi` is grouped under `Xiaomi`. `POCO` is kept as its own brand.
- **Refresh rate:** when it is not written in the data, 60 Hz is assumed.
- **Value score and spec score** are simple custom scores made for this project, not an industry standard.

---

## Tools Used

Python, pandas, NumPy, Matplotlib, Seaborn, SciPy, scikit-learn, SQLite, Jupyter Notebook
