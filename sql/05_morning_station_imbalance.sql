-- 05_morning_station_imbalance.sql
-- Which stations lose bikes in the morning rush, and where do the bikes end up?
-- Working days only (Mon-Fri, excluding the 25 May bank holiday), journeys starting 07:00-09:59.
-- net_outflow = departures - arrivals. Positive = the station is emptying. 9 working days in the data.
-- Limitation: arrivals are also filtered on START time, so a bike leaving at 09:55 counts as a morning arrival.

-- Stations that empty in the morning
WITH working AS (
    SELECT * FROM clean_journeys
    WHERE strftime('%w', start_ts) NOT IN ('0', '6')
      AND date(start_ts) <> '2026-05-25'
      AND CAST(strftime('%H', start_ts) AS INTEGER) BETWEEN 7 AND 9
),
dep AS (SELECT start_station AS station, COUNT(*) AS departures FROM working GROUP BY start_station),
arr AS (SELECT end_station   AS station, COUNT(*) AS arrivals   FROM working GROUP BY end_station)
SELECT dep.station,
       dep.departures,
       COALESCE(arr.arrivals, 0) AS arrivals,
       dep.departures - COALESCE(arr.arrivals, 0) AS net_outflow,
       ROUND((dep.departures - COALESCE(arr.arrivals, 0)) / 9.0, 0) AS net_outflow_per_day
FROM dep
LEFT JOIN arr ON dep.station = arr.station
ORDER BY net_outflow DESC
LIMIT 10;

-- Stations that fill up in the morning (docks need emptying)
WITH working AS (
    SELECT * FROM clean_journeys
    WHERE strftime('%w', start_ts) NOT IN ('0', '6')
      AND date(start_ts) <> '2026-05-25'
      AND CAST(strftime('%H', start_ts) AS INTEGER) BETWEEN 7 AND 9
),
dep AS (SELECT start_station AS station, COUNT(*) AS departures FROM working GROUP BY start_station),
arr AS (SELECT end_station   AS station, COUNT(*) AS arrivals   FROM working GROUP BY end_station)
SELECT arr.station,
       COALESCE(dep.departures, 0) AS departures,
       arr.arrivals,
       COALESCE(dep.departures, 0) - arr.arrivals AS net_outflow,
       ROUND((COALESCE(dep.departures, 0) - arr.arrivals) / 9.0, 0) AS net_outflow_per_day
FROM arr
LEFT JOIN dep ON dep.station = arr.station
ORDER BY net_outflow ASC
LIMIT 10;

-- How concentrated is the problem? Share of all morning net outflow coming from the three Waterloo stations
WITH working AS (
    SELECT * FROM clean_journeys
    WHERE strftime('%w', start_ts) NOT IN ('0', '6')
      AND date(start_ts) <> '2026-05-25'
      AND CAST(strftime('%H', start_ts) AS INTEGER) BETWEEN 7 AND 9
),
dep AS (SELECT start_station AS station, COUNT(*) AS departures FROM working GROUP BY start_station),
arr AS (SELECT end_station   AS station, COUNT(*) AS arrivals   FROM working GROUP BY end_station),
net AS (
    SELECT dep.station, dep.departures - COALESCE(arr.arrivals, 0) AS net_outflow
    FROM dep LEFT JOIN arr ON dep.station = arr.station
)
SELECT COUNT(*) AS emptying_stations,
       SUM(net_outflow) AS total_net_outflow,
       SUM(CASE WHEN station LIKE 'Waterloo Station%' THEN net_outflow ELSE 0 END) AS waterloo_net_outflow,
       ROUND(100.0 * SUM(CASE WHEN station LIKE 'Waterloo Station%' THEN net_outflow ELSE 0 END) / SUM(net_outflow), 1) AS waterloo_pct
FROM net
WHERE net_outflow > 0;

-- Evening check (16:00-19:59 on working days): does the flow reverse?
WITH working AS (
    SELECT * FROM clean_journeys
    WHERE strftime('%w', start_ts) NOT IN ('0', '6')
      AND date(start_ts) <> '2026-05-25'
      AND CAST(strftime('%H', start_ts) AS INTEGER) BETWEEN 16 AND 19
),
dep AS (SELECT start_station AS station, COUNT(*) AS departures FROM working GROUP BY start_station),
arr AS (SELECT end_station   AS station, COUNT(*) AS arrivals   FROM working GROUP BY end_station)
SELECT dep.station,
       dep.departures,
       COALESCE(arr.arrivals, 0) AS arrivals,
       dep.departures - COALESCE(arr.arrivals, 0) AS net_outflow
FROM dep
LEFT JOIN arr ON dep.station = arr.station
ORDER BY net_outflow DESC
LIMIT 10;
