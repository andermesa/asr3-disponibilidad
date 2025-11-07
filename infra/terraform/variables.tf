variable "region" { default="us-east-1" }
variable "profile" { default="default" }
variable "ami_id" { default="ami-0fc5d935ebf8bc3bc" } # Ubuntu 22.04 us-east-1
variable "instance_type" { default="t3.small" }
variable "desired_capacity" { default=3 }
variable "db_instance_class" { default="db.t3.micro" }
variable "db_name" { default="ordersdb" }
variable "db_username" { default="orders" }
variable "db_password" { default="orderspass123!" }
variable "app_repository_url" { description="Git repo URL", type=string }
variable "branch" { default="main" }
