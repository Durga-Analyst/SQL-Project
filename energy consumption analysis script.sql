CREATE DATABASE ENERGYDB2; 
USE ENERGYDB2;
-- 1. country table 
CREATE TABLE country ( 
   CID VARCHAR(10) PRIMARY KEY, 
   Country VARCHAR(100) UNIQUE );
SELECT * FROM COUNTRY;

-- 2. emission_3 table 
CREATE TABLE emission_3 ( 
   country VARCHAR(100),
   energy_type VARCHAR(50), 
   year INT, 
   emission INT, 
   per_capita_emission DOUBLE, 
   FOREIGN KEY (country) REFERENCES country(Country) );
SELECT * FROM EMISSION_3;

-- 3. population table 
CREATE TABLE population ( 
    countries VARCHAR(100),
    year INT, Value DOUBLE, 
    FOREIGN KEY (countries) REFERENCES country(Country) );
SELECT * FROM POPULATION;


-- 4. production table 
CREATE TABLE production (
   country VARCHAR(100), 
   energy VARCHAR(50), 
   year INT, 
   production INT, 
   FOREIGN KEY (country) REFERENCES country(Country) );
SELECT * FROM PRODUCTION;


-- 5. gdp_3 table 
CREATE TABLE gdp_3 (
   Country VARCHAR(100), 
   year INT, Value DOUBLE, 
   FOREIGN KEY (Country) REFERENCES country(Country) );
SELECT * FROM GDP_3;


-- 6. consumption table 
CREATE TABLE consumption (
    country VARCHAR(100), 
    energy VARCHAR(50), 
	year INT,
    consumption INT, 
    FOREIGN KEY (country) REFERENCES country(Country) );
SELECT * FROM CONSUMPTION;

-- What is the total emission per country for the most recent year available?
select country, year, Sum(emission) as sum_emission from emission_3
where year = (SELECT MAX(year) FROM emission_3)
group by country, year ;

-- What are the top 5 countries by GDP in the most recent year?
select country, year,Value from gdp_3
where year = (SELECT MAX(year) FROM gdp_3)
order by value desc
limit 5 ;

-- Compare energy production and consumption by country and year.
select * from consumption;
select * from production;
select p.country, p.year, p.production,c.consumption from production as p
inner join consumption as c
 on p.country = c.country
 and p.year = c.year ;

-- Which energy types contribute most to emissions across all countries?
select energy_type, sum(emission) as total_emission from emission_3
group by energy_type
ORDER BY total_emission DESC;

-- Trend Analysis Over Time 
-- How have global emissions changed year over year?
select energy_type,year, sum(emission) as total_emission from emission_3
group by year,energy_type
ORDER BY total_emission DESC;

-- What is the trend in GDP for each country over the given years?
select * from gdp_3;
select country, year, sum(Value) as total_gdp from gdp_3
group by country, year
order by country, year;

-- How has population growth affected total emissions in each country?
select * from population;
select * from emission_3;
SELECT e.country,e.year,SUM(e.emission) AS total_emission,SUM(p.value) AS total_population 
FROM emission_3 AS e
INNER JOIN population AS p
    ON e.country = p.countries 
    AND e.year = p.year
GROUP BY e.country, e.year
ORDER BY e.country, e.year;
-- Total_emission is directly proportional to Population growth in each country.

-- Has energy consumption increased or decreased over the years for major economies?
select * from consumption;
select * from gdp_3;
select c.country,c.year,sum(c.consumption) as total_consumption,g.Value as gdp from consumption as c
inner join gdp_3 as g
on c.country = g.country 
and c.year = g.year
where  g.Value is not null
group by c.country, c.year, g.value
order by g.value desc,c.year ;
-- gdp and consumption are directly proportional to each other 

-- What is the average yearly change in emissions per capita for each country?
select * from emission_3;
SELECT country,
    ROUND(AVG(per_capita_emission_change), 8) AS avg_yearly_per_capita_change
FROM (
    SELECT country,year,per_capita_emission,
	per_capita_emission - LAG(per_capita_emission) OVER (PARTITION BY country ORDER BY year) AS per_capita_emission_change
    FROM emission_3
) AS sub
WHERE per_capita_emission_change IS NOT NULL
GROUP BY country
ORDER BY avg_yearly_per_capita_change asc;

