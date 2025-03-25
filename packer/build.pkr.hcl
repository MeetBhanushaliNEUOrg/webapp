packer {
  required_plugins {
    googlecompute = {
      source  = "github.com/hashicorp/googlecompute"
      version = "~> 1.0"
    }
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = "~> 1.0"
    }
  }
}

build {
  name = "build-image"
  sources = [
    "source.amazon-ebs.ubuntu",
  ]

  provisioner "shell" {
    script = "./packer/scripts/01_install_dependencies.sh"
  }

  provisioner "shell" {
    environment_vars = [
      "APP_USER_GROUP=${var.APP_USER_GROUP}",
    ]
    script = "./packer/scripts/02_create_user_group.sh"
  }

  provisioner "shell" {
    environment_vars = [
      "DB_NAME=${var.DB_NAME}",
      "DB_USERNAME=${var.DB_USERNAME}",
      "DB_PASSWORD=${var.DB_PASSWORD}",
    ]
    script = "./packer/scripts/03_setup_database.sh"
  }

  provisioner "file" {
    source      = "./packer/webapp.zip"
    destination = "/tmp/webapp.zip"
  }

  provisioner "file" {
    source      = "./packer/systemd.service"
    destination = "/tmp/systemd.service"
  }

  provisioner "shell" {
    environment_vars = [
      "APP_USER_GROUP=${var.APP_USER_GROUP}",
      "DB_NAME=${var.DB_NAME}",
      "DB_USERNAME=${var.DB_USERNAME}",
      "DB_PASSWORD=${var.DB_PASSWORD}",
      "DB_HOST=${var.DB_HOST}",
      "DB_PORT=${var.DB_PORT}",
      "PORT=${var.PORT}",
      "NODE_ENV=${var.NODE_ENV}",
    ]
    script = "./packer/scripts/04_deploy_application.sh"
  }

  provisioner "shell" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y curl",
      "curl -O https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb",
      "sudo dpkg -i amazon-cloudwatch-agent.deb || sudo apt-get install -f -y",
      "sudo systemctl enable amazon-cloudwatch-agent",
      "sudo systemctl start amazon-cloudwatch-agent"
    ]
  }

  post-processor "manifest" {
    output     = "packer-manifest.json"
    strip_path = true
  }
}
