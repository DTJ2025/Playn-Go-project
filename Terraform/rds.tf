
resource "aws_db_subnet_group" "dbsubnet" {
  name       = "${var.project}-dbsubnet"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  tags = { Name = "${var.project}-dbsubnet" }
}

resource "aws_security_group" "db_sg" {
  name   = "${var.project}-db-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    description      = "Postgres from web SG"
    from_port        = 5432
    to_port          = 5432
    protocol         = "tcp"
    security_groups  = [aws_security_group.web_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project}-db-sg" }
}

resource "aws_db_instance" "app_db" {
  identifier                 = "${var.project}-db"
  engine                     = "postgres"
  engine_version             = "16.3"
  instance_class             = "db.t4g.micro"
  username                   = var.db_username
  password                   = var.db_password
  allocated_storage          = 20
  db_subnet_group_name       = aws_db_subnet_group.dbsubnet.name
  vpc_security_group_ids     = [aws_security_group.db_sg.id]
  skip_final_snapshot        = true
  publicly_accessible        = false
  deletion_protection        = false
  backup_retention_period    = 1
  storage_encrypted          = true
  auto_minor_version_upgrade = true
  multi_az                   = false

  tags = { Name = "${var.project}-db" }
}


