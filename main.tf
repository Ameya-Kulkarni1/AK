# Step 1: Specify the Terraform provider
provider "aws" {
  region = "us-east-1"       # Change region if needed
}

# Step 2: Create a key pair (optional if you already have one)
resource "aws_key_pair" "my_key" {
  key_name   = "my-key"
  public_key = file("~/.ssh/id_rsa.pub")  # path to your public SSH key
}

# Step 3: Create a security group
resource "aws_security_group" "allow_ssh" {
  name        = "allow_ssh"
  description = "Allow SSH inbound traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # allow SSH from anywhere (use cautiously!)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Step 4: Launch an EC2 instance
resource "aws_instance" "my_instance" {
  ami           = "ami-0c55b159cbfafe1f0"  # Example Amazon Linux 2 AMI (update as per region)
  instance_type = "t2.micro"

  key_name      = aws_key_pair.my_key.key_name
  security_groups = [aws_security_group.allow_ssh.name]

  tags = {
    Name = "MyTerraformInstance"
  }
}

# Step 5: Output the instance's public IP
output "instance_public_ip" {
  value = aws_instance.my_instance.public_ip
}
