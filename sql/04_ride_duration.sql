-- 04_ride_duration.sql
-- Do weekend journeys last longer than weekday ones?

-- Average duration and round-trip share by day type
SELECT CASE WHEN strftime('%w', start_ts) IN ('0', '6') THEN 'Weekend' ELSE 'Weekday' END AS day_type,
       COUNT(*) AS journeys,
       ROUND(AVG(duration_seconds) / 60.0, 1) AS avg_minutes,
       ROUND(100.0 * SUM(CASE WHEN start_station = end_station THEN 1 ELSE 0 END) / COUNT(*), 1) AS round_trip_pct
FROM clean_journeys
GROUP BY day_type;

-- Long rides pull the average up, so check the 25th percentile, median and 75th percentile too
WITH ranked AS (
    SELECT CASE WHEN strftime('%w', start_ts) IN ('0', '6') THEN 'Weekend' ELSE 'Weekday' END AS day_type,
           duration_seconds,
           ROW_NUMBER() OVER (PARTITION BY CASE WHEN strftime('%w', start_ts) IN ('0', '6') THEN 1 ELSE 0 END
                              ORDER BY duration_seconds) AS rn,
           COUNT(*) OVER (PARTITION BY CASE WHEN strftime('%w', start_ts) IN ('0', '6') THEN 1 ELSE 0 END) AS n
    FROM clean_journeys
)
SELECT day_type,
       ROUND(MAX(CASE WHEN rn = CAST(n * 0.25 AS INTEGER) THEN duration_seconds END) / 60.0, 1) AS p25_minutes,
       ROUND(MAX(CASE WHEN rn = CAST(n * 0.50 AS INTEGER) THEN duration_seconds END) / 60.0, 1) AS median_minutes,
       ROUND(MAX(CASE WHEN rn = CAST(n * 0.75 AS INTEGER) THEN duration_seconds END) / 60.0, 1) AS p75_minutes
FROM ranked
GROUP BY day_type;

-- Journeys by duration band
SELECT CASE
           WHEN duration_seconds < 600  THEN '1. under 10 min'
           WHEN duration_seconds < 1800 THEN '2. 10 to 30 min'
           WHEN duration_seconds < 3600 THEN '3. 30 to 60 min'
           ELSE '4. over 60 min'
       END AS duration_band,
       COUNT(*) AS journeys
FROM clean_journeys
GROUP BY duration_band
ORDER BY duration_band;
