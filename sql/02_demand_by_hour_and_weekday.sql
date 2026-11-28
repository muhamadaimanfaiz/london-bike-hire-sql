-- 02_demand_by_hour_and_weekday.sql
-- When is demand highest?

-- Journeys by hour of day, with each hour's share of all journeys
SELECT CAST(strftime('%H', start_ts) AS INTEGER) AS hour_of_day,
       COUNT(*) AS journeys,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_all_journeys
FROM clean_journeys
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- Journeys by day of week (raw totals)
SELECT CASE strftime('%w', start_ts)
           WHEN '0' THEN 'Sunday'    WHEN '1' THEN 'Monday'   WHEN '2' THEN 'Tuesday'
           WHEN '3' THEN 'Wednesday' WHEN '4' THEN 'Thursday' WHEN '5' THEN 'Friday'
           ELSE 'Saturday'
       END AS weekday,
       COUNT(*) AS journeys
FROM clean_journeys
GROUP BY strftime('%w', start_ts)
ORDER BY strftime('%w', start_ts);

-- The period has three Sundays but two of every other weekday, so raw totals are not comparable.
-- Average journeys per day for each weekday (fair comparison)
WITH daily AS (
    SELECT date(start_ts) AS ride_date,
           strftime('%w', start_ts) AS weekday_number,
           COUNT(*) AS journeys
    FROM clean_journeys
    GROUP BY ride_date
)
SELECT CASE weekday_number
           WHEN '0' THEN 'Sunday'    WHEN '1' THEN 'Monday'   WHEN '2' THEN 'Tuesday'
           WHEN '3' THEN 'Wednesday' WHEN '4' THEN 'Thursday' WHEN '5' THEN 'Friday'
           ELSE 'Saturday'
       END AS weekday,
       COUNT(*) AS days_in_data,
       SUM(journeys) AS total_journeys,
       ROUND(AVG(journeys)) AS avg_journeys_per_day
FROM daily
GROUP BY weekday_number
ORDER BY weekday_number;

-- Journeys per calendar date (Monday 25 May 2026 was a bank holiday)
SELECT date(start_ts) AS ride_date,
       COUNT(*) AS journeys
FROM clean_journeys
GROUP BY ride_date
ORDER BY ride_date;

-- Working days = Mon-Fri excluding 25 May. Averages per day make the two groups comparable.
-- Hourly profile: working days vs weekends and the bank holiday
WITH tagged AS (
    SELECT date(start_ts) AS ride_date,
           CAST(strftime('%H', start_ts) AS INTEGER) AS hour_of_day,
           CASE WHEN strftime('%w', start_ts) IN ('0', '6') OR date(start_ts) = '2026-05-25'
                THEN 'Weekend or holiday' ELSE 'Working day' END AS day_type
    FROM clean_journeys
)
SELECT hour_of_day,
       ROUND(1.0 * SUM(CASE WHEN day_type = 'Working day' THEN 1 ELSE 0 END)
             / (SELECT COUNT(DISTINCT ride_date) FROM tagged WHERE day_type = 'Working day'), 0) AS working_day_avg,
       ROUND(1.0 * SUM(CASE WHEN day_type = 'Weekend or holiday' THEN 1 ELSE 0 END)
             / (SELECT COUNT(DISTINCT ride_date) FROM tagged WHERE day_type = 'Weekend or holiday'), 0) AS weekend_holiday_avg
FROM tagged
GROUP BY hour_of_day
ORDER BY hour_of_day;
