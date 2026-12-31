-- Query 1: 2.037 s
SELECT vessel_name, count(*) ct
FROM ais.parquet
GROUP BY vessel_name ORDER BY ct DESC LIMIT 10;

-- Query 2: 13.875 s
CREATE TABLE traffic AS
FROM ais.parquet
JOIN ports.parquet
  ON latitude BETWEEN lat_min AND lat_max
 AND longitude BETWEEN lon_min AND lon_max
SELECT port, base_date_time::date AS day, count(DISTINCT mmsi) AS ships
WHERE sog > 3 and length > 100
GROUP BY ALL;

-- Query 3: 0.032 s
FROM traffic
SELECT port, day, lag(ships) over (PARTITION BY port ORDER BY day) AS prev
qualify prev >= 30
ORDER BY ships/prev
LIMIT 10;
