-- Add modules.installation_height and record the heights measured on site.
--
-- Height above ground of the sensor module's mounting point, in METRES. The
-- column name carries no unit, so it is recorded in a COMMENT rather than
-- left to be inferred from the magnitudes.
--
-- The four modules below are the Mexico City deployment. They are identified
-- by full ModuleID; the site names are given only so the mapping can be read
-- and checked against modules.ecohub_location, which already holds them.
--
-- Safe to re-run: ADD COLUMN IF NOT EXISTS, and the updates set the same
-- values each time.

BEGIN;

ALTER TABLE Modules ADD COLUMN IF NOT EXISTS installation_height decimal;

COMMENT ON COLUMN Modules.installation_height IS
    'Height of the module mounting point above ground, in metres.';

UPDATE Modules SET installation_height = 4.20 WHERE moduleid = '868531061607110'; -- Bajo puente
UPDATE Modules SET installation_height = 3.50 WHERE moduleid = '868531061598590'; -- Cruce Disney
UPDATE Modules SET installation_height = 4.34 WHERE moduleid = '868531061604851'; -- Huerto
UPDATE Modules SET installation_height = 3.45 WHERE moduleid = '868531061606385'; -- Plazoleta Ma Auxiliadora

COMMIT;

-- The other ten modules keep a NULL installation_height: it has not been
-- measured for them. NULL means "unknown", not "at ground level", so do not
-- default it to 0.
