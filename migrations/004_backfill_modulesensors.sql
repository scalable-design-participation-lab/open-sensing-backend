-- Record every sensor each module is actually sending data from.
--
-- modulesensors is written once, when a module first registers, and never
-- revisited. pushUpLink.js guesses a two-element array at that moment —
-- sen55 plus whichever of bme_280 or scd_41 the first uplink happened to
-- carry — so every other source a module reports from has always been
-- missing. gps is absent from all 14 rows; soil, current_sensor,
-- microcontroller and blues_notecard are absent from every module that has
-- them.
--
-- The sets are derived from the data rather than listed by hand, so this
-- stays correct if re-run later.
--
-- Additive: the existing array is unioned with the observed one, never
-- replaced. A sensor that was declared but has no rows — a module taken
-- offline before it reported, say — is kept rather than quietly dropped.
--
-- Safe to re-run.

BEGIN;

WITH observed AS (
            SELECT DISTINCT moduleid, 'sen55'::text             AS sensor FROM sen55
    UNION   SELECT DISTINCT moduleid, 'bme_280'                           FROM bme_280
    UNION   SELECT DISTINCT moduleid, 'scd_41'                            FROM scd_41
    UNION   SELECT DISTINCT moduleid, 'gps'                               FROM gps
    UNION   SELECT DISTINCT moduleid, 'blues_notecard'                    FROM blues_notecard
    UNION   SELECT DISTINCT moduleid, 'microcontroller'                   FROM microcontroller
    UNION   SELECT DISTINCT moduleid, 'soil'                              FROM soil
    UNION   SELECT DISTINCT moduleid, 'current_sensor'                    FROM current_sensor
    UNION   SELECT DISTINCT moduleid, 'stemma_fuel_gauge'                 FROM stemma_fuel_gauge
),
agg AS (
    SELECT moduleid, array_agg(DISTINCT sensor ORDER BY sensor) AS sensors
    FROM observed
    GROUP BY moduleid
)
INSERT INTO modulesensors (moduleid, sensors)
SELECT a.moduleid, a.sensors
FROM agg a
-- Join through modules so a stray moduleid in a sensor table cannot violate
-- the foreign key and abort the whole migration.
JOIN modules m ON m.moduleid = a.moduleid
ON CONFLICT (moduleid) DO UPDATE
SET sensors = (
    SELECT array_agg(DISTINCT s ORDER BY s)
    FROM unnest(modulesensors.sensors || EXCLUDED.sensors) AS s
);

COMMIT;

-- This fixes the rows as they stand; it does not stop them going stale
-- again. pushUpLink.js still writes the two-element guess for a module it
-- has not seen before, and still never updates an existing row, so a module
-- that gains a sensor later will drift out of date until this is re-run.
