variable "region" {
  type = string
  default = "us-east-1"
}

variable "ami_id" {
  type = string
  default = "ami-03131b864b200af53"
}

variable "tipo_instancia" {
  type = string
  default = "t2.medium"
}

variable "clave_privada" {
  type = string
  default = "mi-primera-llaves-kh"
}

variable "instancias" {
  type = number
  default = 3
}
