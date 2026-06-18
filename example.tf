# Example usage of this module. Copy into your own root module and
# adjust variables as needed.

module "eks_cluster" {
  source = "../" # or git::https://github.com/vemuri-anurag/terraform-aws-eks-module.git

  cluster_name    = "production-platform"
  cluster_version = "1.29"
  environment     = "production"

  vpc_id     = "vpc-0123456789abcdef0"
  subnet_ids = ["subnet-aaa111", "subnet-bbb222", "subnet-ccc333"]

  node_groups = {
    general = {
      instance_types = ["m5.large"]
      min_size       = 3
      max_size       = 10
      desired_size   = 3
      capacity_type  = "ON_DEMAND"
    }
    spot_workers = {
      instance_types = ["m5.large", "m5a.large", "m5n.large"]
      min_size       = 0
      max_size       = 20
      desired_size   = 2
      capacity_type  = "SPOT"
    }
  }

  tags = {
    Team    = "platform-engineering"
    Project = "core-platform"
  }
}
