UPDATE scan_runs
SET status = 'WRONGSTATUS'
WHERE id = 1
RETURNING id,started_at,finished_at,status;

INSERT INTO scan_runs (started_at, finished_at, status)
VALUES (CURRENT_TIMESTAMP, NULL, 'COMPLETED');
-- 29
INSERT INTO scan_runs (started_at, status)
VALUES (CURRENT_TIMESTAMP, 'RUNNING')
RETURNING id;

SELECT * FROM scan_runs;
SELECT * FROM scanned_files;

UPDATE scan_runs
SET finished_at = CURRENT_TIMESTAMP,
    status = 'COMPLETED'
WHERE id = 31
RETURNING id,status;

UPDATE scan_runs
SET status = 'COMPLETED'
WHERE id = 4;

INSERT INTO scanned_files(
    scan_id,
    path,
    size,
    modified_at
)
VALUES (
    29,
    'C:\Projects\varysmallben.py',
    1231,
    CURRENT_TIMESTAMP)
RETURNING *;

INSERT INTO scanned_files(
    scan_id,
    path,
    size,
    modified_at
)
VALUES (
    99999,
    'missing.txt',
    100,
    CURRENT_TIMESTAMP)
RETURNING *;

INSERT INTO scanned_files (scan_id, path, size, modified_at)
VALUES (29, 'invalid.txt', -100, CURRENT_TIMESTAMP);

INSERT INTO scanned_files (scan_id, path, size, modified_at)
VALUES (1, 'C:\Projects\report.txt', 2048, CURRENT_TIMESTAMP) RETURNING *;

SELECT * FROM scanned_files;

SELECT
    sr.id,
    sr.status,
    sf.path,
    sf.size
FROM scan_runs as sr
LEFT JOIN scanned_files as sf
    ON sr.id = sf.scan_id AND sf.size > 1000
ORDER BY sr.id;
-- WHERE sf.size > 1000
-- ORDER BY sf.path;

SELECT
    scan_runs.id,
    scan_runs.status,
    scanned_files.path,
    scanned_files.size
FROM scan_runs
LEFT JOIN scanned_files
    ON scan_runs.id = scanned_files.scan_id;

SELECT
    scan_runs.id,
    scan_runs.status,
    scanned_files.path,
    scanned_files.size
FROM scan_runs
RIGHT JOIN scanned_files
    ON scan_runs.id = scanned_files.scan_id;


SELECT
    sr.id,
    sr.status,
    COUNT(sf.id) AS files_count,
    COALESCE(SUM(sf.size), 0) AS total_size
FROM scan_runs AS sr
LEFT JOIN scanned_files AS sf
    ON sr.id = sf.scan_id
GROUP BY sr.id
HAVING SUM(sf.size) > 1000
ORDER BY total_size DESC;

SELECT
    scan_id,
    path,
    COUNT(*)
FROM scanned_files
GROUP BY scan_id, path;

SELECT AVG(size)
FROM scanned_files;

SELECT
    gr.scan_id,
    gr.path,
    gr.size
FROM (
    SELECT
        scan_id,
        path,
        size
    FROM scanned_files
    GROUP BY scan_id, path, size
    ) as gr
WHERE gr.size > (
    SELECT AVG(size)
    FROM scanned_files
);

SELECT f.scan_id, f.path, f.size
FROM scanned_files f
JOIN (
    SELECT scan_id, AVG(size) AS avg_size
    FROM scanned_files
    GROUP BY scan_id
) a ON f.scan_id = a.scan_id
WHERE f.size > a.avg_size
ORDER BY f.scan_id;

SELECT
    sf.scan_id,
    sf.path,
    sf.size,
    a.avg_size
FROM scanned_files sf
JOIN (
    SELECT sf2.scan_id, AVG(sf2.size) AS avg_size
    FROM scanned_files sf2
    GROUP BY sf2.scan_id
) a ON sf.scan_id = a.scan_id
WHERE sf.size > a.avg_size;

SELECT scan_id, path, size
FROM (
    SELECT
        scan_id,
        path,
        size,
        AVG(size) OVER (PARTITION BY scan_id) AS avg_size
    FROM scanned_files
) AS t
WHERE size > avg_size;

ANALYZE scanned_files;


SELECT
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

INSERT INTO scan_runs (started_at, finished_at, status)
VALUES
    ('2026-12-15 10:00:00+03', '2026-12-15 10:05:00+03', 'COMPLETED'),
    ('2026-12-16 11:00:00+03', '2026-12-16 11:03:00+03', 'COMPLETED'),
    ('2026-12-17 12:00:00+03', '2026-12-17 12:01:00+03', 'FAILED'),
    ('2026-12-18 13:00:00+03', '2026-12-18 13:02:00+03', 'CANCELLED'),
    (CURRENT_TIMESTAMP, NULL, 'RUNNING')
RETURNING *;


INSERT INTO scanned_files (scan_id, path, size, modified_at)
VALUES
    (1, 'C:\Projects\report.txt', 2048, CURRENT_TIMESTAMP),
    (1, 'C:\Projects\main.py', 4096, CURRENT_TIMESTAMP),
    (1, 'C:\Projects\config.json', 512, CURRENT_TIMESTAMP),
    (1, 'C:\Projects\readme.md', 1024, CURRENT_TIMESTAMP),

    (2, 'C:\Projects\report.txt', 3072, CURRENT_TIMESTAMP),
    (2, 'C:\Projects\main.py', 8192, CURRENT_TIMESTAMP),
    (2, 'C:\Projects\config.json', 512, CURRENT_TIMESTAMP),

    (3, 'C:\Projects\error.log', 16384, CURRENT_TIMESTAMP),

    (5, 'C:\Projects\temp.txt', 256, CURRENT_TIMESTAMP)
RETURNING *;

SELECT
    sr.id,
    sr.status,
    COUNT(sf.id) AS files_count,
    COALESCE(SUM(sf.size), 0) AS total_size
FROM scan_runs sr
LEFT JOIN scanned_files sf ON sr.id = sf.scan_id
GROUP BY sr.id, sr.status
ORDER BY sr.id;
