-- 01_check_and_clean.sql
-- Data quality checks, then a clean view that every later query uses.

-- First look at the data
SELECT * FROM journeys LIMIT 10;

-- Missing values in the key columns
SELECT
    SUM(CASE WHEN start_time IS NULL OR start_time = '' THEN 1 ELSE 0 END)       AS missing_start_time,
    SUM(CASE WHEN start_station IS NULL OR start_station = '' THEN 1 ELSE 0 END) AS missing_start_station,
    SUM(CASE WHEN end_station IS NULL OR end_station = '' THEN 1 ELSE 0 END)     AS missing_end_station,
    SUM(CASE WHEN duration_seconds IS NULL THEN 1 ELSE 0 END)                    AS missing_duration
FROM journeys;

-- Duplicate rental IDs
SELECT rental_id, COUNT(*) AS times_seen
FROM journeys
GROUP BY rental_id
HAVING COUNT(*) > 1
ORDER BY times_seen DESC
LIMIT 10;

-- Standardise the start time as yyyy-mm-dd hh:mm so it can be sorted and grouped.
-- This extract is already in that format; older TfL extracts use dd/mm/yyyy hh:mm.
-- (Run the ALTER TABLE once only.)
ALTER TABLE journeys ADD COLUMN start_ts TEXT;

UPDATE journeys
SET start_ts = CASE
    WHEN substr(start_time, 5, 1) = '-'
        THEN substr(start_time, 1, 16)
    ELSE substr(start_time, 7, 4) || '-' || substr(start_time, 4, 2) || '-' ||
         substr(start_time, 1, 2) || ' ' || substr(start_time, 12, 5)
END;

-- Date range covered
SELECT MIN(start_ts) AS first_start, MAX(start_ts) AS last_start,
       SUM(CASE WHEN start_ts < '2026-05-17' OR start_ts >= '2026-06-01' THEN 1 ELSE 0 END) AS outside_range
FROM journeys;

-- Unrealistic durations: under 1 minute (false starts / re-docks) or over 24 hours (lost or faulty bikes)
SELECT
    SUM(CASE WHEN duration_seconds < 60 THEN 1 ELSE 0 END)    AS under_1_min,
    SUM(CASE WHEN duration_seconds > 86400 THEN 1 ELSE 0 END) AS over_24_hours,
    MIN(duration_seconds) AS shortest_seconds,
    MAX(duration_seconds) AS longest_seconds
FROM journeys;

-- Clean view: one row per rental, both stations present, 1 minute to 24 hours, inside 17-31 May.
DROP VIEW IF EXISTS clean_journeys;
CREATE VIEW clean_journeys AS
SELECT rental_id, start_ts, start_station, end_station, duration_seconds
FROM journeys
WHERE rowid IN (SELECT MIN(rowid) FROM journeys GROUP BY rental_id)
  AND start_station IS NOT NULL AND start_station <> ''
  AND end_station   IS NOT NULL AND end_station   <> ''
  AND duration_seconds BETWEEN 60 AND 86400
  AND start_ts >= '2026-05-17' AND start_ts < '2026-06-01';

-- Rows before and after cleaning
SELECT (SELECT COUNT(*) FROM journeys)       AS rows_before,
       (SELECT COUNT(*) FROM clean_journeys) AS rows_after;
