import boto3
import os
import time
import json
import logging

# Setup Logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

sqs = boto3.client('sqs')
s3 = boto3.client('s3')
sns = boto3.client('sns')

QUEUE_URL = os.environ.get('QUEUE_URL')
CURATED_BUCKET = os.environ.get('CURATED_BUCKET')
SNS_TOPIC_ARN = os.environ.get('SNS_TOPIC_ARN')

def process_message(message):
    try:
        body = json.loads(message['Body'])
        bucket = body.get('bucket')
        key = body.get('key')
        
        logger.info(f"Processing file: s3://{bucket}/{key}")
        
        # 1. Download file (mock)
        # 2. Decompress & Parse CDRs (mock)
        # 3. Calculate Latency (mock)
        latency_ms = 120 # Dummy value
        
        # 4. Check alerts
        if latency_ms > 100 and SNS_TOPIC_ARN:
            sns.publish(
                TopicArn=SNS_TOPIC_ARN,
                Message=f"High latency detected: {latency_ms}ms in file {key}",
                Subject="CDR Latency Alert"
            )
            
        # 5. Write to Parquet in Curated Zone (mock logic)
        # df.write_parquet(...)
        logger.info(f"Written processed data to {CURATED_BUCKET}")
        
    except Exception as e:
        logger.error(f"Failed to process message: {e}")
        raise e

def main():
    logger.info("Starting Worker...")
    while True:
        # Long polling
        response = sqs.receive_message(
            QueueUrl=QUEUE_URL,
            MaxNumberOfMessages=1,
            WaitTimeSeconds=20
        )
        
        messages = response.get('Messages', [])
        
        for msg in messages:
            try:
                process_message(msg)
                # Delete message on success
                sqs.delete_message(
                    QueueUrl=QUEUE_URL,
                    ReceiptHandle=msg['ReceiptHandle']
                )
            except Exception:
                # Let it go to DLQ after retries
                pass

if __name__ == "__main__":
    main()