-- Ratio & Per Capita Analysis 
-- What is the emission-to-GDP ratio for each country by year?
select * from gdp_3;
select * from emission_3;
select e.country,e.year,sum(e.emission) as total_emission,sum(g.value) as total_gdp,
round(sum(e.emission) / NULLIF(sum(g.value), 0),8) as emission_to_gdp_ratio
from emission_3 as e
inner join gdp_3 as g
on e.country = g.country
and e.year = g.year
group by e.country,e.year
order by e.country,e.year;

-- What is the energy consumption per capita for each country over the last decade?
select * from consumption;
select * from population
order by countries,year;
select c.country,c.energy,c.year, 
round(c.consumption / NULLIF(p.Value, 0), 8) as per_capita_consumption
from consumption as c
inner join population as p
on c.country = p.countries
and c.year = p.year
where c.year >= (SELECT MAX(year) FROM consumption) - 9
order by c.country,c.energy,c.year,per_capita_Consumption asc;

-- How does energy production per capita vary across countries?
select pr.country,pr.energy,pr.year,
round(pr.production / NULLIF(p.value, 0),8) as per_capita_production
from production as pr
inner join population as p
on pr.country = p.countries
and pr.year = p.year
order by pr.country,pr.energy,pr.year,per_capita_production asc;

-- Which countries have the highest energy consumption relative to GDP?
SELECT c.country,c.year,SUM(c.consumption) AS total_consumption,SUM(g.Value) AS total_gdp,
    ROUND(SUM(c.consumption) / NULLIF(SUM(g.Value), 0), 8) AS consumption_to_gdp_ratio
FROM consumption AS c
INNER JOIN gdp_3 AS g
    ON c.country = g.country 
    AND c.year = g.year
GROUP BY c.country, c.year
ORDER BY consumption_to_gdp_ratio DESC;

-- What is the correlation between GDP growth and energy production growth?
select 
  (Avg(gdp_growth * prod_growth)-Avg(gdp_growth)*Avg(prod_growth))/
  (stddev_pop(gdp_growth) * stddev_pop(prod_growth)) as correlation
  from ( 
   select g.country, g.year,
   (g.value - LAG(g.value) over (partition by g.country order by g.year)) /
   NULLIF(LAG(g.value) over (partition by g.country order by g.year),0) as gdp_growth,
   (p.production - LAG(p.production) over (partition by g.country order by g.year)) /
   NULLIF(LAG(p.production) over (partition by g.country order by g.year),0) as prod_growth
   from gdp_3 as g
   inner join production as p
   on g.country = p.country
   and g.year = p.year 
   ) as growth_data
   where gdp_growth is not null and prod_growth is not null;
   -- There is a negative correlation between GDP growth and energy production growth
   
-- Global Comparisons
 -- What are the top 10 countries by population and how do their emissions compare?
 select p.countries,Sum(p.value) as total_population,sum(e.emission) as total_emission
 from Population as p
 left join emission_3 as e
 on p.countries = e.country 
 group by p.countries
 order by total_population Desc
 limit 10;

    -- What is the global share (%) of emissions by country?
    SELECT country,
    ROUND(SUM(emission), 6) AS total_emission,
    ROUND((SUM(emission) / (SELECT SUM(emission) FROM emission_3) * 100), 6) AS global_share_percent
    FROM emission_3
    GROUP BY country
    ORDER BY global_share_percent DESC;
    
    -- What is the global average GDP, emission, and population by year?
    SELECT g.year,
    ROUND(AVG(g.value), 6) AS avg_gdp,
    ROUND(AVG(e.emission), 6) AS avg_emission,
    ROUND(AVG(p.value), 6) AS avg_population
FROM gdp_3 AS g
LEFT JOIN emission_3 AS e 
    ON g.country = e.country AND g.year = e.year
LEFT JOIN population AS p 
    ON g.country = p.countries AND g.year = p.year
GROUP BY g.year
ORDER BY g.year;
    


