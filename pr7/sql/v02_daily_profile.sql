-- v02. Агрегування за часом: добова статистика тиску кожного вузла з FILTER.
-- Показуємо лише доби, коли були години з тиском нижче 3,5 бар (за листопад 2025 р.).
SET client_encoding = 'UTF8';
SET search_path TO airq, public;
SELECT n.code,
       (r.measured_at AT TIME ZONE 'Europe/Kyiv')::date AS day,
       round(avg(r.pressure_bar), 2)                    AS p_avg,
       min(r.pressure_bar)                              AS p_min,
       count(*) FILTER (WHERE r.pressure_bar < 3.5)     AS hours_low
FROM pressure_reading r
JOIN water_node n USING (node_id)
GROUP BY n.code, day
HAVING count(*) FILTER (WHERE r.pressure_bar < 3.5) > 0
ORDER BY hours_low DESC, n.code, day;
