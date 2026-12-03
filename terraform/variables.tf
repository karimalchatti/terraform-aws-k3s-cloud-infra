variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Prefix for all AWS resources"
  type        = string
  default     = "karim-k3s-cloud"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR block"
  type        = string
  default     = "10.20.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance size (t3.small recommended for k3s, Free Tier credit covered)"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Existing AWS EC2 Key Pair name"
  type        = string
  default     = "karim-macbook-ed25519"
}

variable "allowed_ssh_cidr" {
  description = "Your public IPv4 CIDR allowed to SSH (TCP 22)"
  type        = string
}
