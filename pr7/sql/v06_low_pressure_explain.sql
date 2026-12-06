-- v06. План виконання: години, коли тиск у вузлах був нижче 3,0 бар (запит диспетчера).
SET client_encoding = 'UTF8';
SET search_path TO airq, public;
EXPLAIN (ANALYZE, BUFFERS)
SELECT node_id, measured_at, pressure_bar
FROM pressure_reading
WHERE pressure_bar < 3.0;
