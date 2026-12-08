# Use official lightweight HashiCorp Terraform image
FROM hashicorp/terraform:1.17.3

# Install bash for the script execution
RUN apk add --no-cache bash curl

WORKDIR /app

# Copy the infrastructure Terraform files
COPY infra/ /app/infra/

# Copy the execution entrypoint script
COPY entrypoint_sql.sh /app/entrypoint_sql.sh
RUN chmod +x /app/entrypoint_sql.sh

# Default environment defaults (overridden at runtime by Cloud Run Job)
ENV REGION="us-central1"
ENV ENVIRONMENT="prod"
ENV ACTION="apply"

ENTRYPOINT ["/app/entrypoint_sql.sh"]
