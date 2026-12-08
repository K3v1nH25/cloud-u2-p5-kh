provider "aws" {
  region = var.region
  
}

resource "aws_security_group" "sg_instancias" {
    name = "sg_instancia"
    description = "Security group para mi instancia de Terraform"
    vpc_id = "vpc-05bac191a325372b9"
}

resource "aws_security_group" "sg_efs" {
    name = "sg_efs"
    description = "Security group para mi EFS de Terraform"
    vpc_id = "vpc-05bac191a325372b9"
}

resource "aws_vpc_security_group_ingress_rule" "regla_entrada_sg_instancias" {
    security_group_id = aws_security_group.sg_instancias.id
    ip_protocol = "tcp"
    from_port = 22
    to_port = 22
    cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "all_trafic" {
    security_group_id = aws_security_group.sg_instancias.id
    ip_protocol = "-1"
    cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "regla_salida_instancia" {
    security_group_id = aws_security_group.sg_instancias.id
    ip_protocol = "tcp"
    from_port = 2049
    to_port = 2049
    referenced_security_group_id = aws_security_group.sg_efs.id
}

resource "aws_vpc_security_group_ingress_rule" "regla_entrada_efs" {
    security_group_id = aws_security_group.sg_efs.id
    ip_protocol = "tcp"
    from_port = 2049
    to_port = 2049
    referenced_security_group_id = aws_security_group.sg_instancias.id
}

resource "aws_instance" "instancia_elb" {
  count = var.instancias
  ami = var.ami_id
  instance_type = var.tipo_instancia
  key_name = var.clave_privada
  vpc_security_group_ids = [aws_security_group.sg_instancias.id]
  
  tags = {
    Name = "instancia-${count.index + 1}"
  }
  
}


