-- v01. З'єднання 4 таблиць, групування і HAVING.
-- Райони, де хоча б один вузол мав тиск нижче 3,0 бар: кількість вузлів, середній і мінімальний тиск.
SET client_encoding = 'UTF8';
SET search_path TO airq, public;
SELECT d.name                          AS district,
       count(DISTINCT n.node_id)       AS nodes,
       count(*)                        AS readings,
       round(avg(r.pressure_bar), 2)   AS p_avg,
       min(r.pressure_bar)             AS p_min,
       count(*) FILTER (WHERE r.pressure_bar < 3.0) AS hours_below_3
FROM pressure_reading r
JOIN water_node n USING (node_id)
JOIN district   d USING (district_id)
GROUP BY d.name
HAVING min(r.pressure_bar) < 3.0
ORDER BY p_min;
