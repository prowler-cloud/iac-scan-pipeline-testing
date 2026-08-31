# =============================================================================
# INTENTIONALLY MISCONFIGURED RESOURCES FOR PROWLER DEMO
# These resources contain security issues that Prowler will detect.
# =============================================================================

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# -----------------------------------------------------------------------------
# S3 Bucket — Missing: encryption, versioning, public access block, logging
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "data" {
  bucket = "${var.project_name}-${var.environment}-data"

  tags = {
    Name        = "${var.project_name}-data"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Security Group — SSH and RDP open to the world (0.0.0.0/0)
# -----------------------------------------------------------------------------

resource "aws_security_group" "web" {
  name        = "${var.project_name}-${var.environment}-web-sg"
  description = "Security group for web servers"

  ingress {
    description = "SSH from trusted networks"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "RDP from anywhere"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS outbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.allowed_egress_cidr]
  }

  tags = {
    Name        = "${var.project_name}-web-sg"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# EC2 Instance — IMDSv1 enabled (no metadata_options), unencrypted EBS
# -----------------------------------------------------------------------------

resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [aws_security_group.web.id]

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = false
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-web"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# RDS Instance — Publicly accessible, unencrypted, no backup, no deletion protection
# -----------------------------------------------------------------------------

resource "aws_db_instance" "database" {
  identifier     = "${var.project_name}-${var.environment}-db"
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = false

  db_name  = "appdb"
  username = "admin"
  # NOTE: Hardcoded password is an INTENTIONAL misconfiguration for this demo.
  # This is a throwaway value — never commit real credentials to source control.
  password = "insecure-password-123" # pragma: allowlist secret

  publicly_accessible     = true
  skip_final_snapshot     = true
  deletion_protection     = false
  backup_retention_period = 0

  tags = {
    Name        = "${var.project_name}-${var.environment}-db"
    Environment = var.environment
  }
}
