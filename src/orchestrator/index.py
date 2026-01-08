import json
import os
import boto3
import urllib.parse

sqs = boto3.client('sqs')
QUEUE_URL = os.environ.get('QUEUE_URL')

def lambda_handler(event, context):
    print("Received event: " + json.dumps(event, indent=2))
    
    # Iterate over S3 records
    for record in event.get('Records', []):
        try:
            bucket_name = record['s3']['bucket']['name']
            key = urllib.parse.unquote_plus(record['s3']['object']['key'], encoding='utf-8')
            
            # Construct a message to allow the consumer to process the file
            message_body = {
                "bucket": bucket_name,
                "key": key,
                "eventTime": record['eventTime'],
                "size": record['s3']['object'].get('size', 0)
            }
            
            print(f"Sending message to SQS for {bucket_name}/{key}")
            
            sqs.send_message(
                QueueUrl=QUEUE_URL,
                MessageBody=json.dumps(message_body)
            )
            
        except Exception as e:
            print(f"Error processing record: {e}")
            raise e
            
    return {
        'statusCode': 200,
        'body': json.dumps('Events processed')
    }
