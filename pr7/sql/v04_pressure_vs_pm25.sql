-- v04. Інтеграція з розбором: добовий тиск води за районами і PM2.5 того самого району
-- з матеріалізованого подання mv_daily_district (воно створюється у q07).
SET client_encoding = 'UTF8';
SET search_path TO airq, public;
WITH water AS (
  SELECT n.district_id,
         (r.measured_at AT TIME ZONE 'Europe/Kyiv')::date AS day,
         avg(r.pressure_bar) AS p_avg
  FROM pressure_reading r
  JOIN water_node n USING (node_id)
  GROUP BY n.district_id, day
)
SELECT d.name AS district,
       count(*)                                    AS days,
       round(avg(w.p_avg), 2)                      AS p_water,
       round(avg(mv.avg_value)::numeric, 1)        AS pm25,
       round(corr(w.p_avg, mv.avg_value)::numeric, 2) AS corr_p_pm25
FROM water w
JOIN mv_daily_district mv
  ON mv.district_id = w.district_id AND mv.day = w.day AND mv.pollutant_code = 'PM2.5'
JOIN district d ON d.district_id = w.district_id
GROUP BY d.name
ORDER BY d.name;
