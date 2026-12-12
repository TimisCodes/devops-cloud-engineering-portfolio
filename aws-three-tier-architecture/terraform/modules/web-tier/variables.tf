variable "project_name" { 
    type = string 
    }
variable "environment" { 
    type = string 
    }
variable "instance_type" { 
    type = string 
    }
variable "subnet_ids" { 
    type = list(string) 
    }
variable "web_security_group_id" { 
    type = string 
    }
variable "target_group_arn" { 
    type = string 
    }
variable "internal_alb_dns" { 
    type = string 
    }
variable "min_size" { 
    type = number 
    }
variable "desired_capacity" { 
    type = number 
    }
variable "max_size" { 
    type = number 
    }
