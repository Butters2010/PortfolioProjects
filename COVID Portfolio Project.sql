Select *
From PortfolioProject2..CovidDeaths
order by 3,4

--Select *
--From PortfolioProject2..CovidVaccinations
--order by 3,4


-- Select Data that we are going to be using

Select Location, date, total_cases, new_cases, total_deaths, population
From PortfolioProject2..CovidDeaths
order by 1,2

-- Looking at Total Cases vs Total Deaths

Select Location, date, total_cases, total_deaths, (Total_deaths/total_cases)*100 as DeathPercentage
From PortfolioProject2..CovidDeaths
Where location like '%states%'
order by 1,2


-- Looking at Total Cases vs Population
-- Shows what percentage of population got Covid

Select Location, date, Population, total_cases, (total_cases/Population)*100 as PercentPopulationInfected
From PortfolioProject2..CovidDeaths
Where location like '%states%'
order by 1,2

-- Looking at Countries with Highest Infection Rate compared to Population

Select Location, Population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/Population))*100 as PercentPopulationInfected
From PortfolioProject2..CovidDeaths
Group by Location, Population
-- Where location like '%states%'
order by PercentPopulationInfected desc

-- Showing Countries with Highest Death Count per Population

Select Location, MAX(cast(Total_deaths as bigInt)) as TotalDeathCount
From PortfolioProject2..CovidDeaths
-- Where location like '%states%'
Where continent is not null
Group by Location
order by TotalDeathCount desc

-- LET'S BREAK THINGS DOWN BY CONTINENT


Select continent, MAX(cast(Total_deaths as bigInt)) as TotalDeathCount
From PortfolioProject2..CovidDeaths
-- Where location like '%states%'
Where continent is not null
Group by continent
order by TotalDeathCount desc


Select Location, MAX(cast(Total_deaths as bigInt)) as TotalDeathCount
From PortfolioProject2..CovidDeaths
-- Where location like '%states%'
Where continent is null
Group by Location
order by TotalDeathCount desc


-- Showing continents with the highest death count per population

Select continent, MAX(cast(Total_deaths as bigInt)) as TotalDeathCount
From PortfolioProject2..CovidDeaths
-- Where location like '%states%'
Where continent is not null
Group by continent
order by TotalDeathCount desc

-- GLOBAL NUMBERS

Select SUM(new_cases) as total_cases,SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
From PortfolioProject2..CovidDeaths
-- Where Location like '%states%'
Where continent is not null
-- Group by date
order by 1,2


-- Looking at Total Population vs Vaccinations

Select dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.Location Order by dea.Location, dea.date) as RollingPeopleVaccinated,
-- (RollingPeopleVaccinated/population)*100
From PortfolioProject2..CovidDeaths as dea
Join PortfolioProject2..CovidVaccinations as vac
	On dea.Location = vac.Location
	and dea.date = vac.date
Where dea.continent is not null
order by 2,3


-- Use CTE

With PopvsVac (continent, Location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
Select dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.Location Order by dea.Location, dea.date) as RollingPeopleVaccinated
-- (RollingPeopleVaccinated/population)*100
From PortfolioProject2..CovidDeaths as dea
Join PortfolioProject2..CovidVaccinations as vac
	On dea.Location = vac.Location
	and dea.date = vac.date
Where dea.continent is not null
-- order by 2,3
)
Select *, (RollingPeopleVaccinated/population)*100
From PopvsVac


-- Temp TABLE

DROP Table if exists #PercentPopulationVaccinated

Create Table #PercentPopulationVaccinated
(
continent nvarchar(255),
Location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.Location Order by dea.Location, dea.date) as RollingPeopleVaccinated
-- (RollingPeopleVaccinated/population)*100
From PortfolioProject2..CovidDeaths as dea
Join PortfolioProject2..CovidVaccinations as vac
	On dea.Location = vac.Location
	and dea.date = vac.date
Where dea.continent is not null
-- order by 2,3

Select *, (RollingPeopleVaccinated/population)*100
From #PercentPopulationVaccinated


-- Creating View to store data for later visualizations.

USE PortfolioProject2
GO
Create View PercentPopulationVaccinated2 as 
Select dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.Location Order by dea.Location, dea.date) as RollingPeopleVaccinated
-- (RollingPeopleVaccinated/population)*100
From PortfolioProject2..CovidDeaths as dea
Join PortfolioProject2..CovidVaccinations as vac
	On dea.Location = vac.Location
	and dea.date = vac.date
Where dea.continent is not null
-- order by 2,3
GO
-- How to verify if it actually exists (Create View)

SELECT * 
FROM sys.views 
WHERE name = 'PercentPopulationVaccinated2'

-- Check the Current Database via T-SQL

SELECT DB_NAME() AS [Current Database]