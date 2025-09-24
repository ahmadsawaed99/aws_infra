terraform {
  backend "remote" {
    organization = "devsecops-25"
    workspaces {
      name = "databases"
    }
  }
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

data "terraform_remote_state" "network" {
  backend = "remote"

  config = {
    organization = "devsecops-25"   # your Terraform Cloud org
    workspaces = {
      name = "network"         # the workspace that holds VPC outputs
    }
  }
}

resource "aws_security_group" "db" {
  name        = "${var.rds_db_name}-sg"
  description = "Postgres access"
  vpc_id      = data.terraform_remote_state.network.outputs.vpc_id
  tags        = var.tags
}

resource "aws_vpc_security_group_ingress_rule" "from_vpc" {
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = data.terraform_remote_state.network.outputs.vpc_cidr
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
}

resource "aws_vpc_security_group_egress_rule" "db_all_egress" {
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.4"

  identifier = var.rds_db_name

  engine            = "postgres"
  engine_version    = "17.4"
  family            = "postgres17"  # Parameter group family must match engine major version
  instance_class    = "db.t3.micro" # Free tier eligible
  allocated_storage = 20

  db_name  = var.rds_db_name
  username = "postgres"
  manage_master_user_password = true
  port     = 5432

  multi_az            = false
  publicly_accessible = false  # recommended for security

  create_db_subnet_group = true
  db_subnet_group_name   = "${var.rds_db_name}-subnet-group"
  subnet_ids             = data.terraform_remote_state.network.outputs.private_subnet_ids

  vpc_security_group_ids = [aws_security_group.db.id]

  skip_final_snapshot = true
}

module "docdb" {
  source  = "cloudposse/documentdb-cluster/aws"
  version = "~> 0.30.2" # pin a version

  # naming
  namespace = var.doc_db_namespace
  stage     = var.stage
  name      = var.doc_db_name
  cluster_family = "docdb5.0"

  # cluster + instances
  cluster_size    = 2
  engine_version  = "5.0.0"       # pick what you need
  instance_class  = "db.r5.large" # or db.t3.medium for small
  subnet_ids = data.terraform_remote_state.network.outputs.private_subnet_ids

  # networking (private)
  vpc_id                       = data.terraform_remote_state.network.outputs.vpc_id
#   allowed_cidr_blocks          = [data.terraform_remote_state.network.outputs.vpn_client_cidr , data.terraform_remote_state.network.vpn_client_cidr] # allow via Client VPN
  apply_immediately            = true
  deletion_protection          = true
  allowed_cidr_blocks = [data.terraform_remote_state.network.outputs.vpc_cidr]
  # auth (demo only — move to Secrets Manager in prod)
  master_username = "docdbadmin"
  manage_master_user_password = true
}