-- 03_top_stations_and_routes.sql
-- Which stations and routes are busiest?

-- Top ten start stations, ranked
SELECT start_station,
       COUNT(*) AS departures,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS popularity_rank
FROM clean_journeys
GROUP BY start_station
ORDER BY popularity_rank
LIMIT 10;

-- Top ten routes (start station -> end station)
SELECT start_station, end_station, COUNT(*) AS journeys
FROM clean_journeys
GROUP BY start_station, end_station
ORDER BY journeys DESC
LIMIT 10;

-- Stations with the most round trips (journey ends where it started)
SELECT start_station, COUNT(*) AS round_trips
FROM clean_journeys
WHERE start_station = end_station
GROUP BY start_station
ORDER BY round_trips DESC
LIMIT 10;
