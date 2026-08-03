variable "instance_name" {
  description = "Value of the EC2 instance's Name tag."
  type        = string
  default     = "learn-terraform"
}

variable "instance_type" {
  description = "The EC2 instance's type."
  type        = string
  default     = "t3.micro"
}

variable "instance_region" {
  type        = string
  description = "The region for the EC2 instance"
  default     = "eu-north-1"
}

variable "availability_zone" {
  type        = string
  description = "The AZ for the EC2 instance"
  default     = "eu-north-1a"
}