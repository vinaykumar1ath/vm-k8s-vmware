build {
  sources = [
    "source.vmware-iso.${var.name}-server-packages"
  ]

  provisioner "shell" {
    scripts = [
      "scripts/k8s-apt-repo.sh",
      "scripts/server-packages.sh"
    ]
  }
}

build {
  sources = [
    "source.vmware-vmx.${var.name}-server-config-extras"
  ]

  provisioner "file" {
    source = "../cluster-config.yaml"
    destination = "/tmp/cluster-config.yaml"
  }

  provisioner "file" {
    source = "./.ssh-private-key"
    destination = "/tmp/.ssh-private-key"
  }

  provisioner "shell" {
    scripts = [
      "scripts/ssh-private-key-config.sh",
      "scripts/private-registry.sh",
      "scripts/server-extra-config.sh"
    ]
  }

  post-processor "shell-local" {
    inline = [
      "bash -c 'rm -f ${var.artifacts_dir}/${var.name}-server.ova'",
      "ovftool ${var.builds_dir}/${source.name}/${var.name}.vmx ${var.artifacts_dir}/${var.name}-server.ova"
    ]
  }
}