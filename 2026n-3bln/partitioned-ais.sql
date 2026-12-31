CREATE TABLE ais (
  base_date_time timestamp,
  longitude      float8,
  latitude       float8,
  mmsi           int,
  sog            real,
  cog            real,
  draft          real,
  heading        int2,
  vessel_type    int2,
  status         int2,
  length         int2,
  width          int2,
  cargo          int2,
  vessel_name    text,
  imo            text,
  call_sign      text,
  transceiver    text
) PARTITION BY RANGE (base_date_time);

-- 365 daily partitions; \gexec runs each generated statement (psql only)
SELECT format('
  CREATE UNLOGGED TABLE ais_%s PARTITION OF ais FOR VALUES FROM (%L) TO (%L)',
  to_char(d, 'YYYYMMDD'), d, d + 1)
FROM (SELECT date '2025-06-30' + i AS d FROM generate_series(0, 364) i) s \gexec
