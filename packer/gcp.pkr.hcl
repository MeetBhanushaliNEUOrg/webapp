source "googlecompute" "ubuntu" {
  project_id          = var.gcp_project_id
  source_image_family = var.gcp_source_image_family
  image_name          = "${var.image_name_prefix}-${formatdate("YYYY-MM-DD-hh-mm-ss", timestamp())}"
  machine_type        = var.gcp_machine_type
  zone                = var.gcp_zone
  ssh_username        = var.gcp_ssh_username

  image_labels = {
    environment = var.environment
    builder     = var.builder
  }
}