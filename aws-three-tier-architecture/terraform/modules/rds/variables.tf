variable "project_name" { 
    type = string 
    }
variable "db_name" { 
    type = string 
    }
variable "db_username" { 
    type = string 
    }
variable "db_instance_class" { 
    type = string 
    }
variable "db_allocated_storage" { 
    type = number 
    }
variable "db_backup_retention_period" { 
    type = number 
    }
variable "db_deletion_protection" { 
    type = bool 
    }
variable "db_subnet_ids" { 
    type = list(string) 
    }
variable "rds_security_group_id" { 
    type = string 
    }
