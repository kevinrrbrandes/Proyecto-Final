import functions_framework
import pandas
from google.cloud import bigquery

# CloudEvent function to be triggered by an Eventarc Cloud Audit Logging trigger
# Note: this is NOT designed for second-party (Cloud Audit Logs -> Pub/Sub) triggers!
@functions_framework.cloud_event
def ingestadata(cloudevent):
    client=bigquery.Client()
    table_id="brandes.brandes_bucket_1_raw.orderdetails_raw"
    table=client.get_table(table_id)

    job_config = bigquery.LoadJobConfig(
        schema=table.schema,
        skip_leading_rows=1,
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        source_format=bigquery.SourceFormat.CSV,
    )
    job_config.field_delimiter=","
    uri="gs://brandes_bucket_1/orderdetails.csv"

    load_job=client.load_table_from_uri(
        uri, table_id, job_config=job_config
    )