variable "name" { 
    type = string 
    default = "eks"
}

variable "cluster_version" { 
    type = string
    default = "1.32" 
}
variable "node_instance_types" { 
    type = list(string) 
    default = ["t3.medium"] 
}
variable "desired_size" { 
    type = number 
    default = 2 
}
variable "min_size" {
    type = number 
    default = 0 
}
variable "max_size" { 
    type = number 
    default = 2 
}

variable "tags" { 
    type = map(string)
    default = {} 
}