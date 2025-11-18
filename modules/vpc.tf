locals{
    cluster_name=var.cluster_name

}
resource "aws_vpc" "myvpc" {
    cidr_block = var.cidr_block
    instance_tenancy = "default"
    enable_dns_hostnames = true
    enable_dns_support = true
    tags = {
      Name=var.vpc_name
      Env=var.env 
    }
  
}

resource "aws_internet_gateway" "igw" {
    vpc_id=aws_vpc.myvpc.id
    tags={
        Name=var.igw_name
        Env=var.env
        "kubernetes.io/cluster/${local.cluster_name}"="owned"

    }
    depends_on = [ aws_vpc.myvpc ]
  
}
resource "aws_subnet" "public_subnet" {
    count = var.public_subnet_count
    vpc_id = aws_vpc.myvpc.id
    cidr_block=var.public_subnet_cidrs[count.index]
    availability_zone = var.public_subnet_azs[count.index]
    map_public_ip_on_launch = true
    tags={
        Name="$var.public_subnet_name-${count.index +1}"
        Env=var.env
        "kubernetes.io/cluster/${local.cluster_name}"="owned"
        "kubernetes.io/role/elb"="1"

    }
    depends_on = [ aws_vpc.myvpc ]   
}
resource "aws_subnet" "private_subnet" {
  count = var.private_subnet.count
  vpc_id=aws_vpc.myvpc.id
    cidr_block=var.private_subnet.cidrs[count.index]
    availability_zone=var.private_subnet.azs[count.index]
    map_public_ip_on_launch = false
    tags={
        Name="$var.private_subnet.name-${count.index+1}"
        Env=var.env
        "kubernetes.io/cluster/${local.cluster_name}"="owned"
        "kubernetes.io/role/internal-elb"="1"
    }
    depends_on = [ aws_vpc.myvpc ]

}
resource "aws_route_table" "public_rt" {
    vpc_id=aws_vpc.myvpc.id
    route={
        cidr_block="0.0.0.0/0"
        gateway_id=aws_internet_gateway.igw.id
    }
    tags={
        Name=var.public_rt_name
        Env=var.env

    }
    depends_on = [ aws_vpc.myvpc ]
}
resource "aws_route_table_association" "public_rt_assoc" {
    count = var.public_subnet_count
    subnet_id=aws_subnet.public_subnet[count.index].id
    route_table_id=aws_route_table.public_rt.id
  depends_on = [aws_vpc.myvpc, aws_subnet.public_subnet ]

}
resource "aws_eip" "nat_eip" {
    domain = "vpc"
    tags={
        Name=var.nat_eip_name
        Env=var.env

    }
    depends_on = [ aws_vpc.myvpc ] 
  
}
resource "aws_nat_gateway" "nat_gateway" {
    allocation_id = aws_eip.nat_eip.id
    subnet_id = aws_subnet.private_subnet[0].id
    tags={
        Name=var.nat_gateway_name
        Env=var.env

    }
    depends_on = [ aws_vpc.myvpc,aws_eip.nat_eip,aws_subnet.private_subnet ] 
}
resource "aws_route_table" "private_rt" {
    vpc_id=aws_vpc.myvpc.id
    route={
        cidr_block="0.0.0.0/0"
        nat_gateway_id=var.nat_gateway_id

    }
    tags={
        Name=var.private_rt_name
        Env=var.env


    }
    depends_on = [ aws_vpc.myvpc ]
}
resource "aws_route_table_association" "private_rt_assoc" {
    count = 3
    subnet_id=aws_subnet.private_subnet[count.index].id
    route_table_id=aws_route_table.private_rt.id
  depends_on = [aws_vpc.myvpc, aws_subnet.private_subnet ]
  
}
resource "aws_security_group" "eks-cluster-sg" {
  name        = "${var.cluster_name}-eks-cluster-sg"
  description = "Security group for EKS cluster"
  vpc_id      = aws_vpc.myvpc.id

  tags = {
    Name = "${var.cluster_name}-eks-cluster-sg"
    Env  = var.env
  }
  ingress = {
    from_port = 443
    to_port= 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  

    description = "Allow inbound HTTPS traffic"
  }
  egress = {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  
}