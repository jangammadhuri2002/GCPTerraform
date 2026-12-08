FROM python:3.11-slim

WORKDIR /app

# Copy and install application dependencies (CIS 7.4 Managed)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy script
COPY matrix.py .

ENV PYTHONUNBUFFERED=1

# Default entrypoint runs the batch job
ENTRYPOINT ["python", "matrix.py", "--job"]
