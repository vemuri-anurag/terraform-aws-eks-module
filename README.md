# Terraform AWS EKS Cluster Module

A reusable Terraform module for provisioning a production-ready Amazon EKS cluster, including managed node groups, IAM roles, and an optional IRSA (IAM Roles for Service Accounts) role for the Kubernetes Cluster Autoscaler.

## Why this module exists

This is a simplified, self-contained version of the kind of EKS provisioning module I've built and maintained in production, most recently at FanDuel, where I owned the Kubernetes platform lifecycle on EKS end-to-end. The original modules supported a high-traffic, regulated betting platform handling millions of concurrent users during peak events. This example focuses on the same core design principles, applied to a clean, shareable scenario:

- **Reusability** — the module takes a small set of inputs and produces a consistent, standardised cluster setup, so the same module can be used across dev, staging, and production environments without duplicating code.
- **Sensible defaults with override flexibility** — node group sizing, instance types, and capacity type (on-demand vs spot) are all configurable per environment.
- **Least-privilege IAM** — separate roles for the cluster control plane and node groups, each scoped to only the AWS managed policies they actually need.
- **Autoscaler-friendly** — node group `desired_size` is excluded from Terraform's change detection via `lifecycle.ignore_changes`, so the Kubernetes Cluster Autoscaler (or Karpenter) can scale nodes without Terraform reverting that change on the next `plan`/`apply`. This is a real-world lesson learned from running autoscaling clusters in production — without this, Terraform and the autoscaler fight each other.
- **Control plane logging enabled by default** — all five EKS log types are enabled, since audit and troubleshooting visibility matters from day one, not as an afterthought.

## Usage

See [`example.tf`](./example.tf) for a complete usage example. At a minimum, you need:

```hcl
module "eks_cluster" {
  source = "git::https://github.com/vemuri-anurag/terraform-aws-eks-module.git"

  cluster_name = "my-cluster"
  environment  = "production"
  vpc_id       = "vpc-xxxxxxxx"
  subnet_ids   = ["subnet-aaa", "subnet-bbb", "subnet-ccc"]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `cluster_name` | Name of the EKS cluster | `string` | n/a | yes |
| `cluster_version` | Kubernetes version | `string` | `"1.29"` | no |
| `vpc_id` | VPC ID for the cluster | `string` | n/a | yes |
| `subnet_ids` | Subnet IDs for cluster and nodes | `list(string)` | n/a | yes |
| `environment` | Environment name (`dev`, `staging`, `production`) | `string` | n/a | yes |
| `node_groups` | Map of node group configurations | `map(object)` | single default group | no |
| `enable_cluster_autoscaler_irsa` | Create IRSA role for Cluster Autoscaler | `bool` | `true` | no |
| `tags` | Tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `cluster_id` | EKS cluster ID |
| `cluster_endpoint` | Cluster API server endpoint |
| `cluster_certificate_authority_data` | Base64-encoded CA data for `kubectl` auth |
| `cluster_oidc_issuer_url` | OIDC issuer URL, used for further IRSA roles |
| `node_group_role_arn` | IAM role ARN used by node groups |
| `cluster_autoscaler_role_arn` | IRSA role ARN for the Cluster Autoscaler, if enabled |

## What this doesn't cover (by design)

To keep this example focused and readable, it deliberately omits things a real production setup would also need: VPC/subnet provisioning (assumed to already exist), `aws-auth` ConfigMap management for cluster access, add-on management (CoreDNS, kube-proxy, VPC CNI versions), and Helm-based installation of the Cluster Autoscaler itself (the IRSA role is provisioned here, but installing the autoscaler deployment is a separate step, typically via the Helm chart in my [k8s-helm-chart-example](https://github.com/vemuri-anurag/k8s-helm-chart-example) repository).

## Requirements

- Terraform >= 1.6.0
- AWS provider ~> 5.0
