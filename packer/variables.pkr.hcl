variable "gcp_project_id" {
  type    = string
  default = "csye-6225-451722"
}

variable "gcp_zone" {
  type    = string
  default = "us-east1-b"
}

variable "gcp_source_image_family" {
  type    = string
  default = "ubuntu-2404-lts-amd64"
}

variable "gcp_machine_type" {
  type    = string
  default = "e2-medium"
}

variable "gcp_ssh_username" {
  type    = string
  default = "ubuntu"
}

variable "image_name_prefix" {
  type    = string
  default = "custom-machine-image"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "builder" {
  type    = string
  default = "packer"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "aws_source_ami" {
  type    = string
  default = "ami-04b4f1a9cf54c11d0"
}

variable "aws_instance_type" {
  type    = string
  default = "t2.micro"
}

variable "aws_ssh_username" {
  type    = string
  default = "ubuntu"
}

variable "aws_volume_size" {
  type    = number
  default = 8
}

# variable "aws_volume_type" {
#   type    = string
#   default = "gp2"
# }

variable "AWS_DEMO_ACCOUNT_ID" {
  type    = string
  default = env("AWS_DEMO_ACCOUNT_ID")
}

variable "DB_USERNAME" {
  type    = string
  default = env("DB_USERNAME")
}

variable "DB_PASSWORD" {
  type    = string
  default = env("DB_PASSWORD")
}

variable "DB_NAME" {
  type    = string
  default = env("DB_NAME")
}

variable "DB_HOST" {
  type    = string
  default = env("DB_HOST")
}

variable "DB_PORT" {
  type    = string
  default = env("DB_PORT")
}

variable "PORT" {
  type    = string
  default = env("PORT")
}

variable "NODE_ENV" {
  type    = string
  default = env("NODE_ENV")
}

variable "APP_USER_GROUP" {
  type    = string
  default = env("APP_USER_GROUP")
}