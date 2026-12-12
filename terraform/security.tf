# Frontend Security Group
resource "aws_security_group" "frontend" {
  name        = "${var.project_name}-frontend-sg"
  description = "Security group for frontend and bastion"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name    = "${var.project_name}-frontend-sg"
    Project = var.project_name
  }
}

# Backend Security Group
resource "aws_security_group" "backend" {
  name        = "${var.project_name}-backend-sg"
  description = "Security group for Redis and Worker"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name    = "${var.project_name}-backend-sg"
    Project = var.project_name
  }
}

# Database Security Group
resource "aws_security_group" "database" {
  name        = "${var.project_name}-database-sg"
  description = "Security group for PostgreSQL"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name    = "${var.project_name}-database-sg"
    Project = var.project_name
  }
}

# SSH from administrator
resource "aws_vpc_security_group_ingress_rule" "admin_ssh" {
  security_group_id = aws_security_group.frontend.id
  description       = "SSH from administrator"
  cidr_ipv4         = var.admin_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

# Public access to Vote and Result
resource "aws_vpc_security_group_ingress_rule" "frontend_http" {
  for_each = {
    vote   = 80
    result = 8081
  }

  security_group_id = aws_security_group.frontend.id
  description       = "Public access to ${each.key}"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = each.value
  to_port           = each.value
}

# SSH from bastion to private instances
resource "aws_vpc_security_group_ingress_rule" "private_ssh" {
  for_each = {
    backend  = aws_security_group.backend.id
    database = aws_security_group.database.id
  }

  security_group_id            = each.value
  referenced_security_group_id = aws_security_group.frontend.id
  description                  = "SSH from bastion"
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

# Redis access from frontend
resource "aws_vpc_security_group_ingress_rule" "redis" {
  security_group_id            = aws_security_group.backend.id
  referenced_security_group_id = aws_security_group.frontend.id
  description                  = "Redis access from Vote"
  ip_protocol                  = "tcp"
  from_port                    = 6379
  to_port                      = 6379
}

# PostgreSQL access from Worker and Result
resource "aws_vpc_security_group_ingress_rule" "postgres" {
  for_each = {
    frontend = aws_security_group.frontend.id
    backend  = aws_security_group.backend.id
  }

  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = each.value
  description                  = "PostgreSQL access from ${each.key}"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

# Allow outbound traffic
resource "aws_vpc_security_group_egress_rule" "outbound" {
  for_each = {
    frontend = aws_security_group.frontend.id
    backend  = aws_security_group.backend.id
    database = aws_security_group.database.id
  }

  security_group_id = each.value
  description       = "Allow outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}