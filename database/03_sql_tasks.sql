-- ============================================================================
-- MuseumVault: Museum Collection & Artifact Conservation System
-- File: 03_sql_tasks.sql
-- Team: Rishika, Gurshant, Navpreet, Rohit (2nd Year CSE)
-- Description: Solutions to all 60 tasks (Sections 8.1 to 8.10).
-- Note: Run 01_schema.sql and 02_sample_data.sql before running this script.
-- ============================================================================

USE museumvault;

-- ============================================================================
-- SECTION 8.1: DBMS Concepts, ER Modelling and Relational Design (Tasks 1 - 12)
-- (Full theoretical explanations and diagrams are in 09_Project_Documentation.pdf
--  and 04_ER_Diagram.pdf. Task 11 also includes the matching SQL verification.)
-- ============================================================================

-- Task 1: Role of DBMS in MuseumVault and main categories of database users
-- (See 09_Project_Documentation.pdf, Section 5 / Task 1:
--  End users/curators/conservators, Application/Report writers, Database Designers, DBA.)

-- Task 2: Three-schema DBMS architecture (External, Conceptual, Internal) in MuseumVault
-- (See 09_Project_Documentation.pdf, Task 2.)

-- Task 3: Difference between database schema and database instance using MuseumVault
-- (See 09_Project_Documentation.pdf, Task 3.)

-- Task 4: Metadata describing Artifact and ConservationRecord relations
-- (See 09_Project_Documentation.pdf, Task 4; verifiable via INFORMATION_SCHEMA:)
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE, COLUMN_KEY
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'museumvault'
  AND TABLE_NAME IN ('Artifact', 'ConservationRecord')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- Task 5: Super key, candidate key, primary key, and alternate key for Artifact
-- Super key example: (artifact_id, accession_no, title)
-- Candidate keys: {artifact_id}, {accession_no}
-- Primary key: artifact_id
-- Alternate key: accession_no (uniquely identifies each artifact in museum catalogues)

-- Task 6: Entities, attributes, and domains for artifact, category, creator, home gallery
-- (See 09_Project_Documentation.pdf, Task 6 and 05_Data_Dictionary.pdf.)

-- Task 7: ER Diagram for MuseumVault
-- (See 04_ER_Diagram.pdf.)

-- Task 8: How Exhibition <-> Artifact (M:N) is represented through ExhibitionArtifact
-- (See 09_Project_Documentation.pdf, Task 8.)

-- Task 9: Conversion of Museum-Gallery and ArtifactCategory-Artifact into relational form
-- Gallery(gallery_id PK, museum_id FK -> Museum.museum_id, gallery_name, floor_no, capacity)
-- Artifact(artifact_id PK, ..., category_id FK -> ArtifactCategory.category_id, ...)

-- Task 10: Meaning of tuple, relation, attribute, and domain using Artifact table
-- (See 09_Project_Documentation.pdf, Task 10.)

-- Task 11: Relational algebra for artifacts in 'Poor' condition showing accession_no, title, material
-- Relational Algebra:
--   pi_{accession_no, title, material}( sigma_{current_condition = 'Poor'}(Artifact) )
-- Equivalent SQL check:
SELECT accession_no, title, material
FROM Artifact
WHERE current_condition = 'Poor';

-- Task 12: Set operations on compatible sets of artifact IDs (Union of two exhibitions)
-- (See 09_Project_Documentation.pdf, Task 12; SQL demonstrated in Task 44.)


-- ============================================================================
-- SECTION 8.2: DDL - CREATE, ALTER and DROP (Tasks 13 - 17)
-- ============================================================================

-- Task 13: CREATE DATABASE and CREATE TABLE statements for Museum and Gallery
CREATE DATABASE IF NOT EXISTS museumvault;
USE museumvault;

