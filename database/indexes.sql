CREATE TEMP TABLE test_index (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    scan_id BIGINT NOT NULL,
    path TEXT NOT NULL,
    size BIGINT NOT NULL
);

INSERT INTO test_index (scan_id, path, size)
SELECT
    (n % 100) + 1,
    'file_' || n || '.txt',
    n * 1000
FROM generate_series(1, 100000) AS n;

CREATE INDEX idx_test_index_scan_id ON test_index (scan_id);

ANALYZE test_index;

EXPLAIN ANALYZE
SELECT *
FROM test_index
WHERE scan_id = 500;