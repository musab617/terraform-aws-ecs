output "app_url" {
  description = "Address of the app"
  value       = "http://${aws_lb.main.dns_name}"
}