CREATE TABLE IF NOT EXISTS Museum (
    museum_id   INT PRIMARY KEY AUTO_INCREMENT,
    museum_name VARCHAR(120) NOT NULL,
    address     VARCHAR(200) NOT NULL,
    city        VARCHAR(60)  NOT NULL,
    phone       VARCHAR(20)  NULL,
    email       VARCHAR(150) NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Gallery (
    gallery_id   INT PRIMARY KEY AUTO_INCREMENT,
    museum_id    INT          NOT NULL,
    gallery_name VARCHAR(100) NOT NULL,
    floor_no     INT          DEFAULT 0,
    capacity     INT          NOT NULL,
    CONSTRAINT chk_gallery_capacity CHECK (capacity > 0),
    CONSTRAINT uq_gallery_museum_name UNIQUE (museum_id, gallery_name),
    CONSTRAINT fk_gallery_museum FOREIGN KEY (museum_id)
        REFERENCES Museum(museum_id)
);

-- Task 14: CREATE TABLE statements for ArtifactCategory and Artist
CREATE TABLE IF NOT EXISTS ArtifactCategory (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(80)  NOT NULL UNIQUE,
    description   VARCHAR(255) NULL
);

CREATE TABLE IF NOT EXISTS Artist (
    artist_id   INT PRIMARY KEY AUTO_INCREMENT,
    artist_name VARCHAR(120) NOT NULL,
    birth_year  SMALLINT     NULL,
    country     VARCHAR(60)  NULL
);

-- Task 15: CREATE TABLE statement for Artifact
CREATE TABLE IF NOT EXISTS Artifact (
    artifact_id       INT PRIMARY KEY AUTO_INCREMENT,
    accession_no      VARCHAR(40)   NOT NULL UNIQUE,
    title             VARCHAR(160)  NOT NULL,
    category_id       INT           NOT NULL,
    artist_id         INT           NULL,
    creation_year     SMALLINT      NULL,
    material          VARCHAR(100)  NOT NULL,
    estimated_value   DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    acquisition_date  DATE          NOT NULL,
    current_condition VARCHAR(30)   NOT NULL DEFAULT 'Good',
    home_gallery_id   INT           NULL,
    CONSTRAINT chk_artifact_value CHECK (estimated_value >= 0),
    CONSTRAINT chk_artifact_condition CHECK (
        current_condition IN ('Excellent', 'Good', 'Fair', 'Poor', 'Critical')
    ),
    CONSTRAINT fk_artifact_category FOREIGN KEY (category_id)
        REFERENCES ArtifactCategory(category_id),
    CONSTRAINT fk_artifact_artist FOREIGN KEY (artist_id)
        REFERENCES Artist(artist_id),
    CONSTRAINT fk_artifact_gallery FOREIGN KEY (home_gallery_id)
        REFERENCES Gallery(gallery_id)
);

-- Task 16: Demonstrate ALTER TABLE by adding catalogue_note column to Artifact
ALTER TABLE Artifact
    ADD COLUMN catalogue_note VARCHAR(255) NULL;

DESCRIBE Artifact;

-- Task 17: Create a temporary test table for exhibition notes and demonstrate DROP TABLE
CREATE TABLE TempExhibitionNotes (
    note_id       INT PRIMARY KEY AUTO_INCREMENT,
    exhibition_id INT          NOT NULL,
    note_text     VARCHAR(255) NOT NULL,
    created_on    DATE         NOT NULL
);

SHOW TABLES LIKE 'TempExhibitionNotes';

DROP TABLE TempExhibitionNotes;


-- ============================================================================
-- SECTION 8.3: DML - INSERT, UPDATE and DELETE (Tasks 18 - 21)
-- ============================================================================

-- Task 18: Insert one valid museum, two galleries, and two artifact categories
INSERT INTO Museum (museum_name, address, city, phone, email)
VALUES ('Western Maritime Heritage Museum', '19 Harbour Promenade', 'Kochi', '0484-2664100', 'info@westernmaritime.example');

SET @new_museum_id = LAST_INSERT_ID();

INSERT INTO Gallery (museum_id, gallery_name, floor_no, capacity) VALUES
(@new_museum_id, 'Spice Route Navigation Hall', 0, 90),
(@new_museum_id, 'Coastal Trade Ceramics Room', 1, 60);

INSERT INTO ArtifactCategory (category_name, description) VALUES
('Maritime Instruments', 'Compasses, astrolabes, and historic ship logs'),
('Stone Inscriptions', 'Carved stone plaques and epigraphic slabs');

-- Task 19: Insert a new artifact with an existing category, known artist, and assigned home gallery
INSERT INTO Artifact (
    accession_no, title, category_id, artist_id, creation_year,
    material, estimated_value, acquisition_date, current_condition,
    home_gallery_id, catalogue_note
)
VALUES (
    'MV-2025-033', 'Brass Mariner Compass Box', 9, 10, 1885,
    'Brass and Teakwood', 148000.00, '2025-02-10', 'Good',
    9, 'Added during Task 19 verification'
);

SELECT artifact_id, accession_no, title, category_id, artist_id, home_gallery_id, current_condition
FROM Artifact
WHERE accession_no = 'MV-2025-033';

-- Task 20: Update current_condition of a selected artifact after inspection
UPDATE Artifact
SET current_condition = 'Fair',
    catalogue_note = 'Updated after 2025 silk thread stabilization review'
WHERE accession_no = 'MV-2020-003';

SELECT accession_no, title, current_condition, catalogue_note
FROM Artifact
WHERE accession_no = 'MV-2020-003';

-- Task 21: Delete an eligible test exhibition-artifact assignment
INSERT INTO ExhibitionArtifact (exhibition_id, artifact_id, display_start, display_end, display_note)
VALUES (6, 28, '2026-10-01', '2026-10-30', 'Temporary test assignment');

DELETE FROM ExhibitionArtifact
WHERE exhibition_id = 6 AND artifact_id = 28;

SELECT exhibition_id, exhibition_title FROM Exhibition WHERE exhibition_id = 6;
SELECT artifact_id, accession_no, title FROM Artifact WHERE artifact_id = 28;


-- ============================================================================
-- SECTION 8.4: DQL - SELECT, WHERE and ORDER BY (Tasks 22 - 26)
-- ============================================================================

-- Task 22: Display all artifacts with accession number, title, material, and condition sorted by title
SELECT accession_no, title, material, current_condition
FROM Artifact
ORDER BY title ASC;

-- Task 23: Find artifacts with estimated_value > 200000 sorted highest to lowest
SELECT accession_no, title, material, estimated_value
FROM Artifact
WHERE estimated_value > 200000.00
ORDER BY estimated_value DESC;

-- Task 24: Display artifacts that have no assigned home gallery or have an unknown artist
SELECT accession_no, title, artist_id, home_gallery_id, current_condition
FROM Artifact
WHERE home_gallery_id IS NULL
   OR artist_id IS NULL
ORDER BY accession_no;

-- Task 25: List exhibitions scheduled within a given date range ordered by start_date
SELECT exhibition_id, exhibition_title, start_date, end_date, venue, status
FROM Exhibition
WHERE start_date BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY start_date ASC;

-- Task 26: Conservation records performed by staff_id = 2 after 2023-01-01, newest to oldest
SELECT record_id, artifact_id, staff_id, treatment_date, condition_before, condition_after, cost
FROM ConservationRecord
WHERE staff_id = 2
  AND treatment_date > '2023-01-01'
ORDER BY treatment_date DESC;


-- ============================================================================
-- SECTION 8.5: Aggregate Functions, GROUP BY and HAVING (Tasks 27 - 32)
-- ============================================================================

-- Task 27: Count total artifacts and count artifacts in each current_condition
SELECT COUNT(*) AS total_artifacts
FROM Artifact;

SELECT current_condition, COUNT(*) AS artifact_count
FROM Artifact
GROUP BY current_condition
ORDER BY artifact_count DESC;

-- Task 28: Average, minimum, and maximum estimated_value of artifacts
SELECT
    ROUND(AVG(estimated_value), 2) AS avg_estimated_value,
    MIN(estimated_value)           AS min_estimated_value,
    MAX(estimated_value)           AS max_estimated_value
FROM Artifact;

-- Task 29: Number of artifacts in each category, including categories with zero artifacts
SELECT c.category_id, c.category_name, COUNT(a.artifact_id) AS artifact_count
FROM ArtifactCategory c
LEFT JOIN Artifact a ON c.category_id = a.category_id
GROUP BY c.category_id, c.category_name
ORDER BY artifact_count DESC, c.category_name ASC;

-- Task 30: Total conservation cost per artifact where cumulative cost exceeds 10000.00
SELECT a.artifact_id, a.accession_no, a.title, SUM(cr.cost) AS total_conservation_cost
FROM Artifact a
INNER JOIN ConservationRecord cr ON a.artifact_id = cr.artifact_id
GROUP BY a.artifact_id, a.accession_no, a.title
HAVING SUM(cr.cost) > 10000.00
ORDER BY total_conservation_cost DESC;

-- Task 31: Find museums with more than 2 galleries
SELECT m.museum_id, m.museum_name, COUNT(g.gallery_id) AS gallery_count
FROM Museum m
INNER JOIN Gallery g ON m.museum_id = g.museum_id
GROUP BY m.museum_id, m.museum_name
HAVING COUNT(g.gallery_id) > 2;

-- Task 32: Number of artifacts displayed in each exhibition (only exhibitions with >= 3 artifacts)
SELECT e.exhibition_id, e.exhibition_title, COUNT(ea.artifact_id) AS displayed_artifacts
FROM Exhibition e
INNER JOIN ExhibitionArtifact ea ON e.exhibition_id = ea.exhibition_id
GROUP BY e.exhibition_id, e.exhibition_title
HAVING COUNT(ea.artifact_id) >= 3
ORDER BY displayed_artifacts DESC;


-- ============================================================================
-- SECTION 8.6: Different Types of Joins (Tasks 33 - 38)
-- ============================================================================

-- Task 33: Display each artifact with its category name (INNER JOIN) and artist name when available (LEFT JOIN)
SELECT a.accession_no, a.title, c.category_name, ar.artist_name
FROM Artifact a
INNER JOIN ArtifactCategory c ON a.category_id = c.category_id
LEFT JOIN Artist ar ON a.artist_id = ar.artist_id
ORDER BY a.accession_no;

-- Task 34: LEFT JOIN to list all galleries and assigned artifacts (including empty galleries)
SELECT g.gallery_id, g.gallery_name, a.accession_no, a.title
FROM Gallery g
LEFT JOIN Artifact a ON g.gallery_id = a.home_gallery_id
ORDER BY g.gallery_id, a.accession_no;

-- Task 35: RIGHT JOIN to display all artifact categories and matching artifacts (including empty categories)
SELECT c.category_id, c.category_name, a.accession_no, a.title
FROM Artifact a
RIGHT JOIN ArtifactCategory c ON a.category_id = c.category_id
ORDER BY c.category_id, a.accession_no;

-- Task 36: FULL OUTER JOIN equivalent in MySQL for all galleries and artifacts
SELECT g.gallery_id, g.gallery_name, a.artifact_id, a.accession_no, a.title
FROM Gallery g
LEFT JOIN Artifact a ON g.gallery_id = a.home_gallery_id
UNION
SELECT g.gallery_id, g.gallery_name, a.artifact_id, a.accession_no, a.title
FROM Gallery g
RIGHT JOIN Artifact a ON g.gallery_id = a.home_gallery_id
ORDER BY gallery_id, artifact_id;

-- Task 37: Join ConservationRecord, Artifact, and Staff
SELECT a.title AS artifact_title, cr.treatment_date, s.full_name AS staff_member, cr.cost
FROM ConservationRecord cr
INNER JOIN Artifact a ON cr.artifact_id = a.artifact_id
INNER JOIN Staff s ON cr.staff_id = s.staff_id
ORDER BY cr.treatment_date DESC;

-- Task 38: Join Exhibition, ExhibitionArtifact, and Artifact to list displayed artifacts and periods
SELECT e.exhibition_title, a.accession_no, a.title AS artifact_title,
       ea.display_start, ea.display_end
FROM Exhibition e
INNER JOIN ExhibitionArtifact ea ON e.exhibition_id = ea.exhibition_id
INNER JOIN Artifact a ON ea.artifact_id = a.artifact_id
ORDER BY e.exhibition_id, a.accession_no;


-- ============================================================================
-- SECTION 8.7: Nested Queries and Subqueries (Tasks 39 - 43)
-- ============================================================================

-- Task 39: Artifacts with estimated_value > average estimated_value (single-row subquery)
SELECT accession_no, title, estimated_value
FROM Artifact
WHERE estimated_value > (
    SELECT AVG(estimated_value)
    FROM Artifact
)
ORDER BY estimated_value DESC;

-- Task 40: Artists associated with at least one artifact using EXISTS
SELECT ar.artist_id, ar.artist_name, ar.country
FROM Artist ar
WHERE EXISTS (
    SELECT 1
    FROM Artifact a
    WHERE a.artist_id = ar.artist_id
)
ORDER BY ar.artist_id;

-- Task 41: Artifacts that have never appeared in any ExhibitionArtifact record using NOT EXISTS
SELECT a.artifact_id, a.accession_no, a.title
FROM Artifact a
WHERE NOT EXISTS (
    SELECT 1
    FROM ExhibitionArtifact ea
    WHERE ea.artifact_id = a.artifact_id
)
ORDER BY a.artifact_id;

-- Task 42: Staff members with more conservation records than average record count per staff member
-- Grouping logic: Inner derived table groups ConservationRecord by staff_id to count records
-- per active conservator/staff member, then computes AVG of those per-staff counts.
SELECT s.staff_id, s.full_name, s.role, COUNT(cr.record_id) AS records_completed
FROM Staff s
INNER JOIN ConservationRecord cr ON s.staff_id = cr.staff_id
GROUP BY s.staff_id, s.full_name, s.role
HAVING COUNT(cr.record_id) > (
    SELECT AVG(staff_counts.cnt)
    FROM (
        SELECT COUNT(*) AS cnt
        FROM ConservationRecord
        GROUP BY staff_id
    ) AS staff_counts
);

-- Task 43: Artifacts whose total conservation cost is greater than average total conservation cost per artifact
SELECT a.artifact_id, a.accession_no, a.title, SUM(cr.cost) AS total_cost
FROM Artifact a
INNER JOIN ConservationRecord cr ON a.artifact_id = cr.artifact_id
GROUP BY a.artifact_id, a.accession_no, a.title
HAVING SUM(cr.cost) > (
    SELECT AVG(artifact_totals.tot)
    FROM (
        SELECT SUM(cost) AS tot
        FROM ConservationRecord
        GROUP BY artifact_id
    ) AS artifact_totals
)
ORDER BY total_cost DESC;


-- ============================================================================
-- SECTION 8.8: Set Operations and DCL - GRANT / REVOKE (Tasks 44 - 47)
-- ============================================================================

-- Task 44: UNION of artifact IDs appearing in Exhibition 1 or Exhibition 2 (without duplicates)
SELECT artifact_id
FROM ExhibitionArtifact
WHERE exhibition_id = 1
UNION
SELECT artifact_id
FROM ExhibitionArtifact
WHERE exhibition_id = 2
ORDER BY artifact_id;

-- Task 45: Equivalent of INTERSECT in MySQL (artifacts appearing in BOTH Exhibition 1 and Exhibition 2)
SELECT ea1.artifact_id, a.accession_no, a.title
FROM ExhibitionArtifact ea1
INNER JOIN Artifact a ON ea1.artifact_id = a.artifact_id
WHERE ea1.exhibition_id = 1
  AND ea1.artifact_id IN (
      SELECT ea2.artifact_id
      FROM ExhibitionArtifact ea2
      WHERE ea2.exhibition_id = 2
  );

-- Task 46: Equivalent of MINUS in MySQL (artifacts in Exhibition 1 but NOT in Exhibition 2)
SELECT ea1.artifact_id, a.accession_no, a.title
FROM ExhibitionArtifact ea1
INNER JOIN Artifact a ON ea1.artifact_id = a.artifact_id
WHERE ea1.exhibition_id = 1
  AND ea1.artifact_id NOT IN (
      SELECT ea2.artifact_id
      FROM ExhibitionArtifact ea2
      WHERE ea2.exhibition_id = 2
  );

-- Task 47: Create test user, GRANT SELECT, verify grants, and REVOKE permission
CREATE USER IF NOT EXISTS 'mv_reader'@'localhost' IDENTIFIED BY 'MuseumRead#2026';

GRANT SELECT ON museumvault.Artifact TO 'mv_reader'@'localhost';
GRANT SELECT ON museumvault.ArtifactCategory TO 'mv_reader'@'localhost';
GRANT SELECT ON museumvault.Gallery TO 'mv_reader'@'localhost';

SHOW GRANTS FOR 'mv_reader'@'localhost';

REVOKE SELECT ON museumvault.Gallery FROM 'mv_reader'@'localhost';

SHOW GRANTS FOR 'mv_reader'@'localhost';


-- ============================================================================
-- SECTION 8.9: Views (Tasks 48 - 52)
-- ============================================================================

-- Task 48: Create simple view vw_artifact_catalogue
CREATE OR REPLACE VIEW vw_artifact_catalogue AS
SELECT
    a.accession_no,
    a.title,
    c.category_name AS category,
    COALESCE(ar.artist_name, 'Unknown') AS artist,
    a.current_condition
FROM Artifact a
INNER JOIN ArtifactCategory c ON a.category_id = c.category_id
LEFT JOIN Artist ar ON a.artist_id = ar.artist_id;

-- Task 49: Select records from vw_artifact_catalogue with WHERE and ORDER BY
SELECT accession_no, title, category, artist, current_condition
FROM vw_artifact_catalogue
WHERE current_condition IN ('Poor', 'Critical')
ORDER BY title ASC;

-- Task 50: Create view vw_conservation_summary
CREATE OR REPLACE VIEW vw_conservation_summary AS
SELECT
    a.artifact_id,
    a.accession_no,
    a.title,
    COUNT(cr.record_id) AS treatment_count,
    COALESCE(SUM(cr.cost), 0.00) AS total_treatment_cost
FROM Artifact a
LEFT JOIN ConservationRecord cr ON a.artifact_id = cr.artifact_id
GROUP BY a.artifact_id, a.accession_no, a.title;

SELECT * FROM vw_conservation_summary
WHERE treatment_count > 0
ORDER BY total_treatment_cost DESC;

-- Task 51: Demonstrate CREATE OR REPLACE VIEW to add material and estimated_value
CREATE OR REPLACE VIEW vw_artifact_catalogue AS
SELECT
    a.accession_no,
    a.title,
    c.category_name AS category,
    COALESCE(ar.artist_name, 'Unknown') AS artist,
    a.material,
    a.estimated_value,
    a.current_condition
FROM Artifact a
INNER JOIN ArtifactCategory c ON a.category_id = c.category_id
LEFT JOIN Artist ar ON a.artist_id = ar.artist_id;

SELECT * FROM vw_artifact_catalogue LIMIT 5;

-- Task 52: Drop one test view using DROP VIEW and verify base tables remain available
CREATE OR REPLACE VIEW vw_temp_exhibitions AS
SELECT exhibition_id, exhibition_title, status
FROM Exhibition;

DROP VIEW vw_temp_exhibitions;

SELECT COUNT(*) AS remaining_exhibition_rows FROM Exhibition;


-- ============================================================================
-- SECTION 8.10: Functional Dependencies, Decomposition & Normalization (53 - 60)
-- (Full mathematical working, closures, lossless-join proofs, and 1NF/2NF/3NF/BCNF
--  analysis are documented step-by-step in 06_Normalization_Work.pdf.)
-- ============================================================================

-- Task 53: Functional dependencies in Artifact (artifact_id -> all; accession_no -> all)
-- Task 54: Candidate keys ({artifact_id}, {accession_no}) and closure (accession_no)+
-- Task 55: Partial and transitive dependencies in combined Artifact-Category-Artist relation
-- Task 56: Decomposition of combined Artifact-Category relation into Artifact and ArtifactCategory
-- Task 57: Lossless join test using common attribute category_id (superkey of ArtifactCategory)
-- Task 58: Dependency preservation check for category_id -> category_name and artifact_id -> title, category_id
-- Task 59: 1NF, 2NF, 3NF normalization of sample artifact catalogue relation with repeating values
-- Task 60: BCNF assessment for Artifact, Artist, and ArtifactCategory relations
