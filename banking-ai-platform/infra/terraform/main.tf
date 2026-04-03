provider "aws" {
  region = "ap-south-1" # India region for Data Residency
}

terraform {
  backend "s3" {
    bucket = "omnibank-tf-state"
    key    = "prod/terraform.tfstate"
    region = "ap-south-1"
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.1.1"

  name = "banking-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = false
  one_nat_gateway_per_az = true
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "19.16.0"

  cluster_name    = "banking-ai-cluster"
  cluster_version = "1.27"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  eks_managed_node_groups = {
    standard = {
      min_size     = 3
      max_size     = 10
      desired_size = 5

      instance_types = ["m5.2xlarge"]
      capacity_type  = "ON_DEMAND"
    }
    
    ml_nodes = {
      min_size     = 2
      max_size     = 5
      desired_size = 2
      
      instance_types = ["g4dn.xlarge"] # GPU nodes for fast PyTorch embedding
      capacity_type  = "ON_DEMAND"
      
      labels = {
        workload_type = "machine_learning"
      }
    }
  }
}

resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "banking-redis"
  engine               = "redis"
  node_type            = "cache.m5.large"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  engine_version       = "7.0"
  port                 = 6379
  security_group_ids   = [module.vpc.default_security_group_id]
  subnet_group_name    = aws_elasticache_subnet_group.redis_subnet.name
}

resource "aws_elasticache_subnet_group" "redis_subnet" {
  name       = "banking-redis-subnet"
  subnet_ids = module.vpc.private_subnets
}

# PostgreSQL RDS
resource "aws_db_instance" "banking_db" {
  allocated_storage    = 100
  engine               = "postgres"
  engine_version       = "15.3"
  instance_class       = "db.r6g.large"
  db_name              = "banking"
  username             = "admin"
  password             = var.db_password # Injected from TF_VAR_db_password
  skip_final_snapshot  = true
  storage_encrypted    = true
  vpc_security_group_ids = [module.vpc.default_security_group_id]
  db_subnet_group_name = aws_db_subnet_group.db_subnet.name
}

resource "aws_db_subnet_group" "db_subnet" {
  name       = "banking-db-subnet"
  subnet_ids = module.vpc.private_subnets
}
