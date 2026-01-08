resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# -----------------------------------------------------------------------------
# 1. Landing Zone (Switches / MSC -> S3)
# -----------------------------------------------------------------------------
resource "aws_s3_bucket" "landing_zone" {
  bucket = "${var.project_name}-landing-${random_id.bucket_suffix.hex}"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "landing_encryption" {
  bucket = aws_s3_bucket.landing_zone.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# -----------------------------------------------------------------------------
# 4. Curated Zone (Optimization Data Lake)
# -----------------------------------------------------------------------------
resource "aws_s3_bucket" "curated_zone" {
  bucket = "${var.project_name}-curated-${random_id.bucket_suffix.hex}"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "curated_encryption" {
  bucket = aws_s3_bucket.curated_zone.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
