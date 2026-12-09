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

    depends_on = [aws_internet_gateway.main]

    tag = {
        Name = "${var.project_name}-${var.environment}-nat-${count.index + 1}"
    }

}

resource "aws_nat_gateway" "main" {
    count = length(var.availability_zones)
    vpc_id = aws_vpc.main.id 
    allocation_id = aws_eip.nat[count.index].id
    subnet_id = aws_subnet.public[count.index].id 
}

resource "aws_route_table" "public" {
    vpc_id = aws_vpc.main.id 

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
}

resource "aws_route_table_assiociation" "public" {
    count = length(var.availability_zones)
    subnet_id = aws_subnet.public[count.index].id
    route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "web" {
    count = length(var.availability_zones)
    vpc_id = aws_vpc.main.id 

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.main[count.index].id
    }
}

resource "aws_route_table_assiociation" "web" {
    count = length(var.availability_zones)
    subnet_id = aws_subnet.web[count.index].id
    route_table_id = aws_route_table.web[count.index].id
}

resource "aws_route_table" "app" {
    count = length(var.availability_zones)
    vpc_id = aws_vpc.main.id 

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.main[count.index].id
    }
}

resource "aws_route_table_assiociation" "app" {
    count = length(var.availability_zones)
    subnet_id = aws_subnet.app[count.index].id
    route_table_id = aws_route_table.app[count.index].id
}

# Database 

resource "aws_route_table" "database" {
    count = length(var.availability_zones)
    vpc_id = aws_vpc.main.id      
}

resource "aws_route_table_assiociation" "app" {
    count = length(var.availability_zones)
    subnet_id = aws_subnet.database[count.index].id
    route_table_id = aws_route_table.database[count.index].id
}
