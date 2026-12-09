output "id_instancia" {
  value = aws_instance.instancia_elb[*].id
}

output "ip_publica" {
  value = aws_instance.instancia_elb[*].public_ip
}

output "disponibilidad" {
  value = aws_instance.instancia_elb[*].availability_zone
}

output "dns_alb" {
  value = aws_lb.mi_alb.dns_name
}