output "frontend_public_ip" {
  description = "Frontend public IP address"
  value       = aws_instance.main["frontend"].public_ip
}

output "frontend_private_ip" {
  description = "Frontend private IP address"
  value       = aws_instance.main["frontend"].private_ip
}

output "backend_private_ip" {
  description = "Backend private IP address"
  value       = aws_instance.main["backend"].private_ip
}

output "database_private_ip" {
  description = "Database private IP address"
  value       = aws_instance.main["database"].private_ip
}

output "vote_url" {
  value = "http://${aws_instance.main["frontend"].public_ip}"
}

output "result_url" {
  value = "http://${aws_instance.main["frontend"].public_ip}:8081"
}
