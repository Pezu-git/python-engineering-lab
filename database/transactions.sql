BEGIN;

INSERT INTO scan_runs (started_at, status)
VALUES (CURRENT_TIMESTAMP, 'RUNNING')
RETURNING id,status;
--
SELECT id,status FROM scan_runs ORDER BY id DESC LIMIT 7;
--
ROLLBACK;

SELECT id,status FROM scan_runs ORDER BY id DESC LIMIT 7;


BEGIN;

INSERT INTO scan_runs (started_at, status)
VALUES (CURRENT_TIMESTAMP, 'RUNNING');

SAVEPOINT correct_status;

INSERT INTO scan_runs (started_at, status)
VALUES (CURRENT_TIMESTAMP, 'WRONG_STATUS');

ROLLBACK TO SAVEPOINT correct_status;
ROLLBACK;
COMMIT;

SELECT * FROM scan_runs;



BEGIN;

INSERT INTO scan_runs (started_at, status)
VALUES (CURRENT_TIMESTAMP, 'RUNNING')
RETURNING id,status;

SAVEPOINT correct_status;

UPDATE scan_runs
    SET status = 'FAILED',
        finished_at = CURRENT_TIMESTAMP
    WHERE id = 28;

RELEASE SAVEPOINT correct_status;

ROLLBACK;

SELECT * FROM scan_runs;