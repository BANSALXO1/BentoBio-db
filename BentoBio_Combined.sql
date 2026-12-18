-- BentoBio combined MySQL 8.0.16+ setup
-- Includes the Phase 2 schema (superseded by Phase 3), Phase 3 seed data,
-- business-rule triggers and verification queries, and Phase 4 programs.
-- Creates a NEW database named bentobio_combined_db. If it already exists,
-- stop on the CREATE DATABASE error and choose a fresh name in both USE
-- and CREATE DATABASE statements. Run with stop-on-error enabled.
-- The original bentobio_db is left untouched.

-- BentoBio DBMS Project - Phase 3: Normalization and Implementation

-- MySQL 8.0.16+ required. This setup creates bentobio_combined_db.

-- Run against a server where bentobio_combined_db does not yet exist.



-- 7. Normalized schema and business-rule triggers

-- ============================================================================
-- BentoBio: Personal Portfolio & Link-in-Bio Management System
-- DBMS PROJECT - PHASE 3: Database Normalization & Table Implementation
-- Student: Pratham Bansal | Roll Number: 2510993391 | Section: 3G9
-- Target DBMS: MySQL 8.0.16+ (InnoDB, utf8mb4_0900_ai_ci)
-- ============================================================================

CREATE DATABASE bentobio_combined_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE bentobio_combined_db;

-- ============================================================================
-- SECTION 7: SQL CREATE TABLE STATEMENTS (13 Normalized BCNF/3NF Tables)
-- ============================================================================

-- 1. Table: users (BCNF — Candidate Keys: {user_id}, {email})
CREATE TABLE users (
    user_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    account_status ENUM('ACTIVE','SUSPENDED','CLOSED') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_users PRIMARY KEY (user_id),
    CONSTRAINT uq_users_email UNIQUE (email)
) ENGINE=InnoDB;

-- 2. Table: widget_types (BCNF — Candidate Keys: {widget_type_id}, {type_name})
CREATE TABLE widget_types (
    widget_type_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL,
    description VARCHAR(255) NULL,
    status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT pk_widget_types PRIMARY KEY (widget_type_id),
    CONSTRAINT uq_widget_types_name UNIQUE (type_name)
) ENGINE=InnoDB;

-- 3. Table: themes (BCNF — Candidate Keys: {theme_id}, {theme_name})
CREATE TABLE themes (
    theme_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    theme_name VARCHAR(100) NOT NULL,
    description TEXT NULL,
    font_family VARCHAR(100) NULL,
    background_style VARCHAR(255) NULL,
    accent_style VARCHAR(255) NULL,
    status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT pk_themes PRIMARY KEY (theme_id),
    CONSTRAINT uq_themes_name UNIQUE (theme_name)
) ENGINE=InnoDB;

-- 4. Table: technologies (BCNF — Candidate Keys: {technology_id}, {technology_name})
CREATE TABLE technologies (
    technology_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    technology_name VARCHAR(100) NOT NULL,
    category VARCHAR(80) NULL,
    description TEXT NULL,
    status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT pk_technologies PRIMARY KEY (technology_id),
    CONSTRAINT uq_technologies_name UNIQUE (technology_name)
) ENGINE=InnoDB;

-- 5. Table: visitors (BCNF — Candidate Keys: {visitor_id}, {visitor_token})
CREATE TABLE visitors (
    visitor_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    visitor_token VARCHAR(128) NOT NULL,
    first_seen_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_visitors PRIMARY KEY (visitor_id),
    CONSTRAINT uq_visitors_token UNIQUE (visitor_token),
    CONSTRAINT chk_visitors_seen_order CHECK (last_seen_at >= first_seen_at)
) ENGINE=InnoDB;

-- 6. Table: profiles (BCNF — Candidate Keys: {profile_id}, {user_id}, {handle})
CREATE TABLE profiles (
    profile_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    theme_id INT UNSIGNED NULL,
    handle VARCHAR(50) NULL,
    display_name VARCHAR(100) NULL,
    bio TEXT NULL,
    profile_image_url VARCHAR(2048) NULL,
    visibility_status ENUM('DRAFT','PUBLIC','UNPUBLISHED') NOT NULL DEFAULT 'DRAFT',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_profiles PRIMARY KEY (profile_id),
    CONSTRAINT uq_profiles_user UNIQUE (user_id),
    CONSTRAINT uq_profiles_handle UNIQUE (handle),
    CONSTRAINT fk_profiles_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_profiles_theme FOREIGN KEY (theme_id) REFERENCES themes(theme_id),
    CONSTRAINT chk_profiles_handle_nonempty CHECK (CHAR_LENGTH(TRIM(handle)) > 0),
    CONSTRAINT chk_profiles_display_name_nonempty CHECK (CHAR_LENGTH(TRIM(display_name)) > 0)
) ENGINE=InnoDB;

