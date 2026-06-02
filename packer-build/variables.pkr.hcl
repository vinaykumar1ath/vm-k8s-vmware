variable "name" {
  type    = string
  default = "vm-k8s"
}

variable "cpus" {
  type    = string
  default = "2"
}

variable "memory" {
  type    = string
  default = "2048"
}

variable "disk_size" {
  type    = string
  default = "8192"
}

variable "disk_size_server" {
  type    = string
  default = "12288"
}

variable "iso_urls" {
  type    = list(string)
  default = ["http://localhost:8080/debian-13.1.0-amd64-DVD-1.iso"]
}

variable "iso_checksum" {
  type    = string
  default = "fd941eefaff97349e81f82090c0b32eef7b96518e1361666052e11f39b02711d"
}

variable "builds_dir" {
  type = string
  default = "../builds"
}

variable "artifacts_dir" {
  type = string
  default = "../artifacts"
}
