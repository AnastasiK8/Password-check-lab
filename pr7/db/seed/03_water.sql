-- Дані варіанта 8: мережа з 10 вузлів і 11 труб, 30 діб погодинних вимірів тиску.
SET client_encoding = 'UTF8';
SET search_path TO airq, public;
SELECT setseed(0.7);

-- Вузли: район шукаємо за назвою, а не за числовим id
INSERT INTO water_node (code, name, district_id, node_type, elevation_m, installed_on)
SELECT v.code, v.name, d.district_id, v.node_type, v.elevation_m, v.installed_on::date
FROM (VALUES
  ('WN01', 'Насосна станція «Північна»',   'Шевченківський',  'pump',     148.0, '2015-06-01'),
  ('WN02', 'Вузол просп. Науки',           'Шевченківський',  'junction', 142.5, '2016-09-12'),
  ('WN03', 'Вузол Олексіївка',             'Шевченківський',  'junction', 138.0, '2017-04-03'),
  ('WN04', 'Вузол вул. Академіка Павлова', 'Київський',       'junction', 135.0, '2018-05-20'),
  ('WN05', 'Вузол Салтівка-2',             'Київський',       'junction', 133.5, '2018-05-20'),
  ('WN06', 'Водонапірна башта Холодна гора','Холодногірський','tank',     165.0, '2012-10-15'),
  ('WN07', 'Вузол Полтавський Шлях',       'Холодногірський', 'junction', 150.0, '2019-03-11'),
  ('WN08', 'Вузол ХТЗ',                    'Індустріальний',  'junction', 128.0, '2014-08-25'),
  ('WN09', 'Вузол Індустріальний',         'Індустріальний',  'junction', 126.0, '2020-07-07'),
  ('WN10', 'Вузол Рогань',                 'Індустріальний',  'junction', 122.0, '2021-11-30')
) AS v(code, name, district, node_type, elevation_m, installed_on)
JOIN district d ON d.name = v.district;

-- Труби: пари вузлів за кодами
INSERT INTO pipe (node_from, node_to, length_m, diameter_mm, material, laid_on)
SELECT a.node_id, b.node_id, v.length_m, v.diameter_mm, v.material, v.laid_on::date
FROM (VALUES
  ('WN01','WN02',  850.0, 400, 'steel',    '2015-06-10'),
  ('WN02','WN03',  620.0, 300, 'steel',    '2016-09-20'),
  ('WN02','WN04', 1400.0, 300, 'cast_iron','1998-05-01'),
  ('WN04','WN05',  780.0, 250, 'cast_iron','1998-05-01'),
  ('WN03','WN05', 1100.0, 200, 'pe',       '2017-04-10'),
  ('WN06','WN07',  540.0, 350, 'steel',    '2012-10-20'),
  ('WN07','WN02', 1900.0, 300, 'steel',    '2019-03-15'),
  ('WN05','WN08', 1250.0, 300, 'steel',    '2014-09-01'),
  ('WN08','WN09',  700.0, 250, 'pe',       '2020-07-15'),
  ('WN09','WN10',  930.0, 200, 'pe',       '2021-12-05'),
  ('WN08','WN10', 1600.0, 200, 'steel',    '2014-09-01')
) AS v(f, t, length_m, diameter_mm, material, laid_on)
JOIN water_node a ON a.code = v.f
JOIN water_node b ON b.code = v.t;

-- Виміри: 10 вузлів x 30 діб x 24 год = 7200 рядків.
--  - базовий тиск спадає з висотою вузла (чим вище, тим менший тиск);
--  - добовий хід: знижується вранці (7-9) і ввечері (19-21), коли найбільший водорозбір;
--  - шум random();
--  - ПОДІЯ: порив на трубі WN04-WN05 12.11.2025: тиск у WN04 падає з 03:00 на 2,6 бар,
--    у WN05 - з 04:00 (запізнення 1 год) на 2,2 бар; ремонт завершено о 09:00.
INSERT INTO pressure_reading (node_id, measured_at, pressure_bar, flow_m3h)
SELECT n.node_id, t,
       round(greatest(0.2,
         6.2 - (n.elevation_m - 120) * 0.045
         - 0.5 * exp(-power((extract(hour FROM t AT TIME ZONE 'Europe/Kyiv') - 8) / 1.5, 2))
         - 0.4 * exp(-power((extract(hour FROM t AT TIME ZONE 'Europe/Kyiv') - 20) / 1.5, 2))
         + (random() - 0.5) * 0.3
         - CASE WHEN n.code = 'WN04' AND t >= '2025-11-12 03:00+02' AND t < '2025-11-12 09:00+02' THEN 2.6 ELSE 0 END
         - CASE WHEN n.code = 'WN05' AND t >= '2025-11-12 04:00+02' AND t < '2025-11-12 09:00+02' THEN 2.2 ELSE 0 END
       )::numeric, 2),
       round((80 + 25 * exp(-power((extract(hour FROM t AT TIME ZONE 'Europe/Kyiv') - 8) / 2.0, 2))
                 + 20 * exp(-power((extract(hour FROM t AT TIME ZONE 'Europe/Kyiv') - 20) / 2.0, 2))
                 + random() * 6)::numeric, 2)
FROM water_node n
CROSS JOIN generate_series('2025-11-01 00:00+02'::timestamptz,
                           '2025-11-30 23:00+02', interval '1 hour') AS t;
ANALYZE;
