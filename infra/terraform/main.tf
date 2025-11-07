terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } }
}
provider "aws" { region = var.region, profile = var.profile }
data "aws_default_vpc" "default" {}
data "aws_subnets" "default_public" { filter { name = "vpc-id" values = [data.aws_default_vpc.default.id] } }

resource "aws_security_group" "alb_sg" {
  name="asr3-alb-sg"; vpc_id=data.aws_default_vpc.default.id
  ingress { from_port=80, to_port=80, protocol="tcp", cidr_blocks=["0.0.0.0/0"] }
  egress { from_port=0, to_port=0, protocol="-1", cidr_blocks=["0.0.0.0/0"] }
}
resource "aws_security_group" "app_sg" {
  name="asr3-app-sg"; vpc_id=data.aws_default_vpc.default.id
  ingress { from_port=8080, to_port=8080, protocol="tcp", security_groups=[aws_security_group.alb_sg.id] }
  egress { from_port=0, to_port=0, protocol="-1", cidr_blocks=["0.0.0.0/0"] }
}
resource "aws_security_group" "rds_sg" {
  name="asr3-rds-sg"; vpc_id=data.aws_default_vpc.default.id
  ingress { from_port=5432, to_port=5432, protocol="tcp", security_groups=[aws_security_group.app_sg.id] }
  egress { from_port=0, to_port=0, protocol="-1", cidr_blocks=["0.0.0.0/0"] }
}
resource "aws_db_subnet_group" "this" { name="asr3-db-subnets", subnet_ids=data.aws_subnets.default_public.ids }
resource "aws_db_instance" "postgres" {
  identifier="asr3-postgres"; allocated_storage=20; engine="postgres"; engine_version="15.5"
  instance_class=var.db_instance_class; username=var.db_username; password=var.db_password
  db_subnet_group_name=aws_db_subnet_group.this.name; vpc_security_group_ids=[aws_security_group.rds_sg.id]
  publicly_accessible=true; skip_final_snapshot=true; deletion_protection=false
}

data "aws_iam_policy_document" "ec2_assume" {
  statement { actions=["sts:AssumeRole"]; principals { type="Service", identifiers=["ec2.amazonaws.com"] } }
}
resource "aws_iam_role" "ec2_role" { name="asr3-ec2-role", assume_role_policy=data.aws_iam_policy_document.ec2_assume.json }
resource "aws_iam_role_policy_attachment" "cw" { role=aws_iam_role.ec2_role.name, policy_arn="arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy" }
resource "aws_iam_instance_profile" "profile" { name="asr3-ec2-profile", role=aws_iam_role.ec2_role.name }

resource "aws_launch_template" "app" {
  name_prefix="asr3-app-lt-"; image_id=var.ami_id; instance_type=var.instance_type
  iam_instance_profile { name=aws_iam_instance_profile.profile.name }
  vpc_security_group_ids=[aws_security_group.app_sg.id]
  user_data=base64encode(templatefile("${path.module}/user_data.sh", {
    repo_url=var.app_repository_url, branch=var.branch,
    db_endpoint=aws_db_instance.postgres.address, db_name=var.db_name,
    db_username=var.db_username, db_password=var.db_password
  }))
}

resource "aws_lb_target_group" "tg" {
  name="asr3-tg"; port=8080; protocol="HTTP"; vpc_id=data.aws_default_vpc.default.id
  health_check { path="/health-check"; port="8080" }
}
resource "aws_lb" "alb" { name="asr3-alb"; load_balancer_type="application"; security_groups=[aws_security_group.alb_sg.id]; subnets=data.aws_subnets.default_public.ids }
resource "aws_lb_listener" "http" {
  load_balancer_arn=aws_lb.alb.arn; port=80; protocol="HTTP"
  default_action { type="forward", target_group_arn=aws_lb_target_group.tg.arn }
}

resource "aws_autoscaling_group" "asg" {
  name="asr3-asg"; desired_capacity=var.desired_capacity; max_size=6; min_size=3
  vpc_zone_identifier=data.aws_subnets.default_public.ids
  health_check_type="ELB"; health_check_grace_period=120
  launch_template { id=aws_launch_template.app.id, version="$Latest" }
  target_group_arns=[aws_lb_target_group.tg.arn]
}

output "alb_dns_name" { value=aws_lb.alb.dns_name }
output "db_endpoint" { value=aws_db_instance.postgres.address }
