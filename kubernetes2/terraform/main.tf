terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.112"
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.4.0"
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
  # 3 máquinas del cluster (IDs e IPs distintos de los de la práctica anterior)
  vms = {
    "k8s-master-damaris" = { vm_id = 104, ip = "172.16.90.154", rol = "master" }
    "k8s-w1-damaris"     = { vm_id = 105, ip = "172.16.90.155", rol = "worker" }
    "k8s-w2-damaris"     = { vm_id = 106, ip = "172.16.90.156", rol = "worker" }
  }
}

resource "proxmox_virtual_environment_vm" "k8s" {
  for_each = local.vms

  name      = each.key
  vm_id     = each.value.vm_id
  node_name = "pve"

  clone {
    vm_id = 500
  }

  # kubeadm necesita como mínimo 2 CPUs y ~1,7 GB de RAM
  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 2048
  }

  # La plantilla tiene solo ~4 GB: se agranda para poder instalar Kubernetes
  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 20
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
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

  started = true
}

# Genera el inventario de Ansible con las IPs de las máquinas creadas
resource "local_file" "inventario" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/inventario.tpl", {
    master  = { for n, v in local.vms : n => v.ip if v.rol == "master" }
    workers = { for n, v in local.vms : n => v.ip if v.rol == "worker" }
  })

  depends_on = [proxmox_virtual_environment_vm.k8s]
}

output "web" {
  value = "http://${local.vms["k8s-master-damaris"].ip}:30080"
}
