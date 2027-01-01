SET default_toast_compression = 'lz4';

CREATE TABLE ais_arr2 (
  t_min timestamp,
  t_max timestamp,
  lat_lo float8, lat_hi float8, lon_lo float8, lon_hi float8,
  mmsi int,
  day date,
  chunk int,
  n int,
  sog_hi real,
  draft real,
  part int2,
  length int2,
  width int2,
  vessel_type int2,
  cargo int2,
  vessel_name text,
  imo text,
  call_sign text,
  transceiver text,
  base_date_time timestamp[],
  longitude float8[],
  latitude float8[],
  sog real[],
  cog real[],
  heading int2[],
  status int2[]
);

CREATE INDEX ais_arr2_name ON ais_arr2 (vessel_name) INCLUDE (n);