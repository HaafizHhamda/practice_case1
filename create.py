import psycopg2
from config import load_config

def query_tables(sql_file_path):
    try:
        # Membaca file SQL external
        with open(sql_file_path, 'r') as file:
            sql_script = file.read()

        config = load_config()
        with psycopg2.connect(**config) as conn:
            with conn.cursor() as cur:
                cur.execute(sql_script)
                print("Tabel berhasil dibuat dari file .sql!")
    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
if __name__ == '__main__':
    query_tables(sql_file_path='create&import.sql')
  
