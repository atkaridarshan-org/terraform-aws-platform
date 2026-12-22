module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = var.name
  kubernetes_version = var.kubernetes_version

  vpc_id                   = var.vpc_id
  subnet_ids               = var.private_subnet_ids
  control_plane_subnet_ids = var.control_plane_subnet_ids

  # Nodes use the private endpoint; the public one is only for the listed networks.
  endpoint_public_access       = true
  endpoint_public_access_cidrs = var.api_allowed_cidrs

  # Named admins only. Whoever creates the cluster gets no access from that alone.
  enable_cluster_creator_admin_permissions = false
  access_entries = {
    for name, arn in var.admin_principal_arns : name => {
      principal_arn = arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  iam_role_permissions_boundary = var.permissions_boundary_arn

  # No customer-managed KMS key: EKS already encrypts all Kubernetes API data with a key that AWS owns.
  create_kms_key    = false
  encryption_config = null

  cloudwatch_log_group_retention_in_days = 30

  addons = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
      # NetworkPolicies are silently ignored without this
      configuration_values = jsonencode({ enableNetworkPolicy = "true" })
    }
    metrics-server = {}
  }

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = var.node_instance_types

      min_size     = var.node_count.min
      desired_size = var.node_count.initial # only used at creation; the cluster autoscaler owns it afterwards
      max_size     = var.node_count.max

      block_device_mappings = {
        xvda = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = 30
            volume_type           = "gp3"
            encrypted             = true
            delete_on_termination = true
          }
        }
      }

      iam_role_permissions_boundary = var.permissions_boundary_arn
    }
  }
}

module "ebs_csi_role" {
  source                   = "../irsa-role"
  name                     = "${var.name}-ebs-csi"
  oidc_provider_arn        = module.eks.oidc_provider_arn
  namespace                = "kube-system"
  service_account          = "ebs-csi-controller-sa"
  managed_policy_arn       = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
  permissions_boundary_arn = var.permissions_boundary_arn
}

resource "aws_eks_addon" "ebs_csi" {
  cluster_name             = module.eks.cluster_name
  addon_name               = "aws-ebs-csi-driver"
  service_account_role_arn = module.ebs_csi_role.arn

  # its controller pods need nodes
  depends_on = [module.eks]
}
