-- RLS-пример холдинга.
--
-- Холдинг: головная компания, дочерние компании, филиалы; допуски выдаются
-- группам; допуск в головной организации действует во всех дочерних.
-- Политика поднимается по дереву организаций рекурсивным CTE прямо на каждой
-- строке; ключи (организация, гриф).
--
-- 2 млн документов, alice видит 97 500, count(*) по таблице:

DROP ROLE IF EXISTS alice;
CREATE ROLE alice;
DROP TABLE IF EXISTS orgs,group_grants,user_groups,data CASCADE;

CREATE TABLE orgs (
	id int PRIMARY KEY,
	parent_id int REFERENCES orgs(id),name text
);
-- 200 организаций: головная компания, 49 дочерних компаний, 150 филиалов
INSERT INTO orgs VALUES (1, NULL, 'holding');
INSERT INTO orgs SELECT g, 1, 'company ' || g FROM generate_series(2, 50) g;
INSERT INTO orgs
  SELECT g, 2 + g % 49, 'branch ' || g FROM generate_series(51, 200) g;

-- Группы доступа и допуски групп по организациям (уровень 1..4)
CREATE TABLE group_grants (
	group_id int, 
	org_id int, 
	level int, PRIMARY KEY (group_id, org_id)
);
INSERT INTO group_grants
SELECT g, o, 1 + (g + o) % 4
FROM generate_series(1, 500) g,
     LATERAL (SELECT DISTINCT 1 + (g * k * 37) % 200 AS o
			  FROM generate_series(1, 3) k) s;
CREATE INDEX ON group_grants (org_id);

-- Сотрудники в группах; alice — в трёх группах
CREATE TABLE user_groups (
	user_name name, 
	group_id int, PRIMARY KEY (user_name, group_id)
);
INSERT INTO user_groups SELECT 'u' || u, 1 + (u * k * 13) % 500
FROM generate_series(1, 20000) u, generate_series(1, 3) k ON CONFLICT DO NOTHING;
INSERT INTO user_groups VALUES ('alice', 7), ('alice', 42), ('alice', 333);
-- Даём alice широкий допуск: группа 7 — на дочернюю компанию 3 с уровнем 3
INSERT INTO group_grants
  VALUES (7, 3, 3) ON CONFLICT (group_id, org_id) DO UPDATE SET level = 3;

-- 2 млн документов
CREATE TABLE data (
	id serial, 
	org_id int NOT NULL, 
	access_level int NOT NULL,
	created date,
	title text,
	payload text
);
INSERT INTO data (org_id, access_level, created, title, payload)
  SELECT 1 + g % 200,
    1 + (g / 200) % 4,
    date '2025-01-01' + g % 365,
	'TO 98/' || g, repeat('x', 50)
FROM generate_series(1, 2000000) g;
CREATE INDEX data_idx ON data (title);
VACUUM ANALYZE;

GRANT SELECT ON data, orgs, user_groups, group_grants TO alice;

-- Документ виден, если на его организации или на любой из её вышестоящих
-- у одной из групп пользователя есть допуск не ниже грифа документа.
-- Цепочку вышестоящих организаций поднимаем рекурсивно от организации документа.
CREATE POLICY by_clearance ON data FOR SELECT USING (
  EXISTS (WITH RECURSIVE anc(id) AS (
            SELECT data.org_id
            UNION ALL
            SELECT o.parent_id FROM orgs o JOIN anc ON o.id = anc.id
            WHERE o.parent_id IS NOT NULL)
          SELECT 1
          FROM anc
          JOIN group_grants gg ON gg.org_id = anc.id
          JOIN user_groups ug ON ug.group_id = gg.group_id
          WHERE ug.user_name = current_user
            AND gg.level >= data.access_level));
ALTER TABLE data ENABLE ROW LEVEL SECURITY;

-- Запрос для замеров
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF) SELECT count(*) FROM data;
SET ROLE alice;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF) SELECT count(*) FROM data;
RESET ROLE;
LOAD 'pg_middleout';
SET ROLE alice;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF) SELECT count(*) FROM data;
RESET ROLE;

-- Вариант: допуск действует с даты — непрерывное условие, перечислением не переписать
DROP POLICY by_clearance ON data;
ALTER TABLE group_grants ADD COLUMN valid_from date NOT NULL DEFAULT '2025-01-01';
UPDATE group_grants SET valid_from = date '2025-01-01' + (group_id * 7 + org_id) % 180;
ANALYZE group_grants;
CREATE POLICY by_clearance_dt ON data FOR SELECT USING (
  EXISTS (WITH RECURSIVE anc(id) AS (
            SELECT data.org_id
            UNION ALL
            SELECT o.parent_id FROM orgs o JOIN anc ON o.id = anc.id
            WHERE o.parent_id IS NOT NULL)
          SELECT 1
          FROM anc
          JOIN group_grants gg ON gg.org_id = anc.id
          JOIN user_groups ug ON ug.group_id = gg.group_id
          WHERE ug.user_name = current_user
            AND gg.level >= data.access_level
            AND gg.valid_from <= data.created));

SET pg_middleout.memoize_subplan = off;
SET ROLE alice;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF) SELECT count(*) FROM data;
RESET ROLE;
SET pg_middleout.memoize_subplan = on;
SET ROLE alice;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF) SELECT count(*) FROM data;
RESET ROLE;