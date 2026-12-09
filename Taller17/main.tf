provider "aws" {
  region = var.region
}

resource "aws_security_group" "sg_instancias" {
  name        = "sg_instancia"
  description = "Security group para mi instancia de Terraform"
  vpc_id      = "vpc-05bac191a325372b9"
}

resource "aws_security_group" "sg_efs" {
  name        = "sg_efs"
  description = "Security group para mi EFS de Terraform"
  vpc_id      = "vpc-05bac191a325372b9"
}

resource "aws_security_group" "sg_alb" {
  name        = "sg_alb"
  description = "Security group para mi ALB de Terraform"
  vpc_id      = "vpc-05bac191a325372b9"
}

# Permitir HTTP (80) hacia el ALB desde internet
resource "aws_vpc_security_group_ingress_rule" "alb_http_in" {
  security_group_id = aws_security_group.sg_alb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# Permitir todo el tráfico de salida desde el ALB
resource "aws_vpc_security_group_egress_rule" "alb_all_out" {
  security_group_id = aws_security_group.sg_alb.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Permitir HTTP (80) hacia las instancias desde el SG del ALB
resource "aws_vpc_security_group_ingress_rule" "regla_entrada_http" {
  security_group_id            = aws_security_group.sg_instancias.id
  referenced_security_group_id = aws_security_group.sg_alb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

# Permitir SSH (22) hacia las instancias
resource "aws_vpc_security_group_ingress_rule" "regla_entrada_sg_instancias" {
  security_group_id = aws_security_group.sg_instancias.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

# Permitir todo el tráfico de salida desde las instancias
resource "aws_vpc_security_group_egress_rule" "all_trafic" {
  security_group_id = aws_security_group.sg_instancias.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Reglas NFS (2049) entre instancias y EFS usando los IDs de Security Groups
resource "aws_vpc_security_group_egress_rule" "regla_salida_instancia" {
  security_group_id            = aws_security_group.sg_instancias.id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
  referenced_security_group_id = aws_security_group.sg_efs.id
}

resource "aws_vpc_security_group_ingress_rule" "regla_entrada_efs" {
  security_group_id            = aws_security_group.sg_efs.id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
  referenced_security_group_id = aws_security_group.sg_instancias.id
}

resource "aws_instance" "instancia_elb" {
  count                  = var.instancias
  ami                    = var.ami_id
  instance_type          = var.tipo_instancia
  key_name               = var.clave_privada
  vpc_security_group_ids = [aws_security_group.sg_instancias.id]

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd
    systemctl enable --now httpd

    IP=$(hostname -I)
    USUARIO=$(whoami)
    HOSTNAME=$(hostname)
    FECHA=$(date)

    cat > /var/www/html/index.html <<HTML
    <!DOCTYPE html>
    <html lang="es">
    <head>
    <meta charset="UTF-8">
    <title>Mi primera instancia EC2</title>
    </head>
    <body>
    <h1>Bienvenidos a AWS</h1>
    <h1>IP: $IP</h1>
    <h1>Usuario: $USUARIO</h1>
    <h1>Hostname: $HOSTNAME</h1>
    <h1>Fecha: $FECHA</h1>
    </body>
    </html>
    HTML
  EOF

  tags = {
    Name = "instancia-${count.index + 1}"
  }
}

resource "aws_lb" "mi_alb" {
  name               = "mi-alb-terraform"
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.sg_alb.id]
  subnets = [
    "subnet-04f681dbdb0b58ed3",
    "subnet-040f6627e8ed46121",
    "subnet-0f6aa410ea06b346e",
    "subnet-035d276e64ff8d507",
    "subnet-014b02598058ba472",
    "subnet-036dc8744f07e2ee8"
  ]

  tags = {
    Name = "mi-alb-terraform"
  }
}

resource "aws_alb_target_group" "mi-target-group" {
  name                          = "mi-target-group-terraform"
  port                          = 80
  protocol                      = "HTTP"
  protocol_version              = "HTTP1"
  target_type                   = "instance"
  vpc_id                        = "vpc-05bac191a325372b9"
  load_balancing_algorithm_type = "round_robin"

  health_check {
    enabled             = true
    protocol            = "HTTP"
    port                = 80
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }

  tags = {
    Name = "mi-target-group-terraform"
  }
}

resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  count            = var.instancias
  target_group_arn = aws_alb_target_group.mi-target-group.arn
  target_id        = aws_instance.instancia_elb[count.index].id
  port             = 80
}

resource "aws_lb_listener" "mi-listener" {
  load_balancer_arn = aws_lb.mi_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_alb_target_group.mi-target-group.arn
  }
}