output "vpc_id"              { value = module.vpc.vpc_id }
output "vpc_cidr"            { value = var.vpc_cidr }
output "private_subnet_ids"  { value = module.vpc.private_subnets }
output "public_subnet_ids"   { value = module.vpc.public_subnets }
output "client_vpn_id"       { value = aws_ec2_client_vpn_endpoint.this.id }
output "vpn_client_cidr"     { value = var.vpn_client_cidr }
output "client_vpn_sg_id"    { value = aws_security_group.client_vpn.id }
output "client_vpn_endpoint_arn" { value = aws_ec2_client_vpn_endpoint.this.arn }
