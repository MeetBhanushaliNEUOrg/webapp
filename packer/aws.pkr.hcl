source "amazon-ebs" "ubuntu" {
  region        = var.aws_region
  source_ami    = var.aws_source_ami
  instance_type = var.aws_instance_type
  ami_name      = "${var.image_name_prefix}-${formatdate("YYYY-MM-DD-hh-mm-ss", timestamp())}"
  ssh_username  = var.aws_ssh_username
  ami_users     = [var.AWS_DEMO_ACCOUNT_ID]

  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_size           = var.aws_volume_size
    volume_type           = var.aws_volume_type
    delete_on_termination = true
  }

  tags = {
    Name        = "${var.image_name_prefix}-${formatdate("YYYY-MM-DD-hh-mm-ss", timestamp())}"
    Environment = var.environment
    Builder     = var.builder
  }
}