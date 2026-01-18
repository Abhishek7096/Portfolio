Select*
From [Project portfolio]..CovidDeaths$
Where continent is not null
order by 3,4

--Select*
--From [Project portfolio]..CovidVaccinations$
--order by 3,4

--Select Data that we are going to be using


Select Location, date, total_cases,new_cases, total_deaths, Population
From [Project portfolio]..CovidDeaths$
order by 1,2

-- Total cases vs Total Deaths

Select Location, date, total_cases, total_deaths, Population, (total_deaths/total_cases)*100 as DeathPercentage
From [Project portfolio]..CovidDeaths$
Where location like '%India%'
order by 1,2



-- Looking at Total cases vs population

Select Location, date, total_cases, Population, (total_cases/population)*100 as DeathPercentage
From [Project portfolio]..CovidDeaths$
Where location like '%India%'
order by 1,2


-- Looking ata countires with highest Infection rate to population

Select Location, Population, MAX(total_cases) as HighestInfectionCount, Max((total_cases/population))*100 as PercentPopulationInfected
From [Project portfolio]..CovidDeaths$
--Where location like '%India%'
Group by location, population
order by PercentPopulationInfected desc


--Showing the countries with Highest Death Count per Population

Select Location, Max(cast(Total_deaths as int)) as TotalDeathCount
From [Project portfolio]..CovidDeaths$
--Where Location like '%india%'
where continent is not null
Group by Location, Population
order by TotalDeathCount desc

--Breaking data by Continent

Select continent, Max(cast(Total_deaths as int)) as TotalDeathCount
From [Project portfolio]..CovidDeaths$
--Where Location like '%india%'
where continent is not null
Group by continent
order by TotalDeathCount desc


--Continents with the highest Death Count 

Select continent, Max(cast(Total_deaths as int)) as TotalDeathCount
From [Project portfolio]..CovidDeaths$
--Where Location like '%india%'
where continent is not null
Group by continent
order by TotalDeathCount desc

--Global Numbers

Select Sum(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int))/SUM(New_cases)*100 as DeathPercentage
from [Project portfolio]..CovidDeaths$
--Where location like '%india%'
Where continent is not null
--Group by date
order by 1,2



--Looking at Total Population vs Vaccination

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(bigint,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,
  dea.Date) as RollingPeopleVaccinated
From [Project portfolio]..CovidDeaths$ dea
Join [Project portfolio]..CovidVaccinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order 2,3


--Using CTE

With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(bigint,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
-- (RollingPeopleVaccinated/Population)*100
From [Project portfolio]..CovidDeaths$ dea
Join [Project portfolio]..CovidVaccinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
)

Select *, (RollingPeopleVaccinated/Population)*100 as PercentPopulationVaccinated
From PopvsVac


--Temp Table

DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(bigint,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,
  dea.Date) as RollingPeopleVaccinated
From [Project portfolio]..CovidDeaths$ dea
Join [Project portfolio]..CovidVaccinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order 2,3

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated


--Creating View tp store data for later visualizations

USE [Project portfolio];
GO
DROP view if exists PercentPopulationVaccinated;
GO
Create View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(bigint,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,
  dea.Date) as RollingPeopleVaccinated
From [Project portfolio]..CovidDeaths$ dea
Join [Project portfolio]..CovidVaccinations$ vac
	ON dea.location = vac.location
	AND dea.date = vac.date
where dea.continent is not null;
GO
--order by 2,3


Select*
from PercentPopulationVaccinated