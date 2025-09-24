terraform {
  backend "remote" {
    organization = "devsecops-25"
    workspaces {
      name = "network"
    }
  }
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region  = var.region
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.1"

  name = "${var.name}-vpc"
  cidr = var.vpc_cidr

  azs             = var.azs
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets

  enable_nat_gateway = true
  single_nat_gateway = true

  public_subnet_tags  = { "kubernetes.io/role/elb" = "1" }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = "1" }

  tags = var.tags
}

resource "aws_security_group" "client_vpn" {
  name        = "${var.name}-client-vpn-sg"
  description = "Client VPN endpoint SG"
  vpc_id      = module.vpc.vpc_id
  tags        = var.vpn_tags
}

resource "aws_vpc_security_group_egress_rule" "vpn_all_egress" {
  security_group_id = aws_security_group.client_vpn.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "vpn_allow_vpc" {
  security_group_id = aws_security_group.client_vpn.id
  cidr_ipv4         = var.vpc_cidr
  ip_protocol       = "-1"
}

resource "aws_ec2_client_vpn_endpoint" "this" { 
  description            = "${var.name} client vpn"
  server_certificate_arn = var.vpn_server_cert_arn
  client_cidr_block      = var.vpn_client_cidr
  split_tunnel           = true
  vpc_id                 = module.vpc.vpc_id
  security_group_ids     = [aws_security_group.client_vpn.id]

  authentication_options {
    type                       = "certificate-authentication"
    root_certificate_chain_arn = var.vpn_client_root_ca_arn
  }

  connection_log_options { enabled = false }
  dns_servers = length(var.dns_servers) > 0 ? var.dns_servers : null
  tags        = var.tags
}

resource "aws_ec2_client_vpn_network_association" "a" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  subnet_id              = module.vpc.private_subnets[0]
}
resource "aws_ec2_client_vpn_network_association" "b" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  subnet_id              = module.vpc.private_subnets[1]
}

resource "aws_ec2_client_vpn_authorization_rule" "allow_all_vpc" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  target_network_cidr    = var.vpc_cidr
  authorize_all_groups   = true
}
