output "vpc_id" {
  value = aws_vpc.main.id
}

output "security_group_id" {
  value = aws_security_group.k3s_sg.id
}

output "k3s_node_public_ip" {
  value = aws_instance.k3s_node.public_ip
}

output "app_url" {
  value = "http://${aws_instance.k3s_node.public_ip}:30080"
}
