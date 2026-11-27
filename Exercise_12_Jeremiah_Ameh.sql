show TABLES;
-- Create a view of permanent crops by freguesia for 2019
CREATE OR REPLACE VIEW perm_crop_freg AS
SELECT
    pc.NutsID,
    pc.region_name AS freguesia,
    r1.region_name AS municipality,
    pc.crop_name,
    pc.`year`,
    pc.area,
    pc.`hold`
FROM permanent_crop pc
INNER JOIN region r USING (NutsID)
INNER JOIN region r1 ON r.ParentCodeID = r1.NutsID
WHERE pc.region_level = 'freguesia'
  AND pc.`year` = 2019;

-- Q1: Select all columns from the view
SELECT * FROM perm_crop_freg;

-- Q2: Count all records in the view
SELECT COUNT(*) AS total_records
FROM perm_crop_freg;

-- Q3a: List municipalities without duplicates
SELECT DISTINCT municipality
FROM perm_crop_freg;

-- Q3b: List crops without duplicates
SELECT DISTINCT crop_name
FROM perm_crop_freg;

-- Q4: Count freguesias with citrus holdings per municipality
SELECT
    municipality,
    COUNT(freguesia) AS num_freg
FROM perm_crop_freg
WHERE crop_name = 'Citrus plantations'
  AND `hold` > 0
GROUP BY municipality;

-- Q5: Total olive plantation area per municipality
SELECT
    municipality,
    SUM(area) AS sum_area
FROM perm_crop_freg
WHERE crop_name = 'Olive plantations'
GROUP BY municipality;

-- Q6: Average holdings per municipality and crop
SELECT
    municipality,
    crop_name,
    AVG(`hold`) AS avg_hold
FROM perm_crop_freg
WHERE crop_name <> 'Total'
GROUP BY municipality, crop_name
ORDER BY avg_hold DESC;

SELECT
    municipality,
    crop_name,
    MAX(`hold`) AS max_hold
FROM perm_crop_freg
WHERE crop_name <> 'Total'
GROUP BY municipality, crop_name
ORDER BY max_hold DESC;

-- Municipalities with a freguesia citrus area above 300 hectares
SELECT
    municipality,
    crop_name,
    MAX(area) AS max_area
FROM perm_crop_freg
WHERE crop_name = 'Citrus plantations'
GROUP BY municipality, crop_name
HAVING max_area > 300;

-- Summary of holdings for each municipality and crop
SELECT
    municipality,
    crop_name,
    COUNT(`hold`) AS count_hold,
    SUM(`hold`) AS sum_hold,
    MIN(`hold`) AS minimum,
    MAX(`hold`) AS maximum,
    AVG(`hold`) AS average,
    STDDEV_POP(`hold`) AS std_dev
FROM perm_crop_freg
WHERE crop_name <> 'Total'
GROUP BY municipality, crop_name;

-- Olive records with area above the average across the whole view
SELECT
    freguesia,
    area,
    (SELECT AVG(area) FROM perm_crop_freg) AS average
FROM perm_crop_freg
WHERE crop_name LIKE 'Olive%'
  AND `hold` > 0
  AND area > (SELECT AVG(area) FROM perm_crop_freg)
ORDER BY area DESC;

-- Average total crop area per freguesia within each municipality
SELECT
    municipality,
    area
FROM (
    SELECT
        municipality,
        AVG(area) AS area
    FROM perm_crop_freg
    WHERE crop_name = 'Total'
    GROUP BY municipality
) AS municip_average;

-- Count freguesias per municipality using only Total records
SELECT municipality, COUNT(freguesia) AS num_freg
FROM perm_crop_freg
WHERE crop_name = 'Total'
GROUP BY municipality;

-- Total citrus plantation area per municipality
SELECT municipality, SUM(area) AS sum_area
FROM perm_crop_freg
WHERE crop_name LIKE 'Citrus%'
GROUP BY municipality;

-- Total holdings per municipality and crop, excluding Total
SELECT municipality, crop_name, SUM(`hold`) AS sum_hold
FROM perm_crop_freg
WHERE crop_name <> 'Total'
GROUP BY municipality, crop_name
ORDER BY sum_hold DESC;

