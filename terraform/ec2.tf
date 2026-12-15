# Find the latest official Ubuntu 24.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# SSH Key Pair
resource "aws_key_pair" "main" {
  key_name   = "${var.project_name}-key"
  public_key = file(pathexpand(var.public_key_path))
}

# EC2 Instances
resource "aws_instance" "main" {
  for_each = {
    frontend = {
      subnet_id = aws_subnet.public.id
      sg_id     = aws_security_group.frontend.id
      public_ip = true
    }
    backend = {
      subnet_id = aws_subnet.private.id
      sg_id     = aws_security_group.backend.id
      public_ip = false
    }
    database = {
      subnet_id = aws_subnet.private.id
      sg_id     = aws_security_group.database.id
      public_ip = false
    }
  }

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = each.value.subnet_id
  vpc_security_group_ids      = [each.value.sg_id]
  associate_public_ip_address = each.value.public_ip
  key_name                    = aws_key_pair.main.key_name

  root_block_device {
    volume_size           = 12
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_tokens = "required"
  }

  credit_specification {
    cpu_credits = "standard"
  }

  tags = {
    Name    = "${var.project_name}-${each.key}"
    Project = var.project_name
  }
}
