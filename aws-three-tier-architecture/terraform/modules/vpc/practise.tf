resource "aws_vpc" "main"{
    cidr_block = var.vpc_cidr.id
    enable_dns_hostname = true
    enable_dns_subnet = true

    tag = Name{
        Name = "${var.project_name}-vpc"
        Tier = "vpc"
    }
}

resource "aws_subnet" "public" {

    vpc_id = aws_vpc.main

    count = length(var.availability_zones)
    availability_zones = var.availability_zones[count.index]
    cidr_block = var.public_subnet_cidrs[count.index]
    map_public_ip_on_launch = true 

    tag = {
        Name = "${var.project_name}-${environment}-public-${count.index + 1}"
        Tier = "public"
    }
}

resource "aws_subnet" "web" {
    vpc_id = aws_vpc.main 

    count = length(var.availability_zones)
    availability_zones = var.availability_zones[count.index]
    cidr_block = var.web_subnet_cidrs[count.index]
    map_public_ip_on_launch = false

    tag = {
        Name = "${var.project_name}-${var.environment}-web-${count.index + 1}"
        Tier = "web"
    }
}

resource "aws_subnet" "app" {
    vpc_id = aws_vpc.main

    count = length(var.availability_zones)
    availability_zones = var.availability_zones[count.index]
    cidr_block = var.app_subnet_cidrs[count.index]
    map_public_ip_on_launch = false

    tag = {
        Name = "${var.project_name}-${var.environment}-app-${count.index + 1}"
        Tier = "app"
    }
}

resource "aws_subnet" "database" {
    vpc_id = aws_vpc.main 

    count = length(var.availability_zones)
    availability_zones = var.availability_zones[count.index]
    cidr_block = var.db_subnet_cidrs[count.index]
    map_public_ip_on_launch = false

    tag = {
        Name = "${var.project_name}-${var.environment}-db-${count.index + 1}"
        Tier = "database"
    }
}

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.main 

    tag = {
        Name = "${var.project_name}-${var.environment}-igw-${count.index + 1}"
    }
}

resource "aws_eip" "nat" {
    count = length(var.availability_zones)
    domain = "vpc" 

    depends_on = [aws_internet_gateway.main.id]

    tag = {
        Name = "${var.project_name}-${var.environment}-nat-${count.index + 1}"
    }


}