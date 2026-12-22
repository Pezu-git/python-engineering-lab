import os

import psycopg
from dotenv import load_dotenv


load_dotenv()


def check_connection():
    with psycopg.connect(
        host=os.environ["DB_HOST"],
        port=os.environ["DB_PORT"],
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
    ) as conn:
        with conn.cursor() as cursor:
            cursor.execute("""
                SELECT current_database(), current_user;
            """)

            database, user = cursor.fetchone()

            print(f"База данных: {database}")
            print(f"Пользователь: {user}")

            cursor.execute("""
                SELECT
                    sr.id,
                    sr.status,
                    COUNT(sf.id) AS files_count
                FROM scan_runs sr
                LEFT JOIN scanned_files sf ON sr.id = sf.scan_id
                GROUP BY sr.id, sr.status
                ORDER BY sr.id;
            """)

            for row in cursor:
                print(row)


if __name__ == "__main__":
    check_connection()