provider "aws" {
    region = "us-east-1"
}

#creamos el security group
resource "aws_security_group" "mi_sg_efs_instancias-14" {
    name        = "mi-security-group-terraform-efs-instancias"
    description = "Security group para mi instancia de Terraform"
    vpc_id      = "vpc-05bac191a325372b9" 
}

#Creamos el security group
resource "aws_security_group" "mi_sg_efs-14" {
    name        = "mi-security-group-terraform-efs"
    description = "Security group para mi EFS de Terraform"
    vpc_id      = "vpc-05bac191a325372b9"

}

#REGLAS DE ENTRADA SG INSTANCIAS

#Entrada
#Entrada SSH
resource "aws_vpc_security_group_ingress_rule" "regla_entrada_sg_instancias" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
    ip_protocol       = "tcp"
    from_port         = 22
    to_port           = 22
    cidr_ipv4         = "0.0.0.0/0"
}

#Salida
#Salida a EFS 2049
resource "aws_vpc_security_group_egress_rule" "salida_efs" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
    ip_protocol       = "tcp"
    from_port         = 2049
    to_port           = 2049
    #Destino
    referenced_security_group_id = aws_security_group.mi_sg_efs-14.id
}

#Salida a Internet all trafic
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
    ip_protocol       = "-1"
    #Destino
    cidr_ipv4         = "0.0.0.0/0"
}


#Regla de sg EFS
#Entrada
#Regla de entrada EFS 2049
resource "aws_vpc_security_group_ingress_rule" "regla_entrada_efs" {   
    security_group_id = aws_security_group.mi_sg_efs-14.id
    ip_protocol       = "tcp"
    from_port         = 2049
    to_port           = 2049
    #Origen
    referenced_security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
}

#Salida
#No se requiere reglas de salida

resource "aws_instance" "instancias_efs" {
  count                       = var.cantidad_instancias
  ami                         = var.ami_id
  instance_type               = var.tipo_instancia
  key_name                    = var.key_name
  subnet_id                   = "subnet-014b02598058ba472"
  vpc_security_group_ids      = [aws_security_group.mi_sg_efs_instancias-14.id]
  associate_public_ip_address = true

  tags = {
    Name = "instancia-efs-kh-${count.index + 1}"
  }
}

resource "aws_efs_file_system" "mi_efs" {
  creation_token = "mi-efs-terraform"
  performance_mode = "generalPurpose"
  tags = {
    Name = "mi-efs-terraform"
  }
}