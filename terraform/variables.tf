variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-southeast-3"
}

variable "cluster_name" {
  description = "The name for the EKS cluster."
  type        = string
  default     = "srin-assignment-cluster"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}