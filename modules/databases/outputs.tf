output "db_address" { value = module.db.db_instance_endpoint }
output "db_port"    { value = module.db.db_instance_port }
output "db_sg_id"   { value = aws_security_group.db.id }

output "docdb_endpoint" { value = module.docdb.endpoint }
output "docdb_reader_endpoint" { value = module.docdb.reader_endpoint }