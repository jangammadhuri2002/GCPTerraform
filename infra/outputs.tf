output "worker_service_url" {
  description = "Internal URL of the Cloud Run Worker Service"
  value       = google_cloud_run_v2_service.worker_service.uri
}

output "qdrant_internal_ip" {
  description = "Private IP of the Qdrant Vector DB VM"
  value       = google_compute_instance.qdrant_vm.network_interface[0].network_ip
}

output "gcs_bucket_name" {
  description = "GCS Bucket for audit evidence and guide documents"
  value       = google_storage_bucket.appraiso_bucket.name
}

output "pubsub_topic_id" {
  description = "Pub/Sub Topic ID for triggering AI analysis batches"
  value       = google_pubsub_topic.analysis_topic.id
}
