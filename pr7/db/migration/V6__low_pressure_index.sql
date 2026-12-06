-- V6: частковий індекс для запиту «вузли з низьким тиском» (v06).
-- Умова за значенням тиску, тому первинний ключ (node_id, measured_at) тут не допомагає.
-- Менше 3,0 бар - менше 0,1 % рядків, тому частковий індекс малий і дуже вибірковий.
CREATE INDEX pressure_reading_low_idx
  ON pressure_reading (pressure_bar)
  WHERE pressure_bar < 3.0;