-- 7. Table: widgets (BCNF — Candidate Keys: {widget_id}, {profile_id, display_order})
CREATE TABLE widgets (
    widget_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    profile_id BIGINT UNSIGNED NOT NULL,
    widget_type_id INT UNSIGNED NOT NULL,
    title VARCHAR(150) NULL,
    content_value TEXT NULL,
    display_order SMALLINT UNSIGNED NOT NULL,
    visibility_status ENUM('VISIBLE','HIDDEN') NOT NULL DEFAULT 'VISIBLE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_widgets PRIMARY KEY (widget_id),
    CONSTRAINT uq_widgets_profile_order UNIQUE (profile_id, display_order),
    CONSTRAINT uq_widgets_id_profile UNIQUE (widget_id, profile_id),
    CONSTRAINT fk_widgets_profile FOREIGN KEY (profile_id) REFERENCES profiles(profile_id),
    CONSTRAINT fk_widgets_type FOREIGN KEY (widget_type_id) REFERENCES widget_types(widget_type_id)
) ENGINE=InnoDB;

-- 8. Table: social_links (BCNF — Candidate Keys: {social_link_id}, {profile_id, display_order})
CREATE TABLE social_links (
    social_link_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    profile_id BIGINT UNSIGNED NOT NULL,
    platform_name VARCHAR(80) NOT NULL,
    url VARCHAR(2048) NOT NULL,
    label VARCHAR(120) NULL,
    display_order SMALLINT UNSIGNED NOT NULL,
    visibility_status ENUM('VISIBLE','HIDDEN') NOT NULL DEFAULT 'VISIBLE',
    CONSTRAINT pk_social_links PRIMARY KEY (social_link_id),
    CONSTRAINT uq_social_links_profile_order UNIQUE (profile_id, display_order),
    CONSTRAINT fk_social_links_profile FOREIGN KEY (profile_id) REFERENCES profiles(profile_id),
    CONSTRAINT chk_social_links_url_nonempty CHECK (CHAR_LENGTH(TRIM(url)) > 0)
) ENGINE=InnoDB;

-- 9. Table: projects (BCNF — Candidate Keys: {project_id}, {profile_id, display_order})
CREATE TABLE projects (
    project_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    profile_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NULL,
    project_url VARCHAR(2048) NULL,
    repository_url VARCHAR(2048) NULL,
    start_date DATE NULL,
    end_date DATE NULL,
    status ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
    display_order SMALLINT UNSIGNED NOT NULL,
    CONSTRAINT pk_projects PRIMARY KEY (project_id),
    CONSTRAINT uq_projects_profile_order UNIQUE (profile_id, display_order),
    CONSTRAINT fk_projects_profile FOREIGN KEY (profile_id) REFERENCES profiles(profile_id),
    CONSTRAINT chk_projects_title_nonempty CHECK (CHAR_LENGTH(TRIM(title)) > 0),
    CONSTRAINT chk_projects_date_order CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
) ENGINE=InnoDB;

-- 10. Table: project_technologies (BCNF — Candidate Keys: {project_id, technology_id}, {project_id, display_order})
CREATE TABLE project_technologies (
    project_id BIGINT UNSIGNED NOT NULL,
    technology_id INT UNSIGNED NOT NULL,
    usage_role VARCHAR(50) NULL,
    display_order SMALLINT UNSIGNED NOT NULL,
    CONSTRAINT pk_project_technologies PRIMARY KEY (project_id, technology_id),
    CONSTRAINT uq_project_technologies_order UNIQUE (project_id, display_order),
    CONSTRAINT fk_project_technologies_project FOREIGN KEY (project_id) REFERENCES projects(project_id),
    CONSTRAINT fk_project_technologies_technology FOREIGN KEY (technology_id) REFERENCES technologies(technology_id)
) ENGINE=InnoDB;

-- 11. Table: media (BCNF — Candidate Key: {media_id})
CREATE TABLE media (
    media_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id BIGINT UNSIGNED NOT NULL,
    media_type ENUM('IMAGE','VIDEO','DOCUMENT','OTHER') NOT NULL,
    media_url VARCHAR(2048) NOT NULL,
    alt_text VARCHAR(255) NULL,
    display_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_media PRIMARY KEY (media_id),
    CONSTRAINT fk_media_project FOREIGN KEY (project_id) REFERENCES projects(project_id),
    CONSTRAINT chk_media_url_nonempty CHECK (CHAR_LENGTH(TRIM(media_url)) > 0)
) ENGINE=InnoDB;

-- 12. Table: now_playing (BCNF — Candidate Keys: {now_playing_id}, {profile_id})
CREATE TABLE now_playing (
    now_playing_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    profile_id BIGINT UNSIGNED NOT NULL,
    track_title VARCHAR(255) NOT NULL,
    artist_name VARCHAR(255) NULL,
    artwork_url VARCHAR(2048) NULL,
    external_url VARCHAR(2048) NULL,
    source_name VARCHAR(100) NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_now_playing PRIMARY KEY (now_playing_id),
    CONSTRAINT uq_now_playing_profile UNIQUE (profile_id),
    CONSTRAINT fk_now_playing_profile FOREIGN KEY (profile_id) REFERENCES profiles(profile_id),
    CONSTRAINT chk_now_playing_title_nonempty CHECK (CHAR_LENGTH(TRIM(track_title)) > 0)
) ENGINE=InnoDB;

