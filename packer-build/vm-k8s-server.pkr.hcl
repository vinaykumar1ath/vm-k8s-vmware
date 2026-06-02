source "vmware-iso" "vm-k8s-server-packages" {

  boot_command = [
        "<esc>",
        "//install.amd/vmlinuz",
        " initrd=/install.amd/initrd.gz",
        " auto=true",
        " priority=critical",
        " url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed-server.cfg --- quiet",
        "<enter>"
  ]

  boot_key_interval = "1ms"
  boot_wait             = "5s"
  communicator          = "ssh"
  vm_name               = "${var.name}"
  firmware		= "bios"
  cpus                  = "${var.cpus}"
  memory                = "${var.memory}"
  disk_size             = "${var.disk_size_server}"
  iso_urls              = "${var.iso_urls}"
  iso_checksum		= "${var.iso_checksum}"
  headless              = false
  http_directory        = "packer-file-server"
  ssh_username          = "server"
  ssh_password          = "server"
  ssh_port              = 22
  ssh_timeout           = "3600s"
  vnc_disable_password  = true
  vnc_bind_address      = "127.0.0.1"
  network_adapter_type  = "e1000"
  guest_os_type         = "debian13-64"
  version               = 19
  tools_mode		= "upload"
  tools_upload_flavor   = "linux"
  vmx_data_post         = {
                          "cleanShutdown": "true",
                          "softPowerOff": "true"
  }
  output_directory      = "${var.builds_dir}/${source.name}"
  shutdown_command      = "echo 'server' | sudo -S shutdown -P now"
}

source "vmware-vmx" "vm-k8s-server-config-extras" {
  source_path         = "${var.builds_dir}/${var.name}-server-packages/${var.name}.vmx"
  vm_name             = "${var.name}"
  communicator        = "ssh"
  http_directory      = "packer-file-server"
  ssh_username        = "server"
  ssh_password        = "server"
  ssh_port            = 22
  ssh_timeout         = "3600s"
  headless            = false
  tools_mode          = "upload"
  tools_upload_flavor = "linux"
  linked              = false
  vmx_data = {
    "displayName" : "${source.name}"
  }
  shutdown_command = "echo 'server' | sudo -S shutdown -P now"
  output_directory = "${var.builds_dir}/${source.name}"
}

source "vmware-vmx" "vm-k8s-server-config-extras-duplicate" {
  source_path         = "${var.builds_dir}/${var.name}-server-config-extras/${var.name}.vmx"
  vm_name             = "${var.name}"
  communicator        = "ssh"
  ssh_username        = "server"
  ssh_password        = "server"
  ssh_port            = 22
  ssh_timeout         = "3600s"
  headless            = false
  tools_mode          = "upload"
  tools_upload_flavor = "linux"
  linked              = false
  vmx_data = {
    "displayName" : "${source.name}"
  }
  shutdown_command = "echo 'server' | sudo -S shutdown -P now"
  output_directory = "${var.builds_dir}/${source.name}"
}

