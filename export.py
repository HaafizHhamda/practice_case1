import psycopg2
from config import load_config

def query_export(query,output_filename):
    """ Retrieve data from the tables """
    config  = load_config()
    try:
        with psycopg2.connect(**config) as conn:
            with conn.cursor() as cur:
                copy_sql = f"COPY ({query}) TO STDIN WITH (FORMAT csv, HEADER true, DELIMITER ',')"
                            
                with open(output_filename, 'w', encoding='utf-8') as file:
                    cur.copy_expert(sql=copy_sql, file=file)
                                
                    print(f" Sukses! File tersimpan sebagai: {output_filename}")

    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
    return 

if __name__ == '__main__':
    query_export("select * from stg_users",'users.csv')  
          
