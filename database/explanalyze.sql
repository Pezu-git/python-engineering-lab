EXPLAIN ANALYZE
SELECT
    sf.scan_id,
    sf.path,
    sf.size,
    a.avg_size
FROM scanned_files AS sf
JOIN (
    SELECT
        scan_id,
        AVG(size) AS avg_size
    FROM scanned_files
    GROUP BY scan_id
) AS a
    ON sf.scan_id = a.scan_id
WHERE sf.size > a.avg_size;

EXPLAIN ANALYZE
SELECT scan_id, path, size, avg_size
FROM (
    SELECT
        scan_id,
        path,
        size,
        AVG(size) OVER (PARTITION BY scan_id) AS avg_size
    FROM scanned_files
) t
WHERE size > avg_size;

EXPLAIN ANALYZE
SELECT
    sf.scan_id,
    sf.path,
    sf.size
FROM scanned_files sf
WHERE sf.size > (
    SELECT AVG(sf2.size)
    FROM scanned_files sf2
    WHERE sf2.scan_id = sf.scan_id
);

EXPLAIN ANALYZE
SELECT *
FROM scanned_files
WHERE scan_id = 29;

EXPLAIN ANALYZE
SELECT *
FROM scanned_files
WHERE scan_id = 29
  AND path = 'C:\Projects\report.txt';

SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = current_schema()
  AND tablename = 'scanned_files';