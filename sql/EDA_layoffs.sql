-- EXPLORATORY DATA ANALYSIS (EDA)
		-- Sometimes EDA may include some cleaning

select *
from layoffs_staging2;
-- percentage_laid_off not much important as we dont have hard value of number of employees

select max(total_laid_off), max(percentage_laid_off)
from layoffs_staging2;

select *
from layoffs_staging2
where percentage_laid_off = 1
order by funds_raised_millions desc; -- all of these companies laid off every one meaning they closed essentially

select company, sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY company
ORDER BY sum_of_laidoffs desc; -- companies with most layoffs in terms of numbers


select min(`date`), max(`date`)
from layoffs_staging2;             -- 3 years of data, it seemth its a covid-19 range so we can assume

select industry, sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY industry              -- consumer industry was hit hardest alongside retail, transportation and others
ORDER BY sum_of_laidoffs desc; -- manufacturing, fintech and aerospace industry was not affected much


select Country, sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY Country             -- United States was affected most with covid basically a big outlier
ORDER BY sum_of_laidoffs desc;


select YEAR(`date`), sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY YEAR(`date`)          -- according to this dataset, 2022 had the most layoffs    
ORDER BY YEAR(`date`) desc; 	-- (given that 2023 only has 3 months in this dataset and sum is near 2022 already)


select stage, sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY stage            
ORDER BY 2 desc; -- POST-IPO (Big companies) had most layoffs


-- based off monthS

SELECT substring(`date`,1,7) as `month`,sum(total_laid_off)
FROM layoffs_staging2
where `date` is not null
GROUP BY `month`
order by 1; 

-- Rolling sum of this

WITH Rolling_total as 
(SELECT substring(`date`,1,7) as `month`,sum(total_laid_off) as summed_layoffs
FROM layoffs_staging2
where `date` is not null
GROUP BY `month`
order by 1
)select `month`, summed_layoffs, SUM(summed_layoffs) OVER (ORDER BY `month`) as rolling_total
from Rolling_total; -- from 2020-03 to 2023-03 there have been 383159 recorded layoffs according to this dataset

select company, year(`date`), sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY company, year(`date`)
order by company;            


with company_year (company, years, total_laid_offs) as 
(select company, year(`date`), sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY company, year(`date`)
),
Company_year_rank as (
select *,
 dense_rank()OVER(partition by years order by total_laid_offs desc) as ranking
from company_year
WHERE years is not null)
select *
from company_year_rank
where ranking < 6;             -- top 5 companies with highest layoffs each year


with industry_year (industry, years, total_laid_offs) as 
(select industry, year(`date`), sum(total_laid_off) as sum_of_laidoffs
from layoffs_staging2
GROUP BY industry, year(`date`)
),
industry_year_rank as (
select *,
 dense_rank()OVER(partition by years order by total_laid_offs desc) as ranking
from industry_year
WHERE years is not null)
select *
from industry_year_rank
where ranking < 6;  -- top 5 industries with highest layoffs each year









