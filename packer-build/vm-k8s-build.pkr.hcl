build {
  sources = [
    "source.vmware-iso.${var.name}-packages-images"
  ]

  provisioner "shell" {
    scripts = [
      "scripts/k8s-apt-repo.sh",
      "scripts/node-packages.sh"
    ]
  }
}

build {
  sources = [
    "source.vmware-vmx.${var.name}-config-extras"
  ]

  provisioner "shell" {
    scripts = [
      "scripts/prepare-for-k8s.sh",
      "scripts/private-registry.sh",
      "scripts/node-extra-config.sh"
    ]
  }

  post-processor "shell-local" { 
    inline = [ 
      "bash -c 'rm -f ${var.artifacts_dir}/${var.name}.ova'",
      "ovftool ${var.builds_dir}/${source.name}/${var.name}.vmx ${var.artifacts_dir}/${var.name}.ova"
    ]
  }
}

