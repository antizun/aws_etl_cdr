# -----------------------------------------------------------------------------
# 5. Gobernanza y Analítica (Glue Catalog)
# -----------------------------------------------------------------------------

resource "aws_glue_catalog_database" "cdr_database" {
  name = "${replace(var.project_name, "-", "_")}_db"
}

# Optional: Crawler to discover schema automatically
resource "aws_glue_crawler" "cdr_crawler" {
  database_name = aws_glue_catalog_database.cdr_database.name
  name          = "${var.project_name}-crawler"
  role          = aws_iam_role.ecs_task_role.arn # Reusing role for simplicity if it has GlueServiceRolePolicy

  s3_target {
    path = "s3://${aws_s3_bucket.curated_zone.bucket}"
  }
}
