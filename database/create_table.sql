CREATE DATABASE scan_runs;

SELECT
    current_database() AS database_name,
    current_user AS connected_user,
    version() AS server_version;

CREATE TABLE scan_runs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    started_at TIMESTAMPTZ NOT NULL,
    finished_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL
);

ALTER TABLE scan_runs
DROP CONSTRAINT chk_scan_runs_status;

ALTER TABLE scan_runs
ADD CONSTRAINT chk_scan_runs_status
CHECK (
    status IN ('RUNNING','COMPLETED','CANCELLED','FAILED')
);

ALTER TABLE scan_runs
ADD CONSTRAINT chk_scan_runs_finished_at
CHECK (
    (status = 'RUNNING' AND finished_at IS NULL)
    OR
    (status IN ('COMPLETED','CANCELLED','FAILED')
        AND finished_at IS NOT NULL)
);

ALTER TABLE scan_runs
ADD CONSTRAINT chk_scan_runs_time_order
CHECK (
    finished_at IS NULL
    OR finished_at >= started_at
);

-- create table scanned_files with columns: id(BIGINT),scan_id(BIGINT),path(TEXT),size(BIGINT),modified_at(TIMESTAMPTZ)
CREATE TABLE scanned_files (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    scan_id BIGINT NOT NULL,
    path TEXT NOT NULL,
    size BIGINT NOT NULL,
    modified_at TIMESTAMPTZ NOT NULL,

    FOREIGN KEY (scan_id) REFERENCES scan_runs(id) ON DELETE CASCADE,
    UNIQUE (scan_id, path)
);

ALTER TABLE scanned_files
ADD CONSTRAINT chk_scanned_files_size
CHECK (
    size >= 0
);