-- 13. Table: interactions (3NF / BCNF with Composite FK Dependency Preservation — Candidate Key: {interaction_id})
CREATE TABLE interactions (
    interaction_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    visitor_id BIGINT UNSIGNED NOT NULL,
    profile_id BIGINT UNSIGNED NOT NULL,
    widget_id BIGINT UNSIGNED NULL,
    interaction_type ENUM('PROFILE_VIEW','WIDGET_VIEW','LINK_CLICK','PROJECT_CLICK','SOCIAL_CLICK','EXTERNAL_CLICK') NOT NULL,
    occurred_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    target_url VARCHAR(2048) NULL,
    CONSTRAINT pk_interactions PRIMARY KEY (interaction_id),
    CONSTRAINT fk_interactions_visitor FOREIGN KEY (visitor_id) REFERENCES visitors(visitor_id),
    CONSTRAINT fk_interactions_profile FOREIGN KEY (profile_id) REFERENCES profiles(profile_id),
    CONSTRAINT fk_interactions_widget_profile FOREIGN KEY (widget_id, profile_id) REFERENCES widgets(widget_id, profile_id),
    INDEX ix_interactions_profile_time (profile_id, occurred_at),
    INDEX ix_interactions_visitor_time (visitor_id, occurred_at),
    INDEX ix_interactions_widget (widget_id)
) ENGINE=InnoDB;

-- BUSINESS RULE TRIGGERS(Active Status & Published Project Enforcement)
-- ============================================================================
DELIMITER //

CREATE TRIGGER bi_widgets_active_type
BEFORE INSERT ON widgets
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(10) DEFAULT NULL;
    SELECT status INTO v_status FROM widget_types WHERE widget_type_id = NEW.widget_type_id;
    IF v_status IS NULL OR v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A widget must use an active widget type when assigned';
    END IF;
END//

CREATE TRIGGER bu_widgets_active_type
BEFORE UPDATE ON widgets
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(10) DEFAULT NULL;
    IF NEW.widget_type_id <> OLD.widget_type_id THEN
        SELECT status INTO v_status FROM widget_types WHERE widget_type_id = NEW.widget_type_id;
        IF v_status IS NULL OR v_status <> 'ACTIVE' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A widget must use an active widget type when assigned';
        END IF;
    END IF;
END//

