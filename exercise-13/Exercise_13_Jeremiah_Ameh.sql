-- Inspection of the region table
select * from region limit 10;

describe region;

-- Create a lookup table for region levels
CREATE TABLE region_level (
    level_ID INT PRIMARY KEY
)
SELECT DISTINCT
    `Level` AS level_ID,
    region_level
FROM region;

-- Check the new table
SELECT * FROM region_level;

-- Correct NUST to NUTS in the level labels
UPDATE region_level
SET region_level = REPLACE(region_level, 'NUST', 'NUTS')
WHERE region_level LIKE 'NUST%';

-- Check the corrected labels
SELECT * FROM region_level;

-- Rename Level to level_ID in region
ALTER TABLE region
RENAME COLUMN `Level` TO level_ID;

-- Remove the level label now stored in the lookup table
ALTER TABLE region
DROP COLUMN region_level;


-- Match the data type of the lookup key
ALTER TABLE region
MODIFY COLUMN level_ID INT;


-- Check for repeated region codes
SELECT NutsID, COUNT(*) AS occurrences
FROM region
GROUP BY NutsID
HAVING COUNT(*) > 1;

-- Make NutsID the unique identifier for each region
ALTER TABLE region
ADD PRIMARY KEY (NutsID);

-- Remove the original code column
ALTER TABLE region
DROP COLUMN OriginalCode;

DESCRIBE region;

SHOW CREATE TABLE region;

-- Check the region table's foreign keys
SELECT
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'region'
  AND REFERENCED_TABLE_NAME IS NOT NULL;

-- Link region to the region_level lookup table
ALTER TABLE region
ADD FOREIGN KEY (level_ID)
REFERENCES region_level(level_ID);

-- Display regions with their level descriptions
SELECT *
FROM region r
INNER JOIN region_level rl
    ON r.level_ID = rl.level_ID;

-- Inspect the production table
SELECT * FROM production LIMIT 10;

DESCRIBE production;

-- Q1: Changes needed in production:
-- 1. Add production_ID as an auto-increment primary key.
-- 2. Add a foreign key linking NutsID to region(NutsID).
-- 3. Remove region_name because it is already stored in region.

ALTER TABLE production
    ADD COLUMN production_ID INT NOT NULL AUTO_INCREMENT,
    DROP COLUMN region_name,
    ADD PRIMARY KEY (production_ID),
    ADD FOREIGN KEY (NutsID) REFERENCES region(NutsID);

-- Inspect the education table
SELECT * FROM education LIMIT 10;

DESCRIBE education;

-- Q2: Changes needed in education:
-- 1. Create education_level to store distinct education categories.
-- 2. Add education_ID as an auto-increment primary key.
-- 3. Add a foreign key linking NutsID to region(NutsID).
-- 4. Replace education_level with education_level_ID,
--    linked to the new lookup table by a foreign key.

-- Create the education category lookup table
CREATE TABLE education_level (
    education_level_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT
)
SELECT DISTINCT education_level
FROM education;

-- Check the new table
SELECT * FROM education_level;

-- Add the primary key, education category ID, and region foreign key
ALTER TABLE education
    ADD COLUMN education_ID INT NOT NULL AUTO_INCREMENT,
    ADD COLUMN education_level_ID INT,
    ADD PRIMARY KEY (education_ID),
    ADD FOREIGN KEY (NutsID) REFERENCES region(NutsID);

-- Assign the matching education category ID to each record
UPDATE education e, education_level el
SET e.education_level_ID = el.education_level_ID
WHERE e.education_level = el.education_level;

SELECT education_level, education_level_ID
FROM education
LIMIT 10;

-- Check for records without an education category ID
SELECT COUNT(*) AS missing_category_ids
FROM education
WHERE education_level_ID IS NULL;

-- Remove category names from education
ALTER TABLE education
DROP COLUMN education_level;

-- Link category IDs to the lookup table
ALTER TABLE education
ADD FOREIGN KEY (education_level_ID)
REFERENCES education_level(education_level_ID);

-- Inspect the permanent crop table
SELECT * FROM permanent_crop LIMIT 10;

DESCRIBE permanent_crop;

-- Create a lookup table for permanent crop names
CREATE TABLE permanent_crop_name (
    pc_name_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT
)
SELECT DISTINCT crop_name
FROM permanent_crop;

-- Check the crop names and their IDs
SELECT * FROM permanent_crop_name;

-- Add record IDs, crop category IDs, and the region relationship
ALTER TABLE permanent_crop
    ADD COLUMN permanent_crop_ID INT NOT NULL AUTO_INCREMENT,
    ADD COLUMN pc_name_ID INT,
    ADD PRIMARY KEY (permanent_crop_ID),
    ADD FOREIGN KEY (NutsID) REFERENCES region(NutsID);

-- Fill crop IDs by matching crop names
UPDATE permanent_crop pc, permanent_crop_name pcn
SET pc.pc_name_ID = pcn.pc_name_ID
WHERE pc.crop_name = pcn.crop_name;

-- Check for missing crop IDs
SELECT COUNT(*) AS missing_crop_ids
FROM permanent_crop
WHERE pc_name_ID IS NULL;

-- Replace crop names with their lookup relationship
ALTER TABLE permanent_crop
    DROP COLUMN crop_name,
    ADD FOREIGN KEY (pc_name_ID)
        REFERENCES permanent_crop_name(pc_name_ID);

-- Remove region details already stored in the region tables
ALTER TABLE permanent_crop
    DROP COLUMN region_name,
    DROP COLUMN region_level;

