-- v03. Віконна функція: падіння тиску відносно середнього за попередні 24 години.
-- Рамка ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING не включає поточну годину.
SET client_encoding = 'UTF8';
SET search_path TO airq, public;
SELECT n.code,
       r.measured_at AT TIME ZONE 'Europe/Kyiv'  AS local_time,
       r.pressure_bar,
       round(avg(r.pressure_bar) OVER w, 2)       AS p_prev24,
       round(avg(r.pressure_bar) OVER w - r.pressure_bar, 2) AS drop_bar
FROM pressure_reading r
JOIN water_node n USING (node_id)
WHERE r.measured_at >= '2025-11-10' AND r.measured_at < '2025-11-14'
WINDOW w AS (PARTITION BY r.node_id ORDER BY r.measured_at
             ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING)
ORDER BY drop_bar DESC NULLS LAST
LIMIT 10;
