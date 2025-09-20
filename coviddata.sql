SELECT *
FROM coviddeaths
;


-- Total number of cases vs Total number of deaths

-- This query shows the likelihood of dying when contracting COVID-19 in the United Kingdom 

SELECT location, date_recorded, total_cases, total_deaths, (total_deaths/total_cases)*100 as death_percentage
FROM coviddeaths
WHERE location = 'United Kingdom'
ORDER BY 3
;


-- Total Cases vs Population 

-- Shows what percentage of the population got infected with COVID-19 in the United Kingdom

SELECT location, date_recorded, total_cases, population, (total_cases/population)*100 as infected_percentage
FROM coviddeaths
WHERE location = 'United Kingdom'
ORDER BY 3
;

-- Which country had the highest infection rate in relation to its population

SELECT location, population, MAX(total_cases) as PeakInfectionCount, MAX((total_cases/population)*100) as peak_infection_percentage
FROM coviddeaths
GROUP BY location, population
ORDER BY 4 desc
;

-- Countries with the highest death count

SELECT Location, MAX(CAST(total_deaths AS UNSIGNED)) as total_death_count
FROM coviddeaths
WHERE continent != ''
GROUP BY Location
ORDER BY total_death_count desc
;

-- Continents with the highest death count

SELECT location, MAX(CAST(total_deaths AS UNSIGNED)) as total_death_count
FROM coviddeaths
WHERE continent = ''
GROUP BY location
ORDER BY total_death_count desc
;


-- GLOBAL NUMBERS

SELECT SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, 
SUM(new_deaths)/SUM(new_cases)*100 as death_percentage
FROM coviddeaths
WHERE continent != ''
;

-- Total Population vs Vaccinations

SELECT dea.continent, dea.location, dea.date_recorded, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (Partition by dea.location Order by dea.location, dea.date_recorded) as RollingPeopleVaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
	ON dea.location = vac.location
    AND dea.date_recorded = vac.date_recorded
WHERE dea.continent != ''
;

-- Using a CTE to calculate the percentage of the population which has recieved at least one vaccination using the new RollingPeopleVaccinated 
-- column created in the previous query

WITH Population_vs_Vaccines (continent, location, date_recorded, population, new_vaccinations, RollingPeopleVaccinated)
AS
(
SELECT dea.continent, dea.location, dea.date_recorded, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (Partition by dea.location Order by dea.location, dea.date_recorded) as RollingPeopleVaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
	ON dea.location = vac.location
    AND dea.date_recorded = vac.date_recorded
WHERE dea.continent != ''
)
SELECT *, (RollingPeopleVaccinated/population)*100 AS percent_vaccinated
FROM Population_vs_Vaccines
ORDER BY 7 desc
;

-- Using nested CTE's I have also calculated the percentage of each locations population that had at least
-- one vaccination.


WITH max_percent_vaccinated AS 
(
WITH max_vaccinated_per_location (continent, location, population, new_vaccinations, RollingPeopleVaccinated)
AS
(
SELECT dea.continent, dea.location, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (Partition by dea.location Order by dea.location) as RollingPeopleVaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
	ON dea.location = vac.location
    AND dea.date_recorded = vac.date_recorded
WHERE dea.continent != ''
)
SELECT location, population, MAX(RollingPeopleVaccinated) AS max_vaccinated
FROM max_vaccinated_per_location
GROUP BY location, population
)
SELECT location, population, max_vaccinated, (max_vaccinated/population)*100 AS max_percent_vaccinated
FROM max_percent_vaccinated
ORDER BY 4 desc
;

