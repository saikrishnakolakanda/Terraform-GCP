variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP Zone"
  type        = string
  default     = "us-central1-a"
}

variable "vpc_name" {
  description = "VPC network name"
  type        = string
  default     = "my-vpc"
}

variable "app_subnet_name" {
  description = "Application subnet name"
  type        = string
  default     = "app-subnet"
}

variable "data_subnet_name" {
  description = "Database subnet name"
  type        = string
  default     = "data-subnet"
}

variable "app_subnet_cidr" {
  description = "CIDR range for application subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "data_subnet_cidr" {
  description = "CIDR range for data subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "vm_name" {
  description = "Compute Engine VM name"
  type        = string
  default     = "app-vm"
}

variable "machine_type" {
  description = "Compute Engine machine type"
  type        = string
  default     = "e2-standard-2"
}

variable "bucket_name" {
  description = "Cloud Storage bucket name"
  type        = string
}