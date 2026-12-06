-- V5: водопровідна мережа (варіант 8): вузли, труби, виміри тиску
CREATE TABLE water_node (
  node_id     integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code        varchar(20)  NOT NULL UNIQUE,                  -- природний ключ: код вузла
  name        varchar(150) NOT NULL,
  district_id integer      NOT NULL REFERENCES district,     -- вузол належить району (RESTRICT)
  node_type   varchar(12)  NOT NULL
              CHECK (node_type IN ('junction', 'pump', 'tank')),
  elevation_m numeric(6,1) NOT NULL,                         -- відмітка висоти, м
  installed_on date,
  has_sensor  boolean      NOT NULL DEFAULT true
);

-- Труба з'єднує два вузли: зв'язок «вузол - вузол» (M:N з атрибутами)
CREATE TABLE pipe (
  pipe_id     integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  node_from   integer NOT NULL REFERENCES water_node ON DELETE CASCADE,
  node_to     integer NOT NULL REFERENCES water_node ON DELETE CASCADE,
  length_m    numeric(8,1) NOT NULL CHECK (length_m > 0),
  diameter_mm integer      NOT NULL CHECK (diameter_mm > 0),
  material    varchar(20)  NOT NULL DEFAULT 'steel',
  laid_on     date,
  CHECK (node_from <> node_to),
  UNIQUE (node_from, node_to)
);

-- Виміри тиску: композиція (вимір не існує без вузла), складений первинний ключ
CREATE TABLE pressure_reading (
  node_id      integer      NOT NULL REFERENCES water_node ON DELETE CASCADE,
  measured_at  timestamptz  NOT NULL,
  pressure_bar numeric(5,2) NOT NULL CHECK (pressure_bar >= 0),
  flow_m3h     numeric(8,2) CHECK (flow_m3h >= 0),
  PRIMARY KEY (node_id, measured_at)
);
