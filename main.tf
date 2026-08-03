provider "aws" {
  region = var.instance_region
  profile = "mt-playground"
}

resource "aws_vpc" "flask_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_internet_gateway" "flask_igw" {
  vpc_id = aws_vpc.flask_vpc.id
  tags   = { Name = "flask-igw" }
}

resource "aws_subnet" "flask_subnet" {
  vpc_id            = aws_vpc.flask_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = var.availability_zone
  tags              = { Name = "flask-subnet" }
}

resource "aws_route_table" "flask_rt" {
  vpc_id = aws_vpc.flask_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.flask_igw.id
  }
  tags = { Name = "flask-route-table" }
}

resource "aws_route_table_association" "flask_rta" {
  subnet_id      = aws_subnet.flask_subnet.id
  route_table_id = aws_route_table.flask_rt.id
}

resource "aws_security_group" "flask_sg" {
  name        = "flask_sg"
  description = "Allow traffic to Flask API"
  vpc_id      = aws_vpc.flask_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_key_pair" "deployer" {
  key_name   = "deployer-key"
  public_key = file("~/.ssh/ec2-deploy-key.pub")
}

resource "aws_instance" "flask_server" {
  ami                    = "ami-073130f74f5ffb161"
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.flask_subnet.id
  vpc_security_group_ids = [aws_security_group.flask_sg.id]
  key_name               = aws_key_pair.deployer.key_name

  user_data = file("${path.module}/install.sh")
  tags = { Name = "Adil-Flask-API" }
}

resource "aws_eip" "flask_eip" {
  instance = aws_instance.flask_server.id
  domain   = "vpc"
  depends_on = [aws_internet_gateway.flask_igw] 
  
  tags = { Name = "flask-static-ip" }
}

output "public_ip" {
  value       = aws_eip.flask_eip.public_ip
  description = "The permanent public Elastic IP of the EC2 instance"
}