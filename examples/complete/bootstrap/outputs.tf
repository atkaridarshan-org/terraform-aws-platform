output "state_bucket" {
  description = "Value of bucket in backend.hcl"
  value       = aws_s3_bucket.state.id
}
