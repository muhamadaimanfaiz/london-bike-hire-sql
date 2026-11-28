-- 00_build_journeys_table.sql
-- Source: TfL Santander Cycles journey extract, 17-31 May 2026
-- (444JourneyDataExtract17May2026-31May2026.csv), imported into DB Browser for SQLite
-- with File > Import > Table from CSV file as the table raw_journeys.

-- Keep only the columns I need, give them short names, and convert duration from ms to seconds.
DROP TABLE IF EXISTS journeys;
CREATE TABLE journeys AS
SELECT "Number"        AS rental_id,
       "Start date"    AS start_time,
       "End date"      AS end_time,
       "Start station" AS start_station,
       "End station"   AS end_station,
       CAST("Total duration (ms)" AS INTEGER) / 1000 AS duration_seconds
FROM raw_journeys;

-- Row count after loading (436,202)
SELECT COUNT(*) AS total_rows FROM journeys;
