output "s3_landing_bucket" {
  value = aws_s3_bucket.landing_zone.id
}

output "s3_curated_bucket" {
  value = aws_s3_bucket.curated_zone.id
}

output "sqs_queue_url" {
  value = aws_sqs_queue.processing_queue.id
}

output "ecr_repository_url" {
  value = aws_ecr_repository.worker_repo.repository_url
  description = "Push your Docker image here"
}

output "glue_database_name" {
  value = aws_glue_catalog_database.cdr_database.name
}
