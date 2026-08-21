output "vpc_name" {
  description = "VPC network name"
  value       = google_compute_network.vpc.name
}

output "app_subnet_name" {
  description = "Application subnet name"
  value       = google_compute_subnetwork.app_subnet.name
}

output "data_subnet_name" {
  description = "Data subnet name"
  value       = google_compute_subnetwork.data_subnet.name
}

output "app_subnet_cidr" {
  description = "Application subnet CIDR"
  value       = google_compute_subnetwork.app_subnet.ip_cidr_range
}

output "data_subnet_cidr" {
  description = "Data subnet CIDR"
  value       = google_compute_subnetwork.data_subnet.ip_cidr_range
}

output "vm_name" {
  description = "Compute Engine VM name"
  value       = google_compute_instance.app_vm.name
}

output "vm_private_ip" {
  description = "Private IP of the VM"
  value       = google_compute_instance.app_vm.network_interface[0].network_ip
}

output "service_account_email" {
  description = "VM Service Account email"
  value       = google_service_account.vm_sa.email
}

output "bucket_name" {
  description = "Cloud Storage bucket name"
  value       = google_storage_bucket.app_bucket.name
}

output "cloud_router_name" {
  description = "Cloud Router name"
  value       = google_compute_router.router.name
}

output "cloud_nat_name" {
  description = "Cloud NAT name"
  value       = google_compute_router_nat.nat.name
}