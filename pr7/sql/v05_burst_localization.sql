-- v05. Завдання варіанта 8: пари сусідніх вузлів (з'єднаних трубою), де тиск упав одночасно
-- (падіння відносно середнього за попередні 24 год більше 1 бар), та запізнення між вузлами.
SET client_encoding = 'UTF8';
SET search_path TO airq, public;
WITH drops AS (
  SELECT r.node_id, r.measured_at,
         avg(r.pressure_bar) OVER (PARTITION BY r.node_id ORDER BY r.measured_at
              ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING) - r.pressure_bar AS drop_bar
  FROM pressure_reading r
), hit AS (
  SELECT node_id, measured_at, drop_bar FROM drops WHERE drop_bar > 1.0
)
SELECT a.code AS node_from, b.code AS node_to,
       count(*)                                  AS hours_both,
       min(h1.measured_at AT TIME ZONE 'Europe/Kyiv') AS first_hour,
       round(max(h1.drop_bar), 2)                AS max_drop_from,
       round(max(h2.drop_bar), 2)                AS max_drop_to,
       (SELECT min(x.measured_at) FROM hit x WHERE x.node_id = p.node_to)
       - (SELECT min(x.measured_at) FROM hit x WHERE x.node_id = p.node_from) AS lag_to_vs_from
FROM pipe p
JOIN water_node a ON a.node_id = p.node_from
JOIN water_node b ON b.node_id = p.node_to
JOIN hit h1 ON h1.node_id = p.node_from
JOIN hit h2 ON h2.node_id = p.node_to AND h2.measured_at = h1.measured_at
GROUP BY a.code, b.code, p.node_from, p.node_to
ORDER BY hours_both DESC;
