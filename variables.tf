variable "region"{
    description = "The AWS region"
    type        = string
    default     = "us-east-1"
}

variable "ami_id" {
    description = "The AMI ID to use for the instance"
    type        = string
    default     = "ami-0aacbf72109c53c0c" 
}

variable "tipo_instancia" {
    description = "The instance type to use for the EC2 instance"
    type        = string
    default     = "t2.micro"
}

variable "key_name" {
    description = "The name of the key pair to use for the instance"
    type        = string
    default     = "mi-primera-llaves-kh" 
}

variable "cantidad_instancias" {
    description = "The number of instances to create"
    type        = number
    default     = 2
}
