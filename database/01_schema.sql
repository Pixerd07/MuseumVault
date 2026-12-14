-- ============================================================================
-- MuseumVault: Museum Collection & Artifact Conservation System
-- File: 01_schema.sql
-- Team: Rishika, Gurshant, Navpreet, Rohit (2nd Year CSE)
-- Platform: MySQL 8.0 / MySQL Workbench
-- Description: Database creation, table definitions, keys, and constraints.
-- ============================================================================

DROP DATABASE IF EXISTS museumvault;
CREATE DATABASE museumvault;
USE museumvault;

-- 1. Museum
CREATE TABLE Museum (
    museum_id   INT PRIMARY KEY AUTO_INCREMENT,
    museum_name VARCHAR(120) NOT NULL,
    address     VARCHAR(200) NOT NULL,
    city        VARCHAR(60)  NOT NULL,
    phone       VARCHAR(20)  NULL,
    email       VARCHAR(150) NULL UNIQUE
);

-- 2. ArtifactCategory
CREATE TABLE ArtifactCategory (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(80)  NOT NULL UNIQUE,
    description   VARCHAR(255) NULL
);

-- 3. Artist
CREATE TABLE Artist (
    artist_id   INT PRIMARY KEY AUTO_INCREMENT,
    artist_name VARCHAR(120) NOT NULL,
    birth_year  SMALLINT     NULL,
    country     VARCHAR(60)  NULL
);

-- 4. Gallery (depends on Museum)
CREATE TABLE Gallery (
    gallery_id   INT PRIMARY KEY AUTO_INCREMENT,
    museum_id    INT          NOT NULL,
    gallery_name VARCHAR(100) NOT NULL,
    floor_no     INT          DEFAULT 0,
    capacity     INT          NOT NULL,
    CONSTRAINT chk_gallery_capacity CHECK (capacity > 0),
    CONSTRAINT uq_gallery_museum_name UNIQUE (museum_id, gallery_name),
    CONSTRAINT fk_gallery_museum FOREIGN KEY (museum_id)
        REFERENCES Museum(museum_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 5. Staff (depends on Museum)
CREATE TABLE Staff (
    staff_id  INT PRIMARY KEY AUTO_INCREMENT,
    museum_id INT          NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    role      VARCHAR(60)  NOT NULL,
    email     VARCHAR(150) NULL UNIQUE,
    hire_date DATE         NOT NULL,
    CONSTRAINT chk_staff_role CHECK (
        role IN ('Curator', 'Conservator', 'Registrar', 'Collection Assistant', 'Administrator')
    ),
    CONSTRAINT fk_staff_museum FOREIGN KEY (museum_id)
        REFERENCES Museum(museum_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 6. Exhibition (depends on Museum)
CREATE TABLE Exhibition (
    exhibition_id    INT PRIMARY KEY AUTO_INCREMENT,
    museum_id        INT          NOT NULL,
    exhibition_title VARCHAR(150) NOT NULL,
    start_date       DATE         NOT NULL,
    end_date         DATE         NOT NULL,
    venue            VARCHAR(100) NOT NULL,
    status           VARCHAR(25)  NOT NULL DEFAULT 'Planned',
    CONSTRAINT chk_exhibition_status CHECK (
        status IN ('Planned', 'Active', 'Completed', 'Cancelled')
    ),
    CONSTRAINT chk_exhibition_dates CHECK (start_date <= end_date),
    CONSTRAINT fk_exhibition_museum FOREIGN KEY (museum_id)
        REFERENCES Museum(museum_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 7. Artifact (depends on ArtifactCategory, Artist, Gallery)
CREATE TABLE Artifact (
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
        REFERENCES ArtifactCategory(category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_artifact_artist FOREIGN KEY (artist_id)
        REFERENCES Artist(artist_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT fk_artifact_gallery FOREIGN KEY (home_gallery_id)
        REFERENCES Gallery(gallery_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
);

-- 8. Acquisition (1-to-1 with Artifact via UNIQUE FK)
CREATE TABLE Acquisition (
    acquisition_id   INT PRIMARY KEY AUTO_INCREMENT,
    artifact_id      INT           NOT NULL UNIQUE,
    acquisition_type VARCHAR(30)   NOT NULL,
    acquisition_date DATE          NOT NULL,
    source_name      VARCHAR(120)  NOT NULL,
    acquisition_cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    document_ref     VARCHAR(60)   NULL,
    CONSTRAINT chk_acquisition_type CHECK (
        acquisition_type IN ('Purchase', 'Donation', 'Transfer', 'Bequest')
    ),
    CONSTRAINT chk_acquisition_cost CHECK (acquisition_cost >= 0),
    CONSTRAINT fk_acquisition_artifact FOREIGN KEY (artifact_id)
        REFERENCES Artifact(artifact_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 9. ConservationRecord (depends on Artifact, Staff)
CREATE TABLE ConservationRecord (
    record_id             INT PRIMARY KEY AUTO_INCREMENT,
    artifact_id           INT           NOT NULL,
    staff_id              INT           NOT NULL,
    treatment_date        DATE          NOT NULL,
    condition_before      VARCHAR(30)   NOT NULL,
    treatment_description VARCHAR(500)  NOT NULL,
    condition_after       VARCHAR(30)   NOT NULL,
    cost                  DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    next_review_date      DATE          NULL,
    CONSTRAINT chk_cons_cond_before CHECK (
        condition_before IN ('Excellent', 'Good', 'Fair', 'Poor', 'Critical')
    ),
    CONSTRAINT chk_cons_cond_after CHECK (
        condition_after IN ('Excellent', 'Good', 'Fair', 'Poor', 'Critical')
    ),
    CONSTRAINT chk_cons_cost CHECK (cost >= 0),
    CONSTRAINT chk_cons_review_date CHECK (
        next_review_date IS NULL OR treatment_date <= next_review_date
    ),
    CONSTRAINT fk_cons_artifact FOREIGN KEY (artifact_id)
        REFERENCES Artifact(artifact_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_cons_staff FOREIGN KEY (staff_id)
        REFERENCES Staff(staff_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 10. ExhibitionArtifact (associative table for M:N between Exhibition and Artifact)
CREATE TABLE ExhibitionArtifact (
    exhibition_id INT          NOT NULL,
    artifact_id   INT          NOT NULL,
    display_start DATE         NULL,
    display_end   DATE         NULL,
    display_note  VARCHAR(255) NULL,
    PRIMARY KEY (exhibition_id, artifact_id),
    CONSTRAINT chk_exhart_dates CHECK (
        display_start IS NULL OR display_end IS NULL OR display_start <= display_end
    ),
    CONSTRAINT fk_exhart_exhibition FOREIGN KEY (exhibition_id)
        REFERENCES Exhibition(exhibition_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_exhart_artifact FOREIGN KEY (artifact_id)
        REFERENCES Artifact(artifact_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Note: As per Section 7.4 (Schema Modification) and SQL Task 16,
-- the column catalogue_note VARCHAR(255) NULL is added to Artifact
-- using ALTER TABLE in 03_sql_tasks.sql.
