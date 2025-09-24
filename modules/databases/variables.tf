variable "rds_db_name" {
  type    = string
  default = "myappdb"
}

variable "doc_db_namespace" {
  type = string
  default = "myapp"
}
variable "stage" {
  type = string
  default = "dev"
}
variable "doc_db_name" {
  type = string
  default = "docDB"
}

variable "tags" {
  type    = map(string)
  default = {}
}