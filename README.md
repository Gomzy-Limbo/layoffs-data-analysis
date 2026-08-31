# SQL Layoffs Data Analysis

Data cleaning and exploratory analysis of a real-world tech layoffs dataset using MySQL — covering deduplication, standardization, null handling, time-trend analysis, and ranked breakdowns by company/industry.

---

## Data Source

The raw dataset (`data/layoffs_raw.csv`) contains company-level layoff records including company name, location, industry, total laid off, percentage laid off, date, funding stage, country, and funds raised.

The cleaned version (`data/cleaned_layoffs.csv`) is the output after the cleaning process below.

## Tools Used

MySQL

## Approach

### 1. Data Cleaning

Worked entirely on staging tables, never touching the raw data directly:

- **Removed duplicates** using `ROW_NUMBER() OVER (PARTITION BY ...)` across all relevant columns (company, location, industry, layoff figures, date, stage, country, funds raised) to correctly identify true duplicate rows
- **Standardized inconsistent values** — merged variants like "Crypto," "CryptoCurrency," and "Crypto Currency" into a single "Crypto" label, and normalized "United States." to "United States"
- **Converted the date column** from text to a proper `DATE` type
- **Handled nulls and blanks** — backfilled missing `industry` values using a self-join against other rows for the same company, and removed rows with no usable layoff data (`total_laid_off` and `percentage_laid_off` both null)
- **Dropped the helper column** (`row_num`) used during deduplication once cleaning was complete

### 2. Exploratory Data Analysis

- Single-dimension breakdowns: total layoffs by company, industry, country, and funding stage
- Time-range check to confirm the dataset spans the COVID-19 period (March 2020 – March 2023)
- Monthly layoff trend, plus a **rolling cumulative total** using `SUM() OVER (ORDER BY month)`
- **Top 5 companies and top 5 industries by layoffs, per year**, using `DENSE_RANK() OVER (PARTITION BY year ORDER BY total DESC)`

## Key Findings

- **Total layoffs recorded:** 383,159 between March 2020 and March 2023 (based on the rolling monthly total)
- **Timeframe:** The dataset spans roughly 3 years, aligning closely with the COVID-19 pandemic period, suggesting most of these layoffs were pandemic-driven rather than typical market cycles
- **2022 was the peak year** for layoffs. 2023 data only covers ~3 months but its total was already approaching 2022's full-year total, suggesting the trend was accelerating rather than slowing down
- **United States was the most affected country by a wide margin** — likely reflecting both the size of the US tech sector and the dataset's US-heavy coverage
- **Consumer, retail, and transportation industries were hit hardest**, while manufacturing, fintech, and aerospace were comparatively insulated
- **Post-IPO companies accounted for the highest layoff volume by stage** — larger, publicly listed companies cut more total jobs than early-stage startups, likely due to scale rather than distress alone
- **116 companies laid off 100% of their staff** (`percentage_laid_off = 1`), effectively shutting down entirely
- **Top 5 companies and top 5 industries by layoffs were identified for each year** ; Uber led in 2020, while ByteDance topped the list in 2021, Meta in 2022 and Google in 2023, suggesting no single company dominated layoffs across the full period.

## Notes & Limitations

- `percentage_laid_off` was not used as a primary metric since the dataset lacks each company's total headcount, making the percentage figure hard to interpret in isolation
- The dataset appears heavily skewed toward US companies, which limits how much can be concluded about global layoff patterns from country-level comparisons
- 2023 figures represent only a partial year (through March), so year-over-year comparisons involving 2023 should be read with that in mind.
