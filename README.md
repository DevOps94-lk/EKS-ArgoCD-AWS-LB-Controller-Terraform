# 🚀 AWS EKS Cluster with ArgoCD, Prometheus, and AWS LB Controller - Terraform

[![LinkedIn](https://img.shields.io/badge/Connect%20with%20me%20on-LinkedIn-blue.svg)](https://www.linkedin.com/in/aman-devops/)
[![Discord](https://img.shields.io/badge/Discord-7289DA?style=for-the-badge&logo=discord&logoColor=white)](https://discord.com/invite/jdzF8kTtw2)
[![AWS](https://img.shields.io/badge/AWS-%F0%9F%9B%A1-orange)](https://aws.amazon.com)
[![Terraform](https://img.shields.io/badge/Terraform-%E2%9C%A8-lightgrey)](https://www.terraform.io)

A **production-ready Terraform project** for deploying a secure, highly available AWS EKS cluster with ArgoCD, Prometheus, Grafana, and AWS Load Balancer Controller on private infrastructure.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Security Features](#security-features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Deployment](#deployment)
- [Verification](#verification)
- [Troubleshooting](#troubleshooting)
- [Cost Optimization](#cost-optimization)
- [Contributing](#contributing)

---

## 🌟 Overview

This Terraform project automates the deployment of a **private, secure EKS cluster** on AWS with:

- ✅ **Private VPC** with public/private subnets across 3 AZs
- ✅ **EKS Cluster** with mixed capacity (On-Demand + Spot instances)
- ✅ **ArgoCD** for GitOps-based deployments
- ✅ **Prometheus + Grafana** for monitoring
- ✅ **AWS Load Balancer Controller** for ingress management
- ✅ **Pod Security Standards** for container isolation
- ✅ **RBAC** for fine-grained access control
- ✅ **Network Policies** for zero-trust networking
- ✅ **Pod Disruption Budgets** for high availability

### Production-Ready Features

| Feature | Status | Details |
|---------|--------|---------|
| Private API Endpoint | ✅ | Only accessible from private network |
| Private Services | ✅ | ArgoCD, Prometheus, Grafana on private Ingress |
| Security Standards | ✅ | Pod Security Standards (replaces deprecated PSP) |
| RBAC | ✅ | Developer, admin, and service-specific roles |
| Network Policies | ✅ | Zero-trust networking with allow rules |
| Resource Limits | ✅ | Requests/limits on all pods + quotas per namespace |
| High Availability | ✅ | Pod Disruption Budgets for critical services |
| Cost Optimized | ✅ | Mixed On-Demand + Spot instances |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    AWS Account (us-east-2)              │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌───────────────────────────────────────────────────┐  │
│  │  VPC: 10.16.0.0/16 (3 Availability Zones)        │  │
│  │                                                   │  │
│  │  ┌─ Public Subnets (3x)                          │  │
│  │  │  ├─ NAT Gateway (High Availability)           │  │
│  │  │  └─ Public Route Table                        │  │
│  │  │                                                │  │
│  │  └─ Private Subnets (3x)                         │  │
│  │     ├─ EKS Control Plane (AWS Managed)          │  │
│  │     │  └─ Endpoint: Private-Only Access         │  │
│  │     │                                             │  │
│  │     ├─ Worker Nodes                             │  │
│  │     │  ├─ On-Demand: 1-5 t3a.medium             │  │
│  │     │  └─ Spot: 1-10 mixed instances            │  │
│  │     │                                             │  │
│  │     └─ Kubernetes Namespaces                    │  │
│  │        ├─ argocd (GitOps)                       │  │
│  │        ├─ prometheus (Monitoring)               │  │
│  │        ├─ aws-loadbalancer-controller           │  │
│  │        └─ default, kube-system                  │  │
│  │                                                   │  │
│  └───────────────────────────────────────────────────┘  │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

---

## 🔒 Security Features

### API Endpoint
- **Private-Only Access**: Disabled public API endpoint
- **Access Methods**: VPN, bastion host, AWS Systems Manager Session Manager

### Service Security
- **Private Ingress**: ArgoCD, Prometheus, Grafana on internal ALB
- **Zero Public IPs**: All services behind private load balancer
- **Ingress Controller**: AWS Load Balancer Controller for ALB/NLB management

### Pod Security
- **Pod Security Standards**: `restricted` for sensitive, `baseline` for flexible namespaces
- **Resource Limits**: Min/max CPU and memory per container
- **Resource Quotas**: Namespace-level resource boundaries

### Access Control
- **RBAC Roles**:
  - `developer-readonly`: Read-only pod and deployment access
  - `eks-admin-restricted`: Full read, selective write
  - `argocd-admin`: ArgoCD-specific permissions
  - `prometheus-monitoring`: Metrics scraping permissions

### Network Security
- **Network Policies**: Default deny + explicit allow rules
- **Zero-Trust Networking**: Lateral movement prevention
- **DNS Access**: Only allowed to kube-system CoreDNS
- **Service-to-Service**: Controlled via network policies

### High Availability
- **Pod Disruption Budgets**: Min availability during disruptions
  - ArgoCD: 1 minimum
  - Prometheus: 2 minimum
  - Grafana: 1 minimum
  - LB Controller: 2 minimum
- **Multi-AZ Deployment**: 3 AZs for fault tolerance

---

## 📋 Prerequisites

### Required Tools
- **Terraform** >= 1.13.3
- **AWS CLI** >= 2.0
- **kubectl** >= 1.27
- **Helm** >= 3.10

### AWS Account Requirements
- AWS account with appropriate IAM permissions
- VPC with available CIDR block (10.16.0.0/16 by default)
- EC2 instance for bastion/deployment host (optional but recommended)

### Configuration
```bash
# Configure AWS CLI
aws configure

# Verify credentials
aws sts get-caller-identity
```

---

## 🚀 Quick Start

### 1. Clone Repository
```bash
git clone <repository-url>
cd EKS-ArgoCD-AWS-LB-Controller-Terraform-master
```

### 2. Review Variables
```bash
cat variables.tfvars
# Modify if needed for your environment
```

### 3. Deploy Infrastructure

**Step 1: VPC and EC2**
```bash
cd vpc-ec2
terraform init
terraform validate
terraform plan -var-file=../variables.tfvars
terraform apply -var-file=../variables.tfvars
cd ..
```

**Step 2: EKS Cluster and Tools**
```bash
cd eks
terraform init
terraform validate
terraform plan -var-file=../variables.tfvars
terraform apply -var-file=../variables.tfvars
cd ..
```

### 4. Configure kubectl
```bash
aws eks update-kubeconfig \
  --region us-east-2 \
  --name dev-medium-eks-cluster
```

### 5. Verify Deployment
```bash
# Check nodes
kubectl get nodes

# Check namespaces
kubectl get namespaces

# Check pods
kubectl get pods -A
```

---

## 📂 Project Structure

```
.
├── README.md                          # This file
├── LICENSE                            # MIT License
├── variables.tfvars                   # Input variables
├── verify-security-fixes.sh           # Verification script
│
├── vpc-ec2/                           # VPC and EC2 resources
│   ├── main.tf
│   ├── variables.tf
│   └── backend.tf
│
├── eks/                               # EKS cluster and tools
│   ├── main.tf                        # Module call
│   ├── variables.tf                   # Input variables
│   ├── backend.tf                     # Terraform backend + providers
│   ├── gather.tf                      # Data sources (AWS, EKS)
│   ├── argocd-helm.tf                 # ArgoCD Helm release
│   ├── prometheus.tf                  # Prometheus Helm release
│   ├── helm-lb-controller.tf          # AWS LB Controller Helm
│   ├── kubernetes-sa-lb-controller.tf # LB Controller service account
│   ├── rbac.tf                        # RBAC roles and bindings
│   ├── network-policies.tf            # Network policies (zero-trust)
│   ├── pod-security-standards.tf      # PSS + resource limits
│   └── pod-disruption-budgets.tf      # Pod disruption budgets
│
├── module/                            # Reusable modules
│   ├── vpc-ec2/
│   │   ├── main.tf
│   │   ├── vpc.tf
│   │   ├── ec2.tf
│   │   ├── iam.tf
│   │   ├── variables.tf
│   │   └── gather.tf
│   └── eks/
│       ├── main.tf
│       ├── iam.tf
│       ├── variables.tf
│       ├── output.tf
│       └── gather.tf
│
└── assets/                            # Documentation assets
    └── architecture-diagram.gif
```

---

## 🔧 Deployment

### Variables Configuration

**Key variables in `variables.tfvars`:**

```hcl
env                   = "dev"
aws-region            = "us-east-2"
vpc-cidr-block        = "10.16.0.0/16"

# EKS Configuration
cluster-version       = "1.33"
endpoint-private-access = true
endpoint-public-access = false

# Node Groups
ondemand_instance_types = ["t3a.medium"]
spot_instance_types     = ["c5a.large", "m5a.large", "t3a.large"]
desired_capacity_on_demand = "1"
desired_capacity_spot      = "1"

# Add-ons
addons = [
  { name = "vpc-cni", version = "v1.20.0-eksbuild.1" },
  { name = "coredns", version = "v1.12.2-eksbuild.4" },
  { name = "kube-proxy", version = "v1.33.0-eksbuild.2" },
  { name = "aws-ebs-csi-driver", version = "v1.46.0-eksbuild.1" }
]
```

### Deployment Commands

```bash
# Initialize Terraform
terraform init -upgrade

# Validate configuration
terraform validate

# Review planned changes
terraform plan -var-file=variables.tfvars

# Apply configuration (requires approval)
terraform apply -var-file=variables.tfvars

# Or auto-approve (use with caution)
terraform apply -auto-approve -var-file=variables.tfvars
```

---

## ✅ Verification

### Check Deployment Status

```bash
# 1. Check nodes
kubectl get nodes -o wide
# Expected: All nodes in Ready state

# 2. Check namespaces
kubectl get ns
# Expected: argocd, prometheus, aws-loadbalancer-controller, default, kube-system

# 3. Check pods
kubectl get pods -A
# Expected: All pods in Running state

# 4. Check services (should be ClusterIP, not LoadBalancer)
kubectl get svc -A | grep -E "argocd|prometheus|grafana"
# Expected: TYPE = ClusterIP

# 5. Check network policies
kubectl get networkpolicy -A
# Expected: 6+ policies

# 6. Check RBAC roles
kubectl get roles -A
# Expected: Multiple roles including developer, admin

# 7. Check resource limits
kubectl describe limitrange -A
# Expected: Limits defined for each namespace

# 8. Check Pod Disruption Budgets
kubectl get poddisruptionbudgets -a
# Expected: 6+ PDBs for critical services
```

### Run Verification Script

```bash
bash verify-security-fixes.sh dev-medium-eks-cluster us-east-2
# Expected: All tests PASS ✅
```

---

## 🔐 Security Fixes Applied

This project includes **6 critical security hardening** fixes:

### 1. Private API Endpoint ✅
- **Status**: Configured in `variables.tfvars`
- **Setting**: `endpoint-public-access = false`
- **Impact**: API only accessible from private network

### 2. Private Services ✅
- **Status**: Updated in `eks/argocd-helm.tf` and `eks/prometheus.tf`
- **Change**: LoadBalancer → ClusterIP + private Ingress
- **Services**: ArgoCD, Prometheus, Grafana

### 3. Pod Security Standards ✅
- **Status**: Implemented in `eks/pod-security-standards.tf`
- **Replaces**: Deprecated Pod Security Policies
- **Enforces**: restricted (argocd, default) and baseline (prometheus, lb-controller)

### 4. RBAC Implementation ✅
- **Status**: Defined in `eks/rbac.tf`
- **Roles**: Developer, admin, ArgoCD, Prometheus
- **Principle**: Least privilege access

### 5. Network Policies ✅
- **Status**: Implemented in `eks/network-policies.tf`
- **Model**: Zero-trust (default deny + explicit allow)
- **Coverage**: DNS, ingress, egress rules per service

### 6. Resource Management ✅
- **Status**: Configured in `eks/pod-security-standards.tf`
- **Components**: LimitRange, ResourceQuota per namespace
- **Prevents**: Resource exhaustion and noisy neighbor problems

---

## 💰 Cost Optimization

### Current Cost Estimate

```
EKS Control Plane:     $73/month
On-Demand Nodes:       $72/month (1-5 t3a.medium)
Spot Nodes:            $45/month (1-10 mixed)
NAT Gateways:          $45/month (3x)
Storage & Misc:        $5/month
───────────────────────────────
Total:                 ~$240/month
```

### Optimization Strategies

1. **Reserved Instances** (40% savings)
   - Purchase 1-year RI for baseline capacity
   - Savings: ~$30/month

2. **Right-sizing**
   - Analyze actual usage (CloudWatch)
   - Use smaller instances for baseline
   - Savings: ~$10-15/month

3. **Spot Optimization**
   - Increase Spot allocation
   - Higher instance type diversity
   - Savings: ~$5-10/month

4. **VPC Endpoints**
   - Avoid NAT Gateway data transfer charges
   - Savings: ~$3-5/month

**Total Potential Savings: ~$50-60/month = $600-720/year**

---

## 🚨 Troubleshooting

### Common Issues

#### 1. Terraform Init Fails
```bash
# Error: Backend initialization failure
# Solution:
terraform init -reconfigure
terraform init -upgrade
```

#### 2. EKS Cluster Creation Timeout
```bash
# Solution: Increase timeout and wait
terraform apply -var-file=variables.tfvars \
  -var='kubernetes_cluster_timeout=1200s'
```

#### 3. Helm Release Fails
```bash
# Check Helm release status
helm list -a -A

# Check pod logs
kubectl logs -f <pod-name> -n <namespace>

# Rollback Helm release
helm rollback <release> -n <namespace>
```

#### 4. Network Policy Blocks Legitimate Traffic
```bash
# List all network policies
kubectl get networkpolicy -A

# Describe specific policy
kubectl describe networkpolicy <policy-name> -n <namespace>

# Remove if blocking essential traffic (temporary)
kubectl delete networkpolicy <policy-name> -n <namespace>
```

#### 5. Can't Access Services
```bash
# Services are private, access via:
aws ssm start-session --target <bastion-instance-id>

# Or port-forward:
kubectl port-forward -n argocd svc/argocd-server 8080:80
```

---

## 📚 Key Files Explained

| File | Purpose |
|------|---------|
| `variables.tfvars` | Input variables for entire deployment |
| `eks/argocd-helm.tf` | ArgoCD deployment on private Ingress |
| `eks/prometheus.tf` | Prometheus + Grafana on private services |
| `eks/helm-lb-controller.tf` | AWS Load Balancer Controller |
| `eks/rbac.tf` | Role-based access control (RBAC) |
| `eks/network-policies.tf` | Zero-trust network policies |
| `eks/pod-security-standards.tf` | Pod security + resource limits |
| `eks/pod-disruption-budgets.tf` | High availability setup |

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

---

## 💬 Support & Questions

- **LinkedIn**: [Connect with us](https://www.linkedin.com/in/aman-devops/)
- **Discord**: [Join our community](https://discord.com/invite/jdzF8kTtw2)
- **Medium**: [Read articles](https://medium.com/@amanpathakdevops)
- **GitHub Issues**: Report bugs and request features

---

## 📌 Quick Reference

### Essential Commands

```bash
# View cluster status
kubectl cluster-info
kubectl get nodes
kubectl get pods -A

# Access ArgoCD (via port-forward)
kubectl port-forward -n argocd svc/argocd-server 8080:80

# Get ArgoCD admin password
kubectl get secret -n argocd argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# View Prometheus
kubectl port-forward -n prometheus svc/prometheus-kube-prometheus-prometheus 9090:9090

# View Grafana
kubectl port-forward -n prometheus svc/prometheus-grafana 3000:80

# Check Terraform state
terraform state list
terraform state show <resource>

# Destroy infrastructure
terraform destroy -var-file=variables.tfvars
```

---

**Last Updated**: April 2026  
**Status**: Production Ready ✅  
**Version**: 1.0
