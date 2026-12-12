output "asg_name" {
  value = aws_autoscaling_group.app.name
}
output "instance_profile_name" {
  value = aws_iam_instance_profile.app.name
}
