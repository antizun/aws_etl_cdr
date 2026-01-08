FROM python:3.11-slim

WORKDIR /app

# Install dependencies for CDR processing (example)
# pyarrow, pandas/polars for parquet, boto3
RUN pip install boto3 polars pyarrow

COPY app.py .

CMD ["python", "app.py"]