-- Adapt the existing view to the normalized tables
CREATE OR REPLACE VIEW perm_crop_freg AS
SELECT
    pc.NutsID,
    r.region_name AS freguesia,
    m.region_name AS municipality,
    pcn.crop_name,
    pc.`year`,
    pc.area,
    pc.`hold`
FROM permanent_crop pc
INNER JOIN region r ON pc.NutsID = r.NutsID
INNER JOIN region m ON r.ParentCodeID = m.NutsID
INNER JOIN region_level rl ON r.level_ID = rl.level_ID
INNER JOIN permanent_crop_name pcn ON pc.pc_name_ID = pcn.pc_name_ID
WHERE rl.region_level = 'freguesia'
  AND pc.`year` = 2019;

SELECT COUNT(*) AS total_records
FROM perm_crop_freg;

-- Inspect the temporary crop table
SELECT * FROM temporary_crop LIMIT 10;

DESCRIBE temporary_crop;

-- Q3: Changes needed in temporary_crop:
-- 1. Add temporary_crop_ID as an auto-increment primary key.
-- 2. Add a foreign key linking NutsID to region(NutsID).
-- 3. Move crop names into a temporary_crop_name lookup table.
-- 4. Replace crop_name with tc_name_ID and add its foreign key.
-- 5. Remove region_name and region_level, stored in the region tables.

-- Q4: Normalize temporary_crop
-- Create the temporary crop name lookup table
CREATE TABLE temporary_crop_name (
    tc_name_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT
)
SELECT DISTINCT crop_name
FROM temporary_crop;

-- Check the new table
SELECT * FROM temporary_crop_name;

-- Add the primary key, crop category ID, and region foreign key
ALTER TABLE temporary_crop
    ADD COLUMN temporary_crop_ID INT NOT NULL AUTO_INCREMENT,
    ADD COLUMN tc_name_ID INT,
    ADD PRIMARY KEY (temporary_crop_ID),
    ADD FOREIGN KEY (NutsID) REFERENCES region(NutsID);

-- Assign each record its matching crop category ID
UPDATE temporary_crop tc, temporary_crop_name tcn
SET tc.tc_name_ID = tcn.tc_name_ID
WHERE tc.crop_name = tcn.crop_name;

SELECT COUNT(*) AS missing_crop_ids
FROM temporary_crop
WHERE tc_name_ID IS NULL;

-- Replace crop names with the lookup relationship
ALTER TABLE temporary_crop
    DROP COLUMN crop_name,
    ADD FOREIGN KEY (tc_name_ID)
        REFERENCES temporary_crop_name(tc_name_ID);

-- Remove region details stored in the region tables
ALTER TABLE temporary_crop
    DROP COLUMN region_name,
    DROP COLUMN region_level;

-- Inspect the grassland table
SELECT * FROM grassland LIMIT 10;

DESCRIBE grassland;

-- Normalize grassland
ALTER TABLE grassland
    ADD COLUMN grassland_ID INT NOT NULL AUTO_INCREMENT,
    ADD PRIMARY KEY (grassland_ID),
    ADD FOREIGN KEY (NutsID) REFERENCES region(NutsID),
    DROP COLUMN region_name,
    DROP COLUMN region_level;

-- Inspect the labour table
SELECT * FROM labour LIMIT 10;

DESCRIBE labour;

-- Create a lookup table for labour types
CREATE TABLE labour_type (
    labour_type_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT
)
SELECT DISTINCT type_labour
FROM labour;

-- Check the labour types and their IDs
SELECT * FROM labour_type;

-- Add record IDs, labour type IDs, and the region relationship
ALTER TABLE labour
    ADD COLUMN labour_ID INT NOT NULL AUTO_INCREMENT,
    ADD COLUMN labour_type_ID INT,
    ADD PRIMARY KEY (labour_ID),
    ADD FOREIGN KEY (NutsID) REFERENCES region(NutsID);

-- Match each labour type to its lookup ID
UPDATE labour l, labour_type lt
SET l.labour_type_ID = lt.labour_type_ID
WHERE l.type_labour = lt.type_labour;

SELECT COUNT(*) AS missing_labour_type_ids
FROM labour
WHERE labour_type_ID IS NULL;

-- Remove repeated labour type names and add the foreign key
ALTER TABLE labour
    DROP COLUMN type_labour,
    ADD FOREIGN KEY (labour_type_ID)
        REFERENCES labour_type(labour_type_ID);

-- Inspect the livestock table
SELECT * FROM livestock LIMIT 10;

DESCRIBE livestock;

-- Create a lookup table for animal species
CREATE TABLE livestock_species (
    species_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT
)
SELECT DISTINCT animal_species
FROM livestock;

-- Check the species and their IDs
SELECT * FROM livestock_species;

-- Add record IDs, species IDs, and the region relationship
ALTER TABLE livestock
    ADD COLUMN livestock_ID INT NOT NULL AUTO_INCREMENT,
    ADD COLUMN species_ID INT,
    ADD PRIMARY KEY (livestock_ID),
    ADD FOREIGN KEY (NutsID) REFERENCES region(NutsID);

-- Match animal species to their lookup IDs
UPDATE livestock l, livestock_species ls
SET l.species_ID = ls.species_ID
WHERE l.animal_species = ls.animal_species;

SELECT COUNT(*) AS missing_species_ids
FROM livestock
WHERE species_ID IS NULL;

-- Replace species names with the lookup relationship
ALTER TABLE livestock
    DROP COLUMN animal_species,
    ADD FOREIGN KEY (species_ID)
        REFERENCES livestock_species(species_ID);

-- Check the database relationships
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;