CREATE TRIGGER bi_profiles_active_theme
BEFORE INSERT ON profiles
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(10) DEFAULT NULL;
    IF NEW.visibility_status = 'PUBLIC' AND (NEW.handle IS NULL OR CHAR_LENGTH(TRIM(NEW.handle)) = 0 OR NEW.display_name IS NULL OR CHAR_LENGTH(TRIM(NEW.display_name)) = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A public profile requires a non-empty handle and display name';
    END IF;
    IF NEW.theme_id IS NOT NULL THEN
        SELECT status INTO v_status FROM themes WHERE theme_id = NEW.theme_id;
        IF v_status IS NULL OR v_status <> 'ACTIVE' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A profile can newly select only an active theme';
        END IF;
    END IF;
END//

CREATE TRIGGER bu_profiles_active_theme
BEFORE UPDATE ON profiles
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(10) DEFAULT NULL;
    IF NEW.visibility_status = 'PUBLIC' AND (NEW.handle IS NULL OR CHAR_LENGTH(TRIM(NEW.handle)) = 0 OR NEW.display_name IS NULL OR CHAR_LENGTH(TRIM(NEW.display_name)) = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A public profile requires a non-empty handle and display name';
    END IF;
    IF NEW.theme_id IS NOT NULL AND (OLD.theme_id IS NULL OR NEW.theme_id <> OLD.theme_id) THEN
        SELECT status INTO v_status FROM themes WHERE theme_id = NEW.theme_id;
        IF v_status IS NULL OR v_status <> 'ACTIVE' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A profile can newly select only an active theme';
        END IF;
    END IF;
END//

CREATE TRIGGER bi_projects_publish_requires_technology
BEFORE INSERT ON projects
FOR EACH ROW
BEGIN
    IF NEW.status = 'PUBLISHED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Create project as DRAFT, add at least one technology, then publish';
    END IF;
END//

CREATE TRIGGER bu_projects_publish_requires_technology
BEFORE UPDATE ON projects
FOR EACH ROW
BEGIN
    DECLARE v_count INT DEFAULT 0;
    IF NEW.status = 'PUBLISHED' AND OLD.status <> 'PUBLISHED' THEN
        SELECT COUNT(*) INTO v_count FROM project_technologies WHERE project_id = OLD.project_id;
        IF v_count = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A project requires at least one technology before publishing';
        END IF;
    END IF;
END//

CREATE TRIGGER bd_project_technologies_keep_published_project_valid
BEFORE DELETE ON project_technologies
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(12) DEFAULT NULL;
    DECLARE v_count INT DEFAULT 0;
    SELECT status INTO v_status FROM projects WHERE project_id = OLD.project_id;
    SELECT COUNT(*) INTO v_count FROM project_technologies WHERE project_id = OLD.project_id;
    IF v_status = 'PUBLISHED' AND v_count <= 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A published project must retain at least one technology';
    END IF;
END//

CREATE TRIGGER bu_project_technologies_keep_published_project_valid
BEFORE UPDATE ON project_technologies
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(12) DEFAULT NULL;
    DECLARE v_count INT DEFAULT 0;
    IF NEW.project_id <> OLD.project_id THEN
        SELECT status INTO v_status FROM projects WHERE project_id = OLD.project_id;
        SELECT COUNT(*) INTO v_count FROM project_technologies WHERE project_id = OLD.project_id;
        IF v_status = 'PUBLISHED' AND v_count <= 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A published project must retain at least one technology';
        END IF;
    END IF;
END//

DELIMITER ;



-- 8. Sample records for all normalized tables

INSERT INTO users (user_id, email, password_hash, account_status, created_at, updated_at) VALUES
(1, 'pratham.bansal@bentobio.dev', '$2y$12$9vK2mQ8pL1xR4wZ7nC0eB.uH6tF3jG5sD8aE1vM9yP2', 'ACTIVE', '2026-10-01 09:00:00', '2026-10-01 09:00:00'),
(2, 'ananya.sharma@bentobio.dev',  '$2y$12$4pL8xK1mN9vB2wC6zF3qR.tJ7yH5gD0sE4aM8vN1kP6', 'ACTIVE', '2026-10-02 10:15:00', '2026-10-02 10:15:00'),
(3, 'rohan.verma@bentobio.dev',    '$2y$12$7wZ3nC9pL2xK8mQ1vB5eR.hF4tG6jD9sA2eM7vP3yK8', 'SUSPENDED', '2026-10-03 11:30:00', '2026-10-10 14:20:00');

INSERT INTO widget_types (widget_type_id, type_name, description, status) VALUES
(1, 'GITHUB_STATS', 'Displays live GitHub repository and contribution metrics', 'ACTIVE'),
(2, 'CUSTOM_LINK',  'Featured external call-to-action card with custom icon',  'ACTIVE'),
(3, 'TEXT_NOTE',    'Formatted markdown announcement or status bio card',      'ACTIVE'),
(4, 'LEGACY_EMBED', 'Deprecated iframe widget type retained for history',      'INACTIVE');

INSERT INTO themes (theme_id, theme_name, description, font_family, background_style, accent_style, status) VALUES
(1, 'Nordic Slate',  'Clean dark-slate developer grid theme',  'Inter',             'linear-gradient(#0f172a, #1e293b)', '#147A84', 'ACTIVE'),
(2, 'Paper Minimal', 'Warm editorial light bento surface',     'Plus Jakarta Sans', 'solid #fcfaf5',                     '#163356', 'ACTIVE'),
(3, 'Neon Synth',    'Archived high-contrast cyberpunk theme', 'JetBrains Mono',    'solid #09090b',                     '#ec4899', 'INACTIVE');

INSERT INTO technologies (technology_id, technology_name, category, description, status) VALUES
(1, 'MySQL 8.0', 'Database', 'Relational DBMS with InnoDB and CHECK constraints', 'ACTIVE'),
(2, 'React 19',  'Frontend', 'Component-based UI library for interactive grids',  'ACTIVE'),
(3, 'Node.js',   'Backend',  'Event-driven JavaScript runtime for REST APIs',     'ACTIVE'),
(4, 'Docker',    'DevOps',   'Containerization platform for reproducible builds', 'ACTIVE');

INSERT INTO visitors (visitor_id, visitor_token, first_seen_at, last_seen_at) VALUES
(1, 'vtok_9f8a7b6c5d4e3f2a1b0c', '2026-10-12 14:00:00', '2026-10-12 14:12:30'),
(2, 'vtok_1a2b3c4d5e6f7a8b9c0d', '2026-10-13 18:20:00', '2026-10-13 18:25:45'),
(3, 'vtok_5e4d3c2b1a0f9e8d7c6b', '2026-10-14 09:45:00', '2026-10-14 09:45:00');

INSERT INTO profiles (profile_id, user_id, theme_id, handle, display_name, bio, profile_image_url, visibility_status) VALUES
(1, 1, 1,    'prathambansal', 'Pratham Bansal', 'Full-Stack Developer & DBMS Architect building BentoBio.', 'https://cdn.bentobio.dev/avatars/pratham.png', 'PUBLIC'),
(2, 2, 2,    'ananyasharma',  'Ananya Sharma',  'Product Designer & Frontend Engineer crafting design systems.', 'https://cdn.bentobio.dev/avatars/ananya.png', 'PUBLIC'),
(3, 3, NULL, 'rohanverma',    'Rohan Verma',    'Draft portfolio under construction.', NULL, 'DRAFT');

INSERT INTO widgets (widget_id, profile_id, widget_type_id, title, content_value, display_order, visibility_status) VALUES
(1, 1, 1, 'GitHub Activity',     'github.com/prathambansal (420 contributions)', 1, 'VISIBLE'),
(2, 1, 2, 'Download Resume',     'https://bentobio.dev/pratham/resume.pdf',      2, 'VISIBLE'),
(3, 2, 3, 'Design Availability', 'Open for Q4 UI/UX consulting sprints.',        1, 'VISIBLE');

INSERT INTO social_links (social_link_id, profile_id, platform_name, url, label, display_order, visibility_status) VALUES
(1, 1, 'GitHub',   'https://github.com/prathambansal',      '@prathambansal', 1, 'VISIBLE'),
(2, 1, 'LinkedIn', 'https://linkedin.com/in/prathambansal', 'Pratham Bansal', 2, 'VISIBLE'),
(3, 2, 'Dribbble', 'https://dribbble.com/ananyasharma',     '@ananyasharma',  1, 'VISIBLE');

INSERT INTO projects (project_id, profile_id, title, description, project_url, repository_url, start_date, end_date, status, display_order) VALUES
(1, 1, 'BentoBio Portfolio Engine', 'Normalized MySQL 8.0 portfolio platform.', 'https://bentobio.dev', 'https://github.com/prathambansal/bentobio', '2026-08-01', '2026-10-15', 'DRAFT', 1),
(2, 1, 'CloudQuery Analytics',      'Real-time visitor telemetry pipeline.',    'https://cloudquery.bentobio.dev', 'https://github.com/prathambansal/cloudquery', '2026-09-10', NULL, 'DRAFT', 2),
(3, 2, 'Aether UI Kit',             'Accessible React component library.',      'https://aether.design', 'https://github.com/ananyasharma/aether-ui', '2026-07-01', '2026-09-30', 'DRAFT', 1);

INSERT INTO project_technologies (project_id, technology_id, usage_role, display_order) VALUES
(1, 1, 'Primary Relational Schema', 1),
(1, 3, 'REST API Backend',          2),
(2, 4, 'Container Runtime',         1),
(3, 2, 'Frontend Component System', 1);

-- Publish only after the required technology associations exist.
UPDATE projects SET status = 'PUBLISHED' WHERE project_id IN (1, 3);

INSERT INTO media (media_id, project_id, media_type, media_url, alt_text, display_order) VALUES
(1, 1, 'IMAGE',    'https://cdn.bentobio.dev/media/er_diagram.png',     'BentoBio ER Diagram Preview', 1),
(2, 1, 'DOCUMENT', 'https://cdn.bentobio.dev/media/schema_spec.pdf',    'Phase 3 Normalization Spec',  2),
(3, 3, 'IMAGE',    'https://cdn.bentobio.dev/media/aether_preview.png', 'Aether UI Component Grid',    1);

INSERT INTO now_playing (now_playing_id, profile_id, track_title, artist_name, artwork_url, external_url, source_name) VALUES
(1, 1, 'Veridis Quo',   'Daft Punk', 'https://cdn.bentobio.dev/music/discovery.jpg', 'https://open.spotify.com/track/2LD2gT7gwAurzdQDQtILds', 'Spotify'),
(2, 2, 'Midnight City', 'M83',       'https://cdn.bentobio.dev/music/hurryup.jpg',   'https://open.spotify.com/track/1eyzqe2QqGZUmfcPZtrIyt', 'Spotify');

INSERT INTO interactions (interaction_id, visitor_id, profile_id, widget_id, interaction_type, occurred_at, target_url) VALUES
(1, 1, 1, NULL, 'PROFILE_VIEW', '2026-10-12 14:01:00', 'https://bentobio.dev/prathambansal'),
(2, 1, 1, 1,    'WIDGET_VIEW',  '2026-10-12 14:02:15', 'https://github.com/prathambansal'),
(3, 2, 1, 2,    'LINK_CLICK',   '2026-10-13 18:22:00', 'https://bentobio.dev/pratham/resume.pdf'),
(4, 3, 2, 3,    'WIDGET_VIEW',  '2026-10-14 09:45:10', 'https://bentobio.dev/ananyasharma');



-- 9. Relationship and JOIN verification queries

SELECT u.user_id, u.email, p.handle, p.visibility_status,
       COALESCE(t.theme_name, 'Default System Theme') AS selected_theme,
       COALESCE(np.track_title, 'No Active Track') AS current_track,
       COALESCE(np.artist_name, '-') AS artist
FROM users u
INNER JOIN profiles p ON u.user_id = p.user_id
LEFT JOIN themes t ON p.theme_id = t.theme_id
LEFT JOIN now_playing np ON p.profile_id = np.profile_id
ORDER BY u.user_id;

SELECT p.handle, pr.title AS project_title, pr.status,
       tech.technology_name, pt.usage_role,
       COALESCE(m.media_type, 'NONE') AS media_type,
       COALESCE(m.alt_text, '-') AS media_caption
FROM profiles p
INNER JOIN projects pr ON p.profile_id = pr.profile_id
INNER JOIN project_technologies pt ON pr.project_id = pt.project_id
INNER JOIN technologies tech ON pt.technology_id = tech.technology_id
LEFT JOIN media m ON pr.project_id = m.project_id
ORDER BY pr.project_id, pt.display_order, m.display_order;

SELECT i.interaction_id, v.visitor_token, p.handle AS target_profile,
       COALESCE(w.title, '[Profile-Level Event]') AS widget_title,
       COALESCE(wt.type_name, 'N/A') AS widget_type,
       i.interaction_type, i.occurred_at
FROM interactions i
INNER JOIN visitors v ON i.visitor_id = v.visitor_id
INNER JOIN profiles p ON i.profile_id = p.profile_id
LEFT JOIN widgets w ON i.widget_id = w.widget_id AND i.profile_id = w.profile_id
LEFT JOIN widget_types wt ON w.widget_type_id = wt.widget_type_id
ORDER BY i.interaction_id;

-- Verify that natural join across all 13 decomposed tables reconstructs universal tuples with zero spurious rows
SELECT i.interaction_id, sl.social_link_id, m.media_id, pt.technology_id,
       p.handle, t.theme_name, COALESCE(w.title, 'Profile-Level') AS widget_title,
       sl.platform_name, pr.title AS project_title, tech.technology_name, m.media_type
FROM interactions i
INNER JOIN visitors v ON i.visitor_id = v.visitor_id
INNER JOIN profiles p ON i.profile_id = p.profile_id
INNER JOIN users u ON p.user_id = u.user_id
LEFT JOIN themes t ON p.theme_id = t.theme_id
LEFT JOIN now_playing np ON p.profile_id = np.profile_id
LEFT JOIN widgets w ON i.widget_id = w.widget_id AND i.profile_id = w.profile_id
LEFT JOIN widget_types wt ON w.widget_type_id = wt.widget_type_id
INNER JOIN social_links sl ON p.profile_id = sl.profile_id
INNER JOIN projects pr ON p.profile_id = pr.profile_id
INNER JOIN project_technologies pt ON pr.project_id = pt.project_id
INNER JOIN technologies tech ON pt.technology_id = tech.technology_id
INNER JOIN media m ON pr.project_id = m.project_id
ORDER BY i.interaction_id, sl.social_link_id, m.media_id, pt.technology_id LIMIT 6;



-- Optional negative constraint tests from the report.

-- Each test below is expected to fail. Run one at a time by uncommenting it.

-- These statements are commented out so the setup and verification run can complete.

-- -- Test 1: Duplicate UNIQUE email on users (Expected: Blocked by uq_users_email)

-- INSERT INTO users (email, password_hash) VALUES ('pratham.bansal@bentobio.dev', 'hash');

--

-- -- Test 2: Invalid Foreign Key user_id=999 on profiles (Expected: Blocked by fk_profiles_user)

-- INSERT INTO profiles (user_id, handle, display_name, visibility_status) VALUES (999, 'ghost', 'Ghost User', 'PUBLIC');

--

-- -- Test 3: Cross-Profile Widget Reference in interactions (widget_id=3 belongs to profile_id=2, not profile_id=1)

-- -- Expected: Blocked by Composite Foreign Key fk_interactions_widget_profile (widget_id, profile_id)

-- INSERT INTO interactions (visitor_id, profile_id, widget_id, interaction_type) VALUES (1, 1, 3, 'WIDGET_VIEW');

--

-- -- Test 4: Invalid Project Date Order end_date < start_date (Expected: Blocked by chk_projects_date_order)

-- INSERT INTO projects (profile_id, title, start_date, end_date, status, display_order)

-- VALUES (1, 'Invalid Dates', '2026-10-15', '2026-08-01', 'DRAFT', 9);

-- Phase 4 stored programs

-- BentoBio DBMS Project - Phase 4: Applied Stored Programs

-- MySQL 8.0.16+ required. Run after the Phase 3 schema and sample data.

-- This add-on creates two cursor procedures, two operational procedures,

-- two functions, and two interaction triggers. It does not recreate the database.

USE bentobio_combined_db;

DROP PROCEDURE IF EXISTS sp_cursor_profile_engagement_report;
DELIMITER $$
CREATE PROCEDURE sp_cursor_profile_engagement_report(
IN p_from DATETIME,
IN p_to DATETIME
)
BEGIN
DECLARE v_done BOOLEAN DEFAULT FALSE;
DECLARE v_profile_id BIGINT UNSIGNED;
DECLARE v_handle VARCHAR(50);
DECLARE v_profile_views BIGINT UNSIGNED;
DECLARE v_total_interactions BIGINT UNSIGNED;
DECLARE v_click_events BIGINT UNSIGNED;
DECLARE v_temp_created BOOLEAN DEFAULT FALSE;
DECLARE cur_profiles CURSOR FOR
SELECT p.profile_id,
p.handle,
COALESCE(SUM(CASE
WHEN i.interaction_type = 'PROFILE_VIEW' THEN 1 ELSE 0
END), 0) AS profile_views,
COUNT(i.interaction_id) AS total_interactions,
COALESCE(SUM(CASE
WHEN i.interaction_type IN
('LINK_CLICK', 'PROJECT_CLICK', 'SOCIAL_CLICK', 'EXTERNAL_CLICK')
THEN 1 ELSE 0
END), 0) AS click_events
FROM profiles AS p
LEFT JOIN interactions AS i
ON i.profile_id = p.profile_id
AND i.occurred_at BETWEEN p_from AND p_to
WHERE p.visibility_status = 'PUBLIC'
GROUP BY p.profile_id, p.handle
ORDER BY p.handle;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
IF v_temp_created THEN
DROP TEMPORARY TABLE IF EXISTS tmp_phase4_profile_engagement;
END IF;
RESIGNAL;
END;
IF p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'The report start and end times must form a valid range';
END IF;
DROP TEMPORARY TABLE IF EXISTS tmp_phase4_profile_engagement;
CREATE TEMPORARY TABLE tmp_phase4_profile_engagement (
profile_id BIGINT UNSIGNED NOT NULL,
handle VARCHAR(50) NOT NULL,
profile_views BIGINT UNSIGNED NOT NULL,
total_interactions BIGINT UNSIGNED NOT NULL,
click_events BIGINT UNSIGNED NOT NULL,
PRIMARY KEY (profile_id)
) ENGINE=InnoDB;
SET v_temp_created = TRUE;
OPEN cur_profiles;
profile_loop: LOOP
FETCH cur_profiles
INTO v_profile_id, v_handle, v_profile_views,
v_total_interactions, v_click_events;
IF v_done THEN
LEAVE profile_loop;
END IF;
INSERT INTO tmp_phase4_profile_engagement
(profile_id, handle, profile_views, total_interactions, click_events)
VALUES
(v_profile_id, v_handle, v_profile_views,
v_total_interactions, v_click_events);
END LOOP;
CLOSE cur_profiles;
SELECT handle, profile_views, total_interactions, click_events
FROM tmp_phase4_profile_engagement
ORDER BY handle;
DROP TEMPORARY TABLE IF EXISTS tmp_phase4_profile_engagement;
SET v_temp_created = FALSE;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_cursor_project_readiness_report;
DELIMITER $$
CREATE PROCEDURE sp_cursor_project_readiness_report()
BEGIN
DECLARE v_done BOOLEAN DEFAULT FALSE;
DECLARE v_project_id BIGINT UNSIGNED;
DECLARE v_title VARCHAR(150);
DECLARE v_status VARCHAR(12);
DECLARE v_technology_count BIGINT UNSIGNED;
DECLARE v_media_count BIGINT UNSIGNED;
DECLARE v_next_action VARCHAR(80);
DECLARE v_temp_created BOOLEAN DEFAULT FALSE;
DECLARE cur_projects CURSOR FOR
SELECT pr.project_id,
pr.title,
pr.status,
(SELECT COUNT(*)
FROM project_technologies AS pt
WHERE pt.project_id = pr.project_id) AS technology_count,
(SELECT COUNT(*)
FROM media AS m
WHERE m.project_id = pr.project_id) AS media_count
FROM projects AS pr
ORDER BY pr.project_id;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
IF v_temp_created THEN
DROP TEMPORARY TABLE IF EXISTS tmp_phase4_project_readiness;
END IF;
RESIGNAL;
END;
DROP TEMPORARY TABLE IF EXISTS tmp_phase4_project_readiness;
CREATE TEMPORARY TABLE tmp_phase4_project_readiness (
project_id BIGINT UNSIGNED NOT NULL,
title VARCHAR(150) NOT NULL,
status VARCHAR(12) NOT NULL,
technology_count BIGINT UNSIGNED NOT NULL,
media_count BIGINT UNSIGNED NOT NULL,
next_action VARCHAR(80) NOT NULL,
PRIMARY KEY (project_id)
) ENGINE=InnoDB;
SET v_temp_created = TRUE;
OPEN cur_projects;
project_loop: LOOP
FETCH cur_projects
INTO v_project_id, v_title, v_status,
v_technology_count, v_media_count;
IF v_done THEN
LEAVE project_loop;
END IF;
SET v_next_action = CASE
WHEN v_status = 'PUBLISHED' THEN 'Already published'
WHEN v_status = 'ARCHIVED' THEN 'Archived'
WHEN v_technology_count = 0 THEN 'Add a technology before publishing'
ELSE 'Ready to publish'
END;
INSERT INTO tmp_phase4_project_readiness
(project_id, title, status, technology_count, media_count, next_action)
VALUES
(v_project_id, v_title, v_status,
v_technology_count, v_media_count, v_next_action);
END LOOP;
CLOSE cur_projects;
SELECT project_id, title, status, technology_count, media_count, next_action
FROM tmp_phase4_project_readiness
ORDER BY project_id;
DROP TEMPORARY TABLE IF EXISTS tmp_phase4_project_readiness;
SET v_temp_created = FALSE;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_publish_project;
DELIMITER $$
CREATE PROCEDURE sp_publish_project(
IN p_project_id BIGINT UNSIGNED,
OUT p_message VARCHAR(255)
)
BEGIN
DECLARE v_status VARCHAR(12) DEFAULT NULL;
DECLARE v_not_found BOOLEAN DEFAULT FALSE;
DECLARE v_error_text VARCHAR(255) DEFAULT NULL;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = TRUE;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
GET DIAGNOSTICS CONDITION 1 v_error_text = MESSAGE_TEXT;
ROLLBACK;
SET p_message = LEFT(COALESCE(v_error_text, 'Project publication failed'), 255);
END;
SET p_message = NULL;
START TRANSACTION;
SELECT status
INTO v_status
FROM projects
WHERE project_id = p_project_id
FOR UPDATE;
IF v_not_found THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'No project exists with this ID';
ELSEIF v_status = 'ARCHIVED' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'An archived project cannot be published';
ELSEIF v_status = 'PUBLISHED' THEN
COMMIT;
SET p_message = 'Project is already published';
ELSE
UPDATE projects
SET status = 'PUBLISHED'
WHERE project_id = p_project_id;
COMMIT;
SET p_message = 'Project published successfully';
END IF;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_record_interaction;
DELIMITER $$
CREATE PROCEDURE sp_record_interaction(
IN p_visitor_token VARCHAR(128),
IN p_profile_handle VARCHAR(50),
IN p_interaction_type VARCHAR(32),
IN p_widget_id BIGINT UNSIGNED,
IN p_target_url VARCHAR(2048),
OUT p_interaction_id BIGINT UNSIGNED,
OUT p_message VARCHAR(255)
)
BEGIN
DECLARE v_visitor_id BIGINT UNSIGNED DEFAULT NULL;
DECLARE v_profile_id BIGINT UNSIGNED DEFAULT NULL;
DECLARE v_error_text VARCHAR(255) DEFAULT NULL;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
GET DIAGNOSTICS CONDITION 1 v_error_text = MESSAGE_TEXT;
ROLLBACK;
SET p_interaction_id = NULL;
SET p_message = LEFT(COALESCE(v_error_text, 'Interaction could not be recorded'), 255);
END;
SET p_interaction_id = NULL;
SET p_message = NULL;
START TRANSACTION;
SELECT MAX(visitor_id)
INTO v_visitor_id
FROM visitors
WHERE visitor_token = p_visitor_token;
SELECT MAX(profile_id)
INTO v_profile_id
FROM profiles
WHERE handle = p_profile_handle;
IF p_visitor_token IS NULL OR v_visitor_id IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Visitor token was not found';
END IF;
IF p_profile_handle IS NULL OR v_profile_id IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Profile handle was not found';
END IF;
INSERT INTO interactions
(visitor_id, profile_id, widget_id, interaction_type, target_url)
VALUES
(v_visitor_id, v_profile_id, p_widget_id, p_interaction_type, p_target_url);
SET p_interaction_id = LAST_INSERT_ID();
COMMIT;
SET p_message = 'Interaction recorded successfully';
END$$
DELIMITER ;

DROP FUNCTION IF EXISTS fn_clicks_per_100_views;
DELIMITER $$
CREATE FUNCTION fn_clicks_per_100_views(
p_profile_id BIGINT UNSIGNED
)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE v_profile_found BOOLEAN DEFAULT TRUE;
DECLARE v_checked_profile_id BIGINT UNSIGNED DEFAULT NULL;
DECLARE v_profile_views BIGINT UNSIGNED DEFAULT 0;
DECLARE v_click_events BIGINT UNSIGNED DEFAULT 0;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_profile_found = FALSE;
SELECT profile_id
INTO v_checked_profile_id
FROM profiles
WHERE profile_id = p_profile_id;
IF NOT v_profile_found OR v_checked_profile_id IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Profile ID was not found';
END IF;
SELECT COUNT(CASE WHEN interaction_type = 'PROFILE_VIEW' THEN 1 END),
COUNT(CASE
WHEN interaction_type IN
('LINK_CLICK', 'PROJECT_CLICK', 'SOCIAL_CLICK', 'EXTERNAL_CLICK')
THEN 1
END)
INTO v_profile_views, v_click_events
FROM interactions
WHERE profile_id = p_profile_id;
IF v_profile_views = 0 THEN
RETURN NULL;
END IF;
RETURN ROUND((v_click_events * 100.00) / v_profile_views, 2);
END$$
DELIMITER ;

DROP FUNCTION IF EXISTS fn_project_duration_days;
DELIMITER $$
CREATE FUNCTION fn_project_duration_days(
p_start_date DATE,
p_end_date DATE
)
RETURNS INT
NOT DETERMINISTIC
NO SQL
BEGIN
DECLARE v_days INT DEFAULT NULL;
DECLARE v_invalid_range BOOLEAN DEFAULT FALSE;
BEGIN
DECLARE EXIT HANDLER FOR SQLSTATE '45000'
SET v_invalid_range = TRUE;
IF p_start_date IS NULL THEN
RETURN NULL;
END IF;
IF p_end_date IS NOT NULL AND p_end_date < p_start_date THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Project end date cannot precede start date';
END IF;
SET v_days = DATEDIFF(COALESCE(p_end_date, CURRENT_DATE), p_start_date);
END;
IF v_invalid_range THEN
RETURN -1;
END IF;
RETURN v_days;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS bi_interactions_public_content;
DELIMITER $$
CREATE TRIGGER bi_interactions_public_content
BEFORE INSERT ON interactions
FOR EACH ROW
BEGIN
IF NOT EXISTS (
SELECT 1
FROM profiles
WHERE profile_id = NEW.profile_id
AND visibility_status = 'PUBLIC'
) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Profile is not public; interaction was not recorded';
END IF;
IF NEW.widget_id IS NOT NULL
AND NOT EXISTS (
SELECT 1
FROM widgets
WHERE widget_id = NEW.widget_id
AND profile_id = NEW.profile_id
AND visibility_status = 'VISIBLE'
) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Widget is hidden or does not belong to this profile';
END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS ai_interactions_update_visitor_dates;
DELIMITER $$
CREATE TRIGGER ai_interactions_update_visitor_dates
AFTER INSERT ON interactions
FOR EACH ROW
BEGIN
UPDATE visitors
SET first_seen_at = LEAST(first_seen_at, NEW.occurred_at),
last_seen_at = GREATEST(last_seen_at, NEW.occurred_at)
WHERE visitor_id = NEW.visitor_id;
END$$
DELIMITER ;

-- Optional demonstration calls from the report are intentionally commented out.

-- Run the report cursors and functions before the project publication example.

-- The next calls change data: publishing project 2 updates its status, and

-- recording an interaction inserts an event and refreshes visitor activity times.

-- CALL sp_cursor_profile_engagement_report('2026-10-01 00:00:00', '2026-10-31 23:59:59');

-- CALL sp_cursor_project_readiness_report();

-- SELECT fn_clicks_per_100_views(1) AS clicks_per_100_views;

-- SELECT fn_project_duration_days('2026-09-10', '2026-09-20') AS duration_days;

-- CALL sp_publish_project(2, @publish_message);

-- SELECT @publish_message AS result;

-- CALL sp_record_interaction('vtok_9f8a7b6c5d4e3f2a1b0c', 'prathambansal', 'WIDGET_VIEW', 1,

--   'https://github.com/prathambansal', @interaction_id, @record_message);

-- SELECT @interaction_id AS interaction_id, @record_message AS result;
