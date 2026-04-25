variable "vpc_id" {}
variable "private_subnet_ids" {
  type = list(string)
}

variable "eks_security_group_id" {}

variable "db_password" {
  sensitive = true
}