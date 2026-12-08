output "qdrant_internal_ip" {
  description = "Private IP of the Qdrant VM"
  value       = google_compute_instance.qdrant_vm.network_interface[0].network_ip
}

output "iap_ssh_command" {
  description = "Command to SSH into Qdrant VM via Google IAP"
  value       = "gcloud compute ssh ${google_compute_instance.qdrant_vm.name} --zone=${var.zone} --project=${var.project_id} --tunnel-through-iap"
}
