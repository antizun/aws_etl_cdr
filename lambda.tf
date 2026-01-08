# -----------------------------------------------------------------------------
# 1-2. S3 -> Lambda -> SQS
# -----------------------------------------------------------------------------

data "archive_file" "orchestrator_zip" {
  type        = "zip"
  source_file = "${path.module}/src/orchestrator/index.py"
  output_path = "${path.module}/src/orchestrator/orchestrator.zip"
}

resource "aws_lambda_function" "orchestrator" {
  filename      = data.archive_file.orchestrator_zip.output_path
  function_name = "${var.project_name}-orchestrator"
  role          = aws_iam_role.lambda_orchestrator_role.arn
  handler       = "index.lambda_handler"
  runtime       = "python3.11"
  timeout       = 30 # Lightweight, just pushing to SQS
  memory_size   = 128

  source_code_hash = data.archive_file.orchestrator_zip.output_base64sha256

  environment {
    variables = {
      QUEUE_URL = aws_sqs_queue.processing_queue.id
    }
  }
}

# --- Event Trigger: S3 Notification ---

resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.orchestrator.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.landing_zone.arn
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.landing_zone.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.orchestrator.arn
    events              = ["s3:ObjectCreated:*"]
    filter_suffix       = ".tar.gz" # Only trigger for compressed files as per diagram
  }

  depends_on = [aws_lambda_permission.allow_s3]
}
