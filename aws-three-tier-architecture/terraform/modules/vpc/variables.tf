# VPC Module is where I build the network infrastructure of where all my AWS Resources would live in.

variable "vpc_cidr" {
    type = string
    default = "10.0.0.0/16"
}
variable "availability_zones" {
    type = string
    default = ["us-east-1a", "us-east-1b"]
}
variable "public_subnet_cidrs" {
    type = list(string)
    default = ["10.0.1.0/24", "10.0.2.0/24"]
}
variable "web_subnet_cidrs" {
    type = list(string)
    default = ["10.0.11.0/24", "10.0.12.0/24"]
}
variable "app_subnet_cidrs" {
    type = list(string)
    default = ["10.0.21.0/24", "10.0.22.0/24"]
}
variable "db_subnet_cidrs" {
    type = list(string)
    default = ["10.0.31.0/24", "10.0.32.0/24"]
}
variable "environment" {
    type = string 
    default = "prod"
}
variable "project-name" {
    type = string
    default = "aws-cloud-project"
}