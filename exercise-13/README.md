# Exercise 13 — Database Normalization

SQL coursework for Data Management and Storage in the Green Data Science master's programme at ISA, Universidade de Lisboa.

## Objective

Restructure the Agricultural Census database, dms_ine, following the exercise's third normal form (3NF) normalization process.

## Work completed

- Added primary keys to identify records.
- Created lookup tables for region levels, education levels, crop names, labour types, and animal species.
- Added foreign keys to enforce relationships between tables.
- Replaced repeated category names with lookup IDs.
- Removed redundant region details from agricultural tables.
- Corrected NUTS labels in the region-level lookup table.
- Updated the Exercise 12 view to work with the normalized structure.

## Files

- `Exercise_13_Jeremiah_Ameh.sql` - SQL statements, answers, and verification queries.

## How to run

Use MariaDB with DBeaver or a compatible SQL client.

1. Import the course's original `dms_INE_v1.sql` database.
2. Select the database using `USE dms_ine;`.
3. Run the script in order, reviewing the verification results.

The script changes the database structure and is intended to run once against the original schema. Back up the database before running it.

The view update preserves an object created in Exercise 12. It can also create that view if it does not already exist.

## Validation

- Verified all 13 expected foreign-key relationships.
- Confirmed no missing category IDs after mapping records to lookup tables.
- Confirmed the updated Exercise 12 view returns 24,736 records.

## Data source

The course-provided database is based on Portugal's INE Agricultural Census.

## Author

Jeremiah Junior Ameh
