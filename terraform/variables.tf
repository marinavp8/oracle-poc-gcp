variable "project_id" {
  type    = string
  default = "codecrypto-ai"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "zone" {
  type    = string
  default = "us-central1-a"
}

variable "name" {
  type    = string
  default = "oracle-poc"
}

variable "ssh_user" {
  type    = string
  default = "poc"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/oracle_poc_ed25519.pub"
}

variable "ssh_private_key_path" {
  type    = string
  default = "~/.ssh/oracle_poc_ed25519"
}

variable "ssh_allowed_cidr" {
  type        = string
  description = "IP pública del operador en formato x.x.x.x/32"

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0)) && endswith(var.ssh_allowed_cidr, "/32")
    error_message = "ssh_allowed_cidr debe ser una única IP: x.x.x.x/32."
  }
}
