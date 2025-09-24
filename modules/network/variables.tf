variable "name" {
  type    = string
  default = "myapp"
}
variable "region" {
  type    = string
  default = "us-east-1"
}
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "azs" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}
variable "public_subnets" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}
variable "private_subnets" {
  type    = list(string)
  default = ["10.0.3.0/24", "10.0.4.0/24"]
}

# Client VPN
variable "vpn_client_cidr" {
  type    = string
  default = "10.20.0.0/22"
} # must not overlap VPC
variable "vpn_server_cert_arn" {
  type    = string
  default = "arn:aws:acm:us-east-1:202533509413:certificate/28d65e4b-77fe-4afc-938d-a19ffa7d8d84"
} # ACM server cert
variable "vpn_client_root_ca_arn" {
  type    = string
  default = "arn:aws:acm:us-east-1:202533509413:certificate/9736772a-ef02-442e-968a-97e549261fd5"
} # ACM client root CA
variable "dns_servers" {
  type    = list(string)
  default = ["10.0.0.2", "8.8.8.8"]
}

variable "tags" {
  type    = map(string)
  default = {}
}
variable "vpn_tags" {
  type    = map(string)
  default = { Name:"myapp-client-vpn" }
}