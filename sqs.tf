# -----------------------------------------------------------------------------
# 2. Orquestación SQS (Producer-Consumer)
# -----------------------------------------------------------------------------

resource "aws_sqs_queue" "processing_dlq" {
  name                      = "${var.project_name}-processing-dlq"
  message_retention_seconds = 1209600 # 14 days
}

resource "aws_sqs_queue" "processing_queue" {
  name                       = "${var.project_name}-processing-queue"
  visibility_timeout_seconds = 300   # 5 mins (must be > AWS Lambda timeout if processed by Lambda, but here it's ECS)
  message_retention_seconds  = 86400 # 1 day

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.processing_dlq.arn
    maxReceiveCount     = 3
  })
}

# Allow Lambda and ECS to interact with SQS (Policies often handled in IAM, 
# but queue policy can be explicit)
