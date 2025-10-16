import functions_framework
import mysql.connector as connection
from google.cloud import bigquery
import pandas as pd
import mysql

@functions_framework.http
def mysqltobq(request):
    request_args = request.args
    prj = request_args['prj']

    mydb = mysql.connector.connect(
    host="34.125.175.33",
    user="dataurp",
    passwd="D4t4urp!",
    database="kbrandes"
    )
    cursor = mydb.cursor()
    query="select * from kbrandes.productlines"
    cursor.execute(query)
    rows=cursor.fetchall()
    colums = [desc[0] for desc in cursor.description]
    mydb.close()
    result_df = pd.DataFrame(rows, columns=colums)

    client = bigquery.Client()
    table_id = prj+".brandes_bucket_1_raw.productlines_raw"
    table = client.get_table(table_id)

    job_config = bigquery.LoadJobConfig(
        schema=table.schema,
        write_disposition="WRITE_TRUNCATE",
    )
    job = client.load_table_from_dataframe(
        result_df,table_id,job_config=job_config
    )
    return "ok"