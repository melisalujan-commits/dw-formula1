-- ============================================================================
-- CAPA BRONZE: copia fiel de los CSV (todo texto). Solo los 7 archivos necesarios
-- ============================================================================
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'bronze')
    EXEC(N'CREATE SCHEMA bronze');
GO

DROP TABLE IF EXISTS bronze.circuits;
CREATE TABLE bronze.circuits (
    [circuitId] NVARCHAR(500) NULL,
    [circuitRef] NVARCHAR(500) NULL,
    [name] NVARCHAR(500) NULL,
    [location] NVARCHAR(500) NULL,
    [country] NVARCHAR(500) NULL,
    [lat] NVARCHAR(500) NULL,
    [lng] NVARCHAR(500) NULL,
    [alt] NVARCHAR(500) NULL,
    [url] NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS bronze.races;
CREATE TABLE bronze.races (
    [raceId] NVARCHAR(500) NULL,
    [year] NVARCHAR(500) NULL,
    [round] NVARCHAR(500) NULL,
    [circuitId] NVARCHAR(500) NULL,
    [name] NVARCHAR(500) NULL,
    [date] NVARCHAR(500) NULL,
    [time] NVARCHAR(500) NULL,
    [url] NVARCHAR(500) NULL,
    [fp1_date] NVARCHAR(500) NULL,
    [fp1_time] NVARCHAR(500) NULL,
    [fp2_date] NVARCHAR(500) NULL,
    [fp2_time] NVARCHAR(500) NULL,
    [fp3_date] NVARCHAR(500) NULL,
    [fp3_time] NVARCHAR(500) NULL,
    [quali_date] NVARCHAR(500) NULL,
    [quali_time] NVARCHAR(500) NULL,
    [sprint_date] NVARCHAR(500) NULL,
    [sprint_time] NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS bronze.drivers;
CREATE TABLE bronze.drivers (
    [driverId] NVARCHAR(500) NULL,
    [driverRef] NVARCHAR(500) NULL,
    [number] NVARCHAR(500) NULL,
    [code] NVARCHAR(500) NULL,
    [forename] NVARCHAR(500) NULL,
    [surname] NVARCHAR(500) NULL,
    [dob] NVARCHAR(500) NULL,
    [nationality] NVARCHAR(500) NULL,
    [url] NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS bronze.constructors;
CREATE TABLE bronze.constructors (
    [constructorId] NVARCHAR(500) NULL,
    [constructorRef] NVARCHAR(500) NULL,
    [name] NVARCHAR(500) NULL,
    [nationality] NVARCHAR(500) NULL,
    [url] NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS bronze.status;
CREATE TABLE bronze.status (
    [statusId] NVARCHAR(500) NULL,
    [status] NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS bronze.results;
CREATE TABLE bronze.results (
    [resultId] NVARCHAR(500) NULL,
    [raceId] NVARCHAR(500) NULL,
    [driverId] NVARCHAR(500) NULL,
    [constructorId] NVARCHAR(500) NULL,
    [number] NVARCHAR(500) NULL,
    [grid] NVARCHAR(500) NULL,
    [position] NVARCHAR(500) NULL,
    [positionText] NVARCHAR(500) NULL,
    [positionOrder] NVARCHAR(500) NULL,
    [points] NVARCHAR(500) NULL,
    [laps] NVARCHAR(500) NULL,
    [time] NVARCHAR(500) NULL,
    [milliseconds] NVARCHAR(500) NULL,
    [fastestLap] NVARCHAR(500) NULL,
    [rank] NVARCHAR(500) NULL,
    [fastestLapTime] NVARCHAR(500) NULL,
    [fastestLapSpeed] NVARCHAR(500) NULL,
    [statusId] NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS bronze.pit_stops;
CREATE TABLE bronze.pit_stops (
    [raceId] NVARCHAR(500) NULL,
    [driverId] NVARCHAR(500) NULL,
    [stop] NVARCHAR(500) NULL,
    [lap] NVARCHAR(500) NULL,
    [time] NVARCHAR(500) NULL,
    [duration] NVARCHAR(500) NULL,
    [milliseconds] NVARCHAR(500) NULL
);
GO
