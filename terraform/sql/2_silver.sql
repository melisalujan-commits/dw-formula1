-- ============================================================================
-- CAPA SILVER: datos limpios, tipados y sin duplicados
-- (silver.quarantine_results la crea 3_gold.sql, el modelo entregado por el docente)
-- ============================================================================
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'silver')
    EXEC(N'CREATE SCHEMA silver');
GO

DROP TABLE IF EXISTS silver.circuits;
CREATE TABLE silver.circuits (
    circuit_id     INT           NOT NULL PRIMARY KEY,
    circuit_ref    VARCHAR(60)   NOT NULL,
    circuit_name   VARCHAR(120)  NOT NULL,
    [location]     VARCHAR(80)   NOT NULL,
    country        VARCHAR(60)   NOT NULL,
    latitude       DECIMAL(9,6)  NULL,
    longitude      DECIMAL(9,6)  NULL,
    altitude_m     INT           NULL
);
GO

DROP TABLE IF EXISTS silver.races;
CREATE TABLE silver.races (
    race_id        INT           NOT NULL PRIMARY KEY,
    season_year    INT           NOT NULL,
    round_number   INT           NOT NULL,
    circuit_id     INT           NOT NULL,
    race_name      VARCHAR(120)  NOT NULL,
    race_date      DATE          NOT NULL,
    race_time      VARCHAR(8)    NULL
);
GO

DROP TABLE IF EXISTS silver.drivers;
CREATE TABLE silver.drivers (
    driver_id        INT          NOT NULL PRIMARY KEY,
    driver_ref       VARCHAR(60)  NOT NULL,
    permanent_number INT          NULL,
    driver_code      VARCHAR(3)   NULL,
    forename         VARCHAR(60)  NOT NULL,
    surname          VARCHAR(60)  NOT NULL,
    dob              DATE         NULL,
    nationality      VARCHAR(60)  NOT NULL
);
GO

DROP TABLE IF EXISTS silver.constructors;
CREATE TABLE silver.constructors (
    constructor_id   INT          NOT NULL PRIMARY KEY,
    constructor_ref  VARCHAR(60)  NOT NULL,
    constructor_name VARCHAR(100) NOT NULL,
    nationality      VARCHAR(60)  NOT NULL
);
GO

DROP TABLE IF EXISTS silver.status;
CREATE TABLE silver.status (
    status_id          INT         NOT NULL PRIMARY KEY,
    status_description VARCHAR(80) NOT NULL
);
GO

DROP TABLE IF EXISTS silver.results;
CREATE TABLE silver.results (
    result_id             INT           NOT NULL PRIMARY KEY,
    race_id               INT           NOT NULL,
    driver_id             INT           NOT NULL,
    constructor_id        INT           NOT NULL,
    car_number            INT           NULL,
    grid                  INT           NOT NULL,
    position              INT           NULL,
    position_text         VARCHAR(5)    NOT NULL,
    position_order        INT           NOT NULL,
    points                DECIMAL(6,2)  NOT NULL,
    laps                  INT           NOT NULL,
    race_time_ms          BIGINT        NULL,
    fastest_lap           INT           NULL,
    fastest_lap_rank      INT           NULL,
    fastest_lap_time      VARCHAR(15)   NULL,
    fastest_lap_ms        INT           NULL,
    fastest_lap_speed_kph DECIMAL(6,3)  NULL,
    status_id             INT           NOT NULL
);
GO

DROP TABLE IF EXISTS silver.pit_stops;
CREATE TABLE silver.pit_stops (
    race_id       INT          NOT NULL,
    driver_id     INT          NOT NULL,
    stop_number   INT          NOT NULL,
    lap_number    INT          NOT NULL,
    stop_time     VARCHAR(8)   NULL,
    duration_ms   INT          NOT NULL,
    duration_sec  DECIMAL(8,3) NOT NULL,
    CONSTRAINT pk_silver_pit_stops PRIMARY KEY (race_id, driver_id, stop_number)
);
GO
