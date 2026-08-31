-- Data Cleaning

SELECT *
FROM layoffs;

--  1: remove duplicates if they exist
--  2: standardize the data
--  3: handle null and empty values
--  4: remove any column which is unneccesarry

-- (always work on staging table)

CREATE TABLE layoffs_staging -- (Duplicate database to work with)
LIKE layoffs;


SELECT *
FROM layoffs_staging;

INSERT layoffs_staging
select *
from layoffs;


-- 1: remove duplicates

SELECT *, ROW_NUMBER () OVER (partition by company, industry, location,
 total_laid_off,percentage_laid_off,`date`,stage,country,
 funds_raised_millions) as ROW_NUM
FROM layoffs_staging;

	-- creating cte to filter it with 'WHERE' row_num > 1
WITH DUPLICATE_CTE AS
(SELECT *, ROW_NUMBER () OVER (partition by company,location, industry,
 total_laid_off,percentage_laid_off,`date`,stage,country,
 funds_raised_millions) as ROW_NUM
FROM layoffs_staging)
select *
from DUPLICATE_CTE
where ROW_NUM > 1;				-- SHOWS the dupes (we can't delete the dupes where row_num > 1 becuase row_num is in cte) 
								-- so we create anther staging which consisats row_num as coulumn


	-- creating another staging so we can delete the dupes
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *, ROW_NUMBER () OVER (partition by company, industry, location,
 total_laid_off,percentage_laid_off,`date`,stage,country,
 funds_raised_millions) as ROW_NUM
FROM layoffs_staging; -- now row number exixts in the actual table and not cte

-- SEE what are you deleting
SELECT *
FROM layoffs_staging2
where ROW_NUM > 1;
-- then delte it after recheck
DELETE 
FROM layoffs_staging2
where ROW_NUM > 1;

SELECT *
FROM layoffs_staging2; -- now row_num table is redundant and serves no purpose so we will remove it in the end

-- 2: Standardizing Data
		-- company column
SELECT *
FROM layoffs_staging2;
SELECT company, trim(company) -- to see if we want to remove the spaces from company coulmn
FROM layoffs_staging2;

update layoffs_staging2
SET company =  trim(company); -- applying the removal Of empty spaces in company colmn 


		-- industry coulumn
SELECT distinct industry
from layoffs_staging2
order by 1;               -- we see that there are industries which are essentially one (Crypto / CryptoCurrency / Crypto Currency)

SELECT *
from layoffs_staging2
where industry like 'Crypto%';  -- to see most general term in a glance

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%'; -- Standardized the industry column entry names


	-- location column
SELECT distinct location
FROM layoffs_staging2
order by 1;            -- every thing seems fine except encoding issue of other languages (UFT8)

-- country column
SELECT distinct country
FROM layoffs_staging2
order by 1;                   -- 'United States' and 'United States.' should be same not different

SELECT * 
FROM layoffs_staging2
where country LIKE 'United States%'; -- we realize that the ending '.' period is not  general term so it should be converted

UPDATE layoffs_staging2
SET country = 'United States'
Where country LIKE 'United States%'; -- we now use the general term and not any other as we updated the coulumn

-- Fixing The Date data type

SELECT `date`,
str_to_date(`date`,'%m/%d/%Y') 
from layoffs_staging2;   --    checking if the date format matches as we change the format (not data type)


update layoffs_staging2
set `date` = str_to_date(`date`,'%m/%d/%Y'); -- applying the changes

-- now we change the data type
ALTER TABLE layoffs_staging2
modify column `date` DATE; -- DATATYPE CHANGED

-- 3. Handling NULL and blank fields



select *
from layoffs_staging2
where industry is null
OR industry = ''; -- there exist blank and null in industry



update layoffs_staging2
set industry = null
where industry = ''; -- changing blanks to nulls



select t1.industry,t2.industry
from layoffs_staging2 as t1
JOIN layoffs_staging2 as t2
	on t1.company = t2.company
WHERE (t1.industry is null OR t1.industry = '')       
AND t2.industry is not null;              -- gives list with same company same location but with blank industry field or null
										-- joined with table fields where industry is mentioned somewhere

update layoffs_staging2 as t1
JOIN layoffs_staging2 as t2
	on t1.company = t2.company
SET t1.industry = t2.industry
where t1.industry is null        
AND t2.industry is not null;			 -- filled the nulls (Bally's internactive has no other entries to change industry)



select *
from layoffs_staging2						-- pretty useless info to us as these has no scope to be in this table
where total_laid_off IS NULL				-- no % layoff data no total layoff data so no crucial data means there is 
and percentage_laid_off IS NULL; 			-- no meaning for them to be in table (for EDA) we dont know if they even had layoffs (deleteing these rows as no impact on EDA )

								 
delete
from layoffs_staging2
where total_laid_off IS NULL
and percentage_laid_off IS NULL; -- deleted the unreliable data (not recommended)



-- 4. removing the ROW_NUM column we inserted

ALTER TABLE layoffs_staging2
DROP column row_num;










