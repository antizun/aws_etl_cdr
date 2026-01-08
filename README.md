# AWS Event-Driven CDR Processor

This project deploys a scalable, serverless-first Event-Driven Architecture on AWS for processing telecommunications Call Detail Records (CDRs). It uses Terraform for Infrastructure as Code (IaC).

## 🏗 Architecture Overview

The pipeline follows a **Producer-Consumer** pattern to handle high volumes of data with resilience and elasticity.

1.  **Ingest**: Raw CDR files (`.tar.gz`) are uploaded to the **S3 Landing Zone**.
2.  **Orchestrate**: An **S3 Event Notification** triggers a lightweight **Lambda Function**.
3.  **Buffer**: The Lambda extracts metadata and publishes a message to an **SQS Queue**.
4.  **Process**: **ECS Fargate** tasks (consumers) poll the queue, download the file, process it (calculate latencies, convert formats), and save the result to the **S3 Curated Zone**.
5.  **Monitor**: **SNS** is used for real-time latency alerts.
6.  **Analyze**: **AWS Glue Catalog** schemas enable SQL queries via **Amazon Athena**.

## 📂 Project Structure

### Infrastructure (Terraform)
*   **`provider.tf`**: AWS Provider configuration. **IMPORTANT**: Contains placeholders for access keys `CHANGE_ME_ACCESS_KEY` and `CHANGE_ME_SECRET_KEY`.
*   **`s3.tf`**: Defines the `Landing Zone` (raw data) and `Curated Zone` (processed Parquet) buckets with server-side encryption.
*   **`sqs.tf`**:
    *   `processing_queue`: Main queue for file processing tasks.
    *   `processing_dlq`: Dead Letter Queue for failed messages.
*   **`lambda.tf`**:
    *   `orchestrator`: Lambda function resource.
    *   Configures the S3->Lambda trigger permission.
*   **`ecs.tf`**:
    *   `ecs_cluster`: Logical grouping of tasks.
    *   `ecs_task_definition`: Defines the Worker container (CPU/Memory, Image).
    *   `ecs_service`: Manages the running Fargate tasks.
    *   **Networking**: VPC, Subnets, NAT Gateway, and Security Groups for the private workers.
*   **`glue.tf`**: Creates the Glue Data Catalog Database for query governance.
*   **`sns.tf`**: `latency-alerts` topic for operational monitoring.
*   **`iam.tf`**: Least-privilege IAM Roles and Policies for Lambda, ECS Tasks, and Execution.
*   **`variables.tf`**: Configurable inputs like `region` and `project_name`.
*   **`outputs.tf`**: Displays critical IDs (Buckets, Queue URL, ECR Repo URL) after deployment.

### Application Code (`src/`)
*   **`src/orchestrator/index.py`**:
    *   **Role**: Producer.
    *   **Logic**: Parses S3 event, creates a JSON job description, sends to SQS.
*   **`src/worker/`**:
    *   **`Dockerfile`**: Python environment definition for the worker.
    *   **`app.py`**:
        *   **Role**: Consumer.
        *   **Logic**: Long-polls SQS, downloads from S3, pretends to process CDRs (calculates latency), checks thresholds (sends SNS alert if high), and acknowledges message (deletes from SQS).

## 🚀 Deployment Guide

### Prerequisites
*   [Terraform](https://www.terraform.io/downloads) (v1.0+)
*   [components](https://aws.amazon.com/cli/)
*   [Docker](https://www.docker.com/)

### Steps

1.  **Configure Credentials**:
    Edit `provider.tf` and set your `access_key` and `secret_key`.

2.  **Initialize & Plan**:
    ```bash
    terraform init
    terraform plan
    ```

3.  **Apply Infrastructure**:
    ```bash
    terraform apply
    ```
    *Confirm with `yes` when prompted.*

4.  **Deploy Worker Image**:
    Get the ECR URL from the terraform outputs:
    ```bash
    # Login to ECR
    aws ecr get-login-password --region <REGION> | docker login --username AWS --password-stdin <ECR_REPO_URL>

    # Build & Push
    cd src/worker
    docker build -t <ECR_REPO_URL>:latest .
    docker push <ECR_REPO_URL>:latest
    ```

5.  **Restart Workers**:
    Restart the ECS service to pick up the newly pushed image (or wait for the initial deployment to stabilize if it was waiting for the image).

## 🧪 How to Test

1.  Upload a `.tar.gz` file to the **Landing Zone Bucket** (check `terraform output s3_landing_bucket`).
2.  Check the **SQS Queue** to see if the message appeared (and was consumed).
3.  Check **CloudWatch Logs** for the Lambda and ECS Worker stream to see the processing logs.
4.  (Simulated) Verify data appears in the **Curated Zone Bucket**.
