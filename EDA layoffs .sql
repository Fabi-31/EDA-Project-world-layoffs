-- Exploratory Data Analysis 

SELECT *
FROM layoffs_staging_off; 


SELECT Max(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging_off;
-- the maximum number of laid off in the same company is 12000 in one go, it's also 100% of the staff it means that the company went bankrupt 

SELECT *
FROM layoffs_staging_off
WHERE percentage_laid_off= 1
ORDER BY funds_raised_millions DESC;
-- we saw all the companies that went bankrupt and had to lay off all their staff / It is between 12/2022 to 03/2023. (It may be link to the COVID ?) 
-- One company stands out "Britishvolt" fund raised millions = 2400 (2.4 Billions); It is a lot and also a bit contradictory because the company laid off all its staff! 
-- We can focus a bit more on it later;

SHOW TABLES; 

SET sql_mode=(SELECT REPLACE(@@sql_mode,'ONLY_FULL_GROUP_BY',''));



SELECT company, SUM(total_laid_off) AS total
FROM layoffs_staging_off
GROUP BY company;

SELECT company, SUM(total_laid_off) 
FROM layoffs_staging_off
GROUP BY company
ORDER BY 2 DESC;
-- there is a lot of big companies like GOOGLE that laid off many employees




SELECT MIN(`date`), Max(`date`)
FROM layoffs_staging_off; 
-- From 12/2022 to 03/2023, we can see a lot of big companies  maybe because of the aftermath of the COVID
 
SELECT industry, SUM(total_laid_off) 
FROM layoffs_staging_off
GROUP BY company
ORDER BY 2 DESC;
-- Consumer industry has been affected really hard 

SELECT *
FROM layoffs_staging_off;

 SELECT country, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging_off
GROUP BY country
ORDER BY total_laid_off DESC;
-- USA is the country with the most layoff with 94985 total laid off; 2nd is Sweden 9100 3rd is India 7650

SELECT *
FROM layoffs_staging_off; 

SELECT 
  YEAR(`date`) AS year, 
  SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging_off
GROUP BY YEAR(`date`)
ORDER BY year;
-- 2023 is the year with the most layoff with 125677 with only 3 months of data; 2022 was 8633 layoff... 

SELECT stage, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging_off
GROUP BY stage
ORDER BY 2 DESC;
-- the stage of the company at the moment of layoffs: most of them come from  Post IPO


SELECT company, AVG(percentage_laid_off) AS percentage_laid_off
FROM layoffs_staging_off
GROUP BY company
ORDER BY 2 DESC;


-- progression of layoffs 



-- based on the month 

SELECT 
  SUBSTRING(`date`, 6, 2) AS `month`, 
  SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging_off
GROUP BY SUBSTRING(`date`, 6, 2)
ORDER BY `month`;

SELECT  
  SUBSTRING(`date`, 1, 7) AS `month`,  
  SUM(total_laid_off) AS total_laid_off  
FROM layoffs_staging_off  
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL  
GROUP BY `month`  
ORDER BY 1 ASC;
-- the layoffs where made from december to march. Which is odd since the data contains 2 year of layoffs worldwide
-- For 2022 it is the data of only december that we have, it means that there was 8633 in one month 
-- For 2023 te data is from January to march. January = 84714 layoffs 




WITH Rolling_Total AS (
  SELECT 
    SUBSTRING(`date`, 1, 7) AS `month`, SUM(total_laid_off) AS total_off
  FROM layoffs_staging
  WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
  GROUP BY `month`
  ORDER BY 1 ASC
)
SELECT `month`, total_off
,SUM(total_off) OVER (ORDER BY `month`) AS rolling_total
FROM Rolling_Total;



SELECT `date`, COUNT(*) 
FROM layoffs_staging
GROUP BY `date`
ORDER BY `date`;
-- the date are not in a good format for Mysql, I will change the format to be able to use the formula 



SELECT 
  STR_TO_DATE(`date`, '%m/%d/%Y') AS proper_date, 
  COUNT(*) 
FROM layoffs_staging
GROUP BY proper_date
ORDER BY proper_date;

SELECT 
  DATE_FORMAT(STR_TO_DATE(`date`, '%m/%d/%Y'), '%Y-%m') AS month,
  SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
WHERE `date` IS NOT NULL
GROUP BY month
ORDER BY month;

-- the total laid off per month december 2022 to march 2023 : it is different form whta we saw earlier

WITH monthly_totals AS (
  SELECT 
    DATE_FORMAT(STR_TO_DATE(`date`, '%m/%d/%Y'), '%Y-%m') AS month,
    SUM(total_laid_off) AS total_laid_off
  FROM layoffs_staging
  WHERE `date` IS NOT NULL
  GROUP BY month
)
SELECT 
  month,
  total_laid_off,
  SUM(total_laid_off) OVER (ORDER BY month) AS rolling_total
FROM monthly_totals;

-- Rolling total is the cumul of the total by month; 1074480 people lost their job, which is a lot


SELECT company, SUM(total_laid_off) 
FROM layoffs_staging_off
GROUP BY company
ORDER BY 2 DESC;
-- the total of layoff per company 

SELECT company,YEAR(`date`),  SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging_off
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;




WITH Company_Year (company, years, total_laid_off) AS 
(
SELECT company,YEAR(`date`), SUM(total_laid_off) 
FROM layoffs_staging_off
GROUP BY company, YEAR(`date`)
), Company_Year_Rank AS 
(SELECT *, 
DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking 
FROM Company_Year
WHERE years IS NOT NULL 
)
SELECT *
FROM Company_Year_Rank
WHERE Ranking <= 5
;
-- 2023 was the year with the most layoff, the big comapnies laidoff many employees. The total laid off are ranked in a top 5.





