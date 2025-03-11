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
    "source.googlecompute.ubuntu",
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

  post-processor "manifest" {
    output     = "packer-manifest.json"
    strip_path = true
  }
}
