-- queries.sql: historian and alarm queries for scada_db (PostgreSQL)
-- Note: the data table is partitioned by month. Change sqlt_data_1_2026_11
-- to the table for the month you want to query.

-- 1. History of a tag, with the timestamp converted from Unix milliseconds
SELECT te.tagpath,
       TO_TIMESTAMP(d.t_stamp / 1000.0) AS hora,
       d.floatvalue,
       d.dataintegrity
FROM sqlt_data_1_2026_11 d
JOIN sqlth_te te ON te.id = d.tagid
WHERE te.tagpath LIKE '%ps-01/pt-102/pv'
ORDER BY d.t_stamp DESC
LIMIT 50;

-- 2. Average, minimum and maximum every five minutes
SELECT TO_TIMESTAMP(FLOOR(d.t_stamp / 300000.0) * 300) AS intervalo,
       AVG(d.floatvalue) AS promedio,
       MIN(d.floatvalue) AS minimo,
       MAX(d.floatvalue) AS maximo,
       COUNT(*) AS muestras
FROM sqlt_data_1_2026_11 d
JOIN sqlth_te te ON te.id = d.tagid
WHERE te.tagpath LIKE '%ps-01/ft-101/pv'
GROUP BY intervalo
ORDER BY intervalo;

-- 3. Ten most frequent alarms of the last week (eventtype = 0 is activation)
SELECT displaypath, COUNT(*) AS veces
FROM alarm_events
WHERE eventtype = 0
  AND eventtime >= NOW() - INTERVAL '7 days'
GROUP BY displaypath
ORDER BY veces DESC
LIMIT 10;

-- 4. Gaps longer than two minutes in a tag's history, using a window function
SELECT TO_TIMESTAMP(anterior / 1000.0) AS desde,
       TO_TIMESTAMP(t_stamp / 1000.0) AS hasta,
       (t_stamp - anterior) / 1000 AS segundos
FROM (
  SELECT d.t_stamp,
         LAG(d.t_stamp) OVER (ORDER BY d.t_stamp) AS anterior
  FROM sqlt_data_1_2026_11 d
  JOIN sqlth_te te ON te.id = d.tagid
  WHERE te.tagpath LIKE '%ps-01/ft-101/pv'
) x
WHERE t_stamp - anterior > 120000;