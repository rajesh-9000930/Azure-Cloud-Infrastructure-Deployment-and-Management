variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "centralindia"
}

variable "project_name" {
  description = "Short lowercase prefix used in resource names."
  type        = string
  default     = "azureinfra"
  validation {
    condition     = can(regex("^[a-z0-9]{3,12}$", var.project_name))
    error_message = "project_name must be 3-12 lowercase letters or numbers."
  }
}

variable "admin_username" {
  description = "Linux VM administrator username."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "Contents of your SSH public key (never provide a private key)."
  type        = string
  sensitive   = true
}

variable "allowed_ssh_cidr" {
  description = "Your public IPv4 address in CIDR notation, e.g. 203.0.113.10/32."
  type        = string
  validation {
    condition     = can(cidrnetmask(var.allowed_ssh_cidr))
    error_message = "allowed_ssh_cidr must be a valid IPv4 CIDR range."
  }
}

variable "vm_size" {
  description = "Azure VM size. Availability depends on region and subscription quota."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_password_authentication" {
  description = "Keep false: the VM uses SSH public-key authentication only."
  type        = bool
  default     = false
  validation {
    condition     = var.admin_password_authentication == false
    error_message = "Password authentication is disabled in this project."
  }
}
