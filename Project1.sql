
SELECT * 
FROM CovidDeaths

--Select Data that we are going to be using
SELECT location, date, total_cases, new_cases, total_deaths, population
FROM CovidDeaths
ORDER BY 1, 2

--Looking at Total Cases vs Total Deaths
--Shows likelihood of dying if you contract covid in your country
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM CovidDeaths
WHERE location like '%states%'
ORDER BY 1, 2



--Looking at Total Cases vs Population
--Shows what percentage of population who got covid
SELECT location, date, population, total_cases, (total_cases/population)*100 AS PopulationWithCovidPercent
FROM CovidDeaths
WHERE location like '%states%'
ORDER BY 1, 2


--Looking at countries with Highest Infection Rate compared to Population
SELECT location, population, MAX(total_cases) AS HighestInfectionCount, MAX((total_cases/population)*100) AS HighestPopulationWithCovidPercent
FROM CovidDeaths
--WHERE location like '%states%'
GROUP BY location, population
ORDER BY 1


--Showing Countries with Highest Death Count Per Population
--Notice that the 'total_deaths' is an nvarchar(255) when looking over at the table column. We need it to be an integer
SELECT location, population, MAX(cast(total_deaths as int)) AS HighestCovidDeathCount, MAX((cast(total_deaths as int)/population)*100) AS HighestCovidDeathPercent
FROM CovidDeaths
WHERE continent is NOT NULL
GROUP BY location, population
ORDER BY 3 desc

select *
from CovidDeaths
where continent is null



--Let's break things down by continent
SELECT continent, MAX(cast(total_deaths as int)) AS HighestCovidDeathCount, MAX((cast(total_deaths as int)/population)*100) AS HighestCovidDeathPercent
FROM CovidDeaths
WHERE continent is NOT NULL
GROUP BY continent
ORDER BY 1, 2

--Showing the continents with the highest death count
--gives the maximum total death and death rate. When grouping by location and doing the WHERE command and having the continent column be NULL, you are finding the maximum death count for the continent
--unlike with the above query, which is returning the maximum of the highest country on the corresponding continent.
SELECT location, MAX(cast(total_deaths as int)) AS HighestCovidDeathCount, MAX((cast(total_deaths as int)/population)*100) AS HighestCovidDeathPercent
FROM CovidDeaths
WHERE continent is NULL
GROUP BY location
ORDER BY 2 desc



--Global (Worldwide) numbers
SELECT date, SUM(new_cases) AS TotalCases, SUM(cast(new_deaths as int)) AS TotalDeaths, SUM(cast(new_deaths as int))/SUM(new_cases)*100 AS DeathPercentage
FROM CovidDeaths
--WHERE location like '%states%'
WHERE continent is NOT NULL
GROUP BY date
ORDER BY 1, 2


--Joining CovidDeaths and CovidVaccinations tables
--Looking at Total Population vs Vaccinations
--*CONVERT is similar to CAST. The format is shown here.
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) AS RunningTotalofNewVaccinations
FROM CovidDeaths as dea
INNER JOIN CovidVaccinations as vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is NOT NULL 
ORDER BY 2, 3

--Using CTE to get the desired result that would come about this expression "(RunningTotalofNewVaccinations/population)*100" in the above query
WITH PopvsVac (Continent, Location, Date, Population, NewVaccinations, RunningTotalofNewVaccinations)
AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) AS RunningTotalofNewVaccinations
FROM CovidDeaths as dea
INNER JOIN CovidVaccinations as vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is NOT NULL
--ORDER BY 2, 3
)

Select Continent, Location, Max((RunningTotalofNewVaccinations/Population)*100) AS Percent_of_Population_With_New_Vaccinations
FROM PopvsVac
group by Continent, Location
order by 1, 2


--Temp Table

--add the DROP Table if exists if you plan on making any alterations so that you don't have to go delete the temp table if needing to edit it
--that way it's already built in and easy to maintain
DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
RollingTotalofNewVaccinations numeric
)

Insert into #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) AS RunningTotalofNewVaccinations
FROM CovidDeaths as dea
INNER JOIN CovidVaccinations as vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is NOT NULL
--ORDER BY 2, 3

SELECT *
FROM #PercentPopulationVaccinated



--Creating View to store data for later visualizations

Create View PercentPopulationVaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) AS RunningTotalofNewVaccinations
FROM CovidDeaths as dea
INNER JOIN CovidVaccinations as vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is NOT NULL
--ORDER BY 2, 3

SELECT *
FROM PercentPopulationVaccinated


Create View Global_NewCases_NewDeaths_DeathPercentage
AS
SELECT date, SUM(new_cases) AS TotalCases, SUM(cast(new_deaths as int)) AS TotalDeaths, SUM(cast(new_deaths as int))/SUM(new_cases)*100 AS DeathPercentage
FROM CovidDeaths
--WHERE location like '%states%'
WHERE continent is NOT NULL
GROUP BY date
--ORDER BY 1, 2

SELECT *
FROM Global_NewCases_NewDeaths_DeathPercentage