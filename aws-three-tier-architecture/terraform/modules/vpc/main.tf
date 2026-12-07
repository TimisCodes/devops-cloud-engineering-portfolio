resource "aws_vpc" "main" {

    cidr-block          = var.vpc_cidr 
    enable_dns_subnet   = true 
    enable_dns_hostname = true 

    tags = {
        Name = "${var.project_name}-${var.environment}-vpc"
    }
}

resource "aws_internet_gateway" "main"{
    vpc_id = aws_vpc.main.id 

    tag = {
        Name = "${var.project_name}-${var.environment}-igw"
    }
} 

resource "aws_subnet" "public"{
    count = length(var.availability_zones)
    vpc_id = aws_vpc.main.id 
    availability_zones = var.availability_zones[count.index]
    cidr_block = var.public_subnet_cidrs[count.index]
    map_public_ip_on_launch = true

    tag = {
        Name = "${var.project_name}-${var.environment}-public-${count.index + 1}" 
        Tier = "public"
    }
}

resource "aws_subnet" "web"{
    count = length(var.availability_zones)
    vpc_id = aws_vpc.main.id
    availability_zones = var.availability_zones[count.index]
    cidr_block = var.web_subnet_cidrs[count.index]
    map_public_ip_on_launch = false

    tag = {
        Name = "${var.project_name}-${var.environment}-web-${count.index + 1}"
        Tier = "web"
    }
}

resource "aws_subnet" "app" {
    count = length(availability_zones)
    vpc_id = aws_vpc.main.id
    availability_zones = var.availability_zones[count.index]
    cidr_block = var.app_subnet.cidrs[count.index] 
    map_public_ip_on_launch = false

    tag = {
        Name = "${var.project_name}-${var.environment}-app-${count.index +1}"
        Tier = "app"
    }
}

resource "aws_subnet" "database" {
    count = length(var.availability_zones)
    vpc_id = aws_vpc.main.id 
    availability_zones = var.availability_zones[count.index]
    cidr_blocks = var.db_subnet_cidrs[count.index]
    map_public_ip_on_launch = false

    tag = {
        Name = "${var.project_name}-${var.environment}-db-${count.index + 1}"
        Tier = "database"
    }
}

resource "aws_eip" "nat" {
    count = length(var.availability_zones)
    domain = "vpc"
    
    depends_on = [aws_internet_gateway.main]

    tag = { 
        Name = "${var.project_name}-${var.environment}-eip-nat${count.index + 1 }"
    }
}

resource "aws_nat_gateway" "eip-nat" {

}