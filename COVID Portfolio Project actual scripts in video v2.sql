--select * 
--from PortfolioProject..CovidDeaths
--order by 3,4

--select * 
--from PortfolioProject..CovidVaccinations
--order by 3,4

-- Select Data that we are going to be using

--select country, date, total_cases, total_deaths, population  
--from PortfolioProject..CovidDeaths
--order by 1,2

-- Looking at Total Cases vs Total Deaths
-- Shows likelihood of dying if you contract covid in your country

select country, date, total_cases, total_deaths, concat(round((total_deaths/total_cases)*100,2),'%') as DeathPercentage  
from PortfolioProject..CovidDeaths
where total_deaths != 0 and total_cases != 0 and country like '%states%'
order by total_cases desc

-- Looking at Total Cases vs Population
-- Shows what percentage of population got Covid

select country, date, Population, total_cases, concat(round((total_cases/Population)*100,2),'%') as DeathPercentage  
from PortfolioProject..CovidDeaths
where total_deaths != 0 and total_cases != 0 and country like '%states%'
order by 1,2

-- Looking at Countries with Highest Infection Rate compared to Population

select country, Population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/Population))*100 as PercentPopulationInfected  
from PortfolioProject..CovidDeaths
-- where total_cases != 0 and country like '%states%'
group by country, Population
order by PercentPopulationInfected desc

-- Showing Countries with Highest Death Count per Population

select country, MAX(cast(Total_deaths as int)) as TotalDeathCount  
from PortfolioProject..CovidDeaths
-- where total_cases != 0 and country like '%states%'
Where continent is not null
group by country
order by TotalDeathCount desc

-- Let's Break Things Down By Continent

select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount  
from PortfolioProject..CovidDeaths
-- where total_cases != 0 and country like '%states%'
Where continent is not null
group by continent
order by TotalDeathCount desc

-- Showing continents with the highest death count per population

select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount  
from PortfolioProject..CovidDeaths
-- where total_cases != 0 and country like '%states%'
Where continent is not null
group by continent
order by TotalDeathCount desc

-- Global Numbers

select SUM(CAST(new_deaths as int)) as total_deaths, SUM(new_cases) as total_cases, SUM(CAST(new_deaths as int))/SUM(New_Cases)*100 as DeathPercentage  
from PortfolioProject..CovidDeaths
-- where total_cases != 0 and country like '%states%'
Where (continent is not null) and (New_cases != 0)
-- group by date
order by 1,2

-- Looking at Total Population vs Vaccinations

select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations) OVER (Partition by dea.country ORDER BY dea.country, dea.date)
--, (RollingPeopleVaccinated/population)*100
from PortfolioProject..CovidDeaths as dea
Join PortfolioProject..CovidVaccinations as vac
	On dea.country = vac.country
	and dea.date = vac.date
Where dea.continent is not null
order by 2,3

-- USE CTE

With PopvsVac (Continent, Country, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations, SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.country ORDER BY dea.country, dea.date)
from PortfolioProject..CovidDeaths as dea
Join PortfolioProject..CovidVaccinations as vac
	On dea.country = vac.country
	and dea.date = vac.date
Where dea.continent is not null
--order by 2,3
)
select *, (RollingPeopleVaccinated/population)*100
from PopvsVac

-- Temp Table

DROP TABLE IF EXISTS #PercentPopulationVaccinated

Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Country nvarchar(255),
Date datetime, 
Population numeric,
New_Vaccinations float,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations, SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.country ORDER BY dea.country, dea.date)
from PortfolioProject..CovidDeaths as dea
Join PortfolioProject..CovidVaccinations as vac
	On dea.country = vac.country
	and dea.date = vac.date
Where dea.continent is not null
--order by 2,3

select *, (RollingPeopleVaccinated/population)*100
from #PercentPopulationVaccinated


-- Creating View to store data for later visualizations
DROP VIEW IF EXISTS PercentPopulationVaccinated

USE PortfolioProject
GO

Create View PercentPopulationVaccinated as 
select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations, SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.country ORDER BY dea.country, dea.date)
as RollingPeopleVaccinated
from PortfolioProject..CovidDeaths as dea
Join PortfolioProject..CovidVaccinations as vac
	On dea.country = vac.country
	and dea.date = vac.date
Where dea.continent is not null
--order by 2,3
GO

select *
from PercentPopulationVaccinated