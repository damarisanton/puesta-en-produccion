terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.112"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://172.16.90.200:8006/"
  api_token = var.proxmox_api_token
  insecure  = true
}

variable "proxmox_api_token" {
  type      = string
  sensitive = true
}

locals {
  vms = {
    BBDDDAMARIS = {
      vm_id    = 101
      hostname = "servidorBBDDDAMARIS"
      ip       = "172.16.90.151/24"
      package  = "python3-pip"
    }

    WEB2DAMARIS = {
      vm_id    = 102
      hostname = "servidorWebDAMARIS"
      ip       = "172.16.90.152/24"
      package  = "nginx"
    }

    WEB3DAMARIS = {
      vm_id    = 103
      hostname = "servidorWeb2DAMARIS"
      ip       = "172.16.90.153/24"
      package  = "apache2"
    }
  }
}

resource "proxmox_virtual_environment_vm" "ubuntu" {
  for_each = local.vms

  name      = each.key
  vm_id     = each.value.vm_id
  node_name = "pve"

  clone {
    vm_id = 500
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 1024
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = "172.16.90.2"
      }
    }

    user_account {
      username = "ubuntu"

      keys = [
        trimspace(file(pathexpand("~/.ssh/id_rsa.pub")))
      ]
    }
  }

  # Configurar el hostname e instalar el paquete correspondiente.
  # Solo WEB3 actualiza todos sus paquetes.
  provisioner "remote-exec" {
    inline = concat(
      [
        "sudo hostnamectl set-hostname ${each.value.hostname}",
        "sudo apt-get update"
      ],
      each.key == "WEB3DAMARIS" ? [
        "sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y"
      ] : [],
      [
        "sudo DEBIAN_FRONTEND=noninteractive apt-get install -y ${each.value.package}"
      ]
    )

    connection {
      type        = "ssh"
      user        = "ubuntu"
      host        = split("/", each.value.ip)[0]
      private_key = file(pathexpand("~/.ssh/id_rsa"))
      timeout     = "10m"
    }
  }

  started = true
}