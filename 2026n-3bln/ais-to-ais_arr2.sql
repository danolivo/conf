-- Convert ais (one row per point) into ais_arr2 (one row per batch of up to 1000 points).
-- A batch holds one vessel, one day and one set of vessel/voyage attributes;
-- only the values that change while the vessel moves are stored as arrays.
--
--   psql -d ais -f ais-to-ais_arr2.sql
--   psql -d ais -v target=t2 -v from=2025-07-01 -v to=2025-07-31 -v finish=0 -f ais-to-ais_arr2.sql
--
-- Each day is one transaction. Restart the script to continue: loaded days are skipped.
-- Several sessions may load different date ranges; never the same day at once.
-- With finish=0 the index and VACUUM are left for a last run with finish=1.

\set ON_ERROR_STOP on
\if :{?target} \else \set target ais_arr2 \endif
\if :{?from}   \else \set from 2025-06-30 \endif
\if :{?to}     \else \set to 2026-06-29   \endif
\if :{?finish} \else \set finish 1        \endif
\set target_idx :target _name

SET work_mem = '1GB';
SET default_toast_compression = 'lz4';

-- An existing table is kept and only gets the missing days.
CREATE UNLOGGED TABLE IF NOT EXISTS :"target" (
  t_min timestamp, t_max timestamp,
  lat_lo float8, lat_hi float8, lon_lo float8, lon_hi float8,
  mmsi int, day date, chunk int, n int, sog_hi real, draft real,
  part int2,  -- 0: whole chunk; 1..k: pieces of a chunk split by an attribute change
  length int2, width int2, vessel_type int2, cargo int2,
  vessel_name text, imo text, call_sign text, transceiver text,
  base_date_time timestamp[], longitude float8[], latitude float8[],
  sog real[], cog real[], heading int2[], status int2[]
);

-- Generate one INSERT per missing day and run them one by one.
SELECT format($q$
INSERT INTO %1$I
SELECT min(base_date_time), max(base_date_time),
  min(latitude), max(latitude), min(longitude), max(longitude),
  mmsi, %2$L::date, chunk, count(*), max(sog), min(draft),
  CASE WHEN count(*) OVER (PARTITION BY mmsi, chunk) = 1 THEN 0
       ELSE row_number() OVER (PARTITION BY mmsi, chunk ORDER BY piece) END,
  min(length), min(width), min(vessel_type), min(cargo),
  min(vessel_name), min(imo), min(call_sign), min(transceiver),
  array_agg(base_date_time ORDER BY o), array_agg(longitude ORDER BY o),
  array_agg(latitude ORDER BY o), array_agg(sog ORDER BY o),
  array_agg(cog ORDER BY o), array_agg(heading ORDER BY o),
  array_agg(status ORDER BY o)
FROM (
  -- piece: running number of the batch within the vessel's day
  SELECT *, (o - 1) / 1000 AS chunk,
    sum((changed OR mod(o - 1, 1000) = 0)::int) OVER (PARTITION BY mmsi ORDER BY o) AS piece
  FROM (
    SELECT *, row_number() OVER w AS o,
      ROW(vessel_name, imo, call_sign, transceiver, vessel_type, length, width, draft, cargo)
        IS DISTINCT FROM
      lag(ROW(vessel_name, imo, call_sign, transceiver, vessel_type, length, width, draft, cargo)) OVER w AS changed
    FROM ais
    WHERE base_date_time >= %2$L::timestamp AND base_date_time < %3$L::timestamp
    WINDOW w AS (PARTITION BY mmsi ORDER BY base_date_time, ctid)
  ) numbered
) pieces
GROUP BY mmsi, chunk, piece
$q$, :'target', d::date, d::date + 1)
FROM generate_series(:'from'::date, :'to'::date, interval '1 day') d
WHERE d::date NOT IN (SELECT day FROM :"target")
ORDER BY d
\gexec

\if :finish
CREATE INDEX IF NOT EXISTS :"target_idx" ON :"target" (vessel_name) INCLUDE (n);
VACUUM ANALYZE :"target";
\endif
