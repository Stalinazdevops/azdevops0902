variable "env"                { type = string  default = "dev" }
variable "location"           { type = string  default = "eastus" }
variable "prefix"             { type = string  default = "fsaks" }
variable "acr_name"           { type = string }
variable "node_vm_size"       { type = string  default = "Standard_D2s_v3" }
variable "node_count"         { type = number  default = 2 }
variable "kubernetes_version" { type = string  default = "1.29.7" }
variable "aad_admin_group_ids"{ type = list(string) default = [] }
