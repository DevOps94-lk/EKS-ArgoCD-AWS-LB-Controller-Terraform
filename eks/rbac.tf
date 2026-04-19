# ============================================
# RBAC Configuration for EKS Cluster
# ============================================
# Implements least-privilege access control

locals {
  rbac_namespaces = [
    "argocd",
    "prometheus",
    "aws-loadbalancer-controller",
    "default"
  ]
}

# ============================================
# Namespace-level: Argocd Admin Role
# ============================================
resource "kubernetes_role" "argocd_admin" {
  metadata {
    name      = "argocd-admin"
    namespace = "argocd"
  }

  rule {
    api_groups = [""]
    resources  = ["secrets", "configmaps", "services"]
    verbs      = ["get", "list", "watch", "create", "update", "patch"]
  }

  rule {
    api_groups = ["argoproj.io"]
    resources  = ["applications", "applicationsets"]
    verbs      = ["get", "list", "watch", "create", "update", "patch", "delete"]
  }

  rule {
    api_groups = [""]
    resources  = ["events"]
    verbs      = ["get", "list", "watch", "create"]
  }
}

resource "kubernetes_role_binding" "argocd_admin" {
  metadata {
    name      = "argocd-admin-binding"
    namespace = "argocd"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.argocd_admin.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = "argocd-application-controller"
    namespace = "argocd"
  }

  subject {
    kind      = "ServiceAccount"
    name      = "argocd-server"
    namespace = "argocd"
  }
}

# ============================================
# Namespace-level: Prometheus Monitoring Role
# ============================================
resource "kubernetes_role" "prometheus_monitoring" {
  metadata {
    name      = "prometheus-monitoring"
    namespace = "prometheus"
  }

  rule {
    api_groups = [""]
    resources  = ["configmaps"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["services", "endpoints", "pods"]
    verbs      = ["get", "list", "watch"]
  }
}

resource "kubernetes_role_binding" "prometheus_monitoring" {
  metadata {
    name      = "prometheus-monitoring-binding"
    namespace = "prometheus"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.prometheus_monitoring.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = "prometheus-kube-prometheus-prometheus"
    namespace = "prometheus"
  }
}

# ============================================
# Cluster-level: Read-only for Developers
# ============================================
resource "kubernetes_cluster_role" "developer_readonly" {
  metadata {
    name = "developer-readonly"
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "pods/log", "events"]
    verbs      = ["get", "list", "describe"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["deployments", "statefulsets", "daemonsets"]
    verbs      = ["get", "list", "describe"]
  }

  rule {
    api_groups = ["batch"]
    resources  = ["jobs", "cronjobs"]
    verbs      = ["get", "list", "describe"]
  }

  rule {
    api_groups = [""]
    resources  = ["services", "configmaps"]
    verbs      = ["get", "list"]
  }

  rule {
    api_groups = [""]
    resources  = ["pods/exec"]
    verbs      = ["create"]
  }
}

resource "kubernetes_cluster_role_binding" "developer_readonly" {
  metadata {
    name = "developer-readonly-binding"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.developer_readonly.metadata[0].name
  }

  # Bind to developers group (configure via IAM roles)
  subject {
    kind = "Group"
    name = "eks-developers"
  }
}

# ============================================
# Cluster-level: Admin - Restricted
# ============================================
resource "kubernetes_cluster_role" "eks_admin_restricted" {
  metadata {
    name = "eks-admin-restricted"
  }

  rule {
    api_groups = ["*"]
    resources  = ["*"]
    verbs      = ["get", "list", "describe", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["pods/exec", "pods/portforward"]
    verbs      = ["create", "get"]
  }

  # Prevent dangerous operations
  rule {
    api_groups = [""]
    resources  = ["secrets"]
    verbs      = ["get", "list"]
  }

  rule {
    api_groups = ["rbac.authorization.k8s.io"]
    resources  = ["clusterroles", "clusterrolebindings", "roles", "rolebindings"]
    verbs      = ["get", "list", "describe"]
  }
}

resource "kubernetes_cluster_role_binding" "eks_admin_restricted" {
  metadata {
    name = "eks-admin-restricted-binding"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.eks_admin_restricted.metadata[0].name
  }

  subject {
    kind = "Group"
    name = "eks-admins"
  }
}

# ============================================
# Deny access to default SA tokens
# ============================================
resource "kubernetes_role" "deny_default_sa" {
  metadata {
    name      = "deny-default-sa"
    namespace = "default"
  }

  rule {
    api_groups     = [""]
    resources      = ["secrets"]
    resource_names = ["default-token*"]
    verbs          = []
  }
}

resource "kubernetes_role_binding" "deny_default_sa" {
  metadata {
    name      = "deny-default-sa-binding"
    namespace = "default"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.deny_default_sa.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = "default"
    namespace = "default"
  }
}
