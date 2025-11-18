# VPC VARIABLES (Used in vpc.tf)
variable "cluster_name" {} # Used in locals and tags
variable "cidr_block" {}
variable "vpc_name" {}
variable "env" {}
variable "igw_name" {}

variable "public_subnet_count" {} # Previously pub-subnet-count
variable "public_subnet_cidrs" { # Previously pub-cidr-block
  type = list(string)
}
variable "public_subnet_azs" { # Previously pub-availability-zone
  type = list(string)
}
variable "public_subnet_name" {} # Previously pub-sub-name

variable "private_subnet" { # Used as object in vpc.tf
    type = object({
        count = number
        cidrs = list(string)
        azs = list(string)
        name = string
    })
}

variable "public_rt_name" {}
variable "private_rt_name" {}
variable "nat_eip_name" {} # Corrected from eip-name
variable "nat_gateway_name" {} # Corrected from ngw-name
variable "nat_gateway_id" {} # Used in aws_route_table.private_rt
# variable "eks-sg" {} # This variable is not used to define the SG name, which is derived from cluster_name in vpc.tf

# IAM VARIABLES (No changes required based on the provided snippets)
variable "is_eks_role_enabled" {
  type = bool
}
variable "is_eks_nodegroup_role_enabled" {
  type = bool
}

# EKS CLUSTER VARIABLES (Used in eks.tf)
variable "is_eks_enabled" {} # Corrected from is-eks-cluster-enabled
variable "cluster_version" {}
variable "endpoint_private_access" {}
variable "endpoint_public_access" {}

# EKS ADDONS
variable "addons" {
  type = list(object({
    name    = string
    version = string
  }))
}

# EKS NODE GROUPS VARIABLES
variable "ondemand_instance_types" {}
variable "spot_instance_types" {}

variable "desired_capacity_on_demand" {}
variable "min_capacity_on_demand" {}
variable "max_capacity_on_demand" {}

variable "desired_capacity_spot" {}
variable "min_capacity_spot" {}
variable "max_capacity_spot" {}