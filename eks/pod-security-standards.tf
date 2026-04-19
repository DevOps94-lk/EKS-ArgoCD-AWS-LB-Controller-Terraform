# ============================================
# Pod Security Standards Configuration
# ============================================
# Replaces deprecated Pod Security Policies

# ============================================
# Default Namespace: Restricted (Highest Security)
# ============================================
resource "kubernetes_namespace_v1" "default" {
  metadata {
    name = "default"

    labels = {
      "pod-security.kubernetes.io/enforce"        = "restricted"
      "pod-security.kubernetes.io/audit"          = "restricted"
      "pod-security.kubernetes.io/warn"           = "restricted"
      "pod-security.kubernetes.io/enforce-version" = "latest"
    }
  }
}

# ============================================
# ArgoCD Namespace: Restricted
# ============================================
resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = "argocd"

    labels = {
      "pod-security.kubernetes.io/enforce"        = "restricted"
      "pod-security.kubernetes.io/audit"          = "restricted"
      "pod-security.kubernetes.io/warn"           = "restricted"
      "pod-security.kubernetes.io/enforce-version" = "latest"
    }
  }
}

# ============================================
# Prometheus Namespace: Baseline (Allows more flexibility)
# ============================================
resource "kubernetes_namespace_v1" "prometheus" {
  metadata {
    name = "prometheus"

    labels = {
      "pod-security.kubernetes.io/enforce"        = "baseline"
      "pod-security.kubernetes.io/audit"          = "restricted"
      "pod-security.kubernetes.io/warn"           = "restricted"
      "pod-security.kubernetes.io/enforce-version" = "latest"
    }
  }
}

# ============================================
# LB Controller Namespace: Baseline
# ============================================
resource "kubernetes_namespace_v1" "aws_loadbalancer_controller" {
  metadata {
    name = "aws-loadbalancer-controller"

    labels = {
      "pod-security.kubernetes.io/enforce"        = "baseline"
      "pod-security.kubernetes.io/audit"          = "restricted"
      "pod-security.kubernetes.io/warn"           = "restricted"
      "pod-security.kubernetes.io/enforce-version" = "latest"
    }
  }
}

# ============================================
# Resource Limits for Default Namespace
# ============================================
resource "kubernetes_limit_range" "default_limits" {
  metadata {
    name      = "default-limits"
    namespace = "default"
  }

  spec {
    limit {
      type = "Container"

      max = {
        cpu    = "2"
        memory = "2Gi"
      }

      min = {
        cpu    = "10m"
        memory = "32Mi"
      }

      default = {
        cpu    = "500m"
        memory = "512Mi"
      }

      default_request = {
        cpu    = "100m"
        memory = "128Mi"
      }
    }

    limit {
      type = "Pod"

      max = {
        cpu    = "4"
        memory = "4Gi"
      }

      min = {
        cpu    = "10m"
        memory = "32Mi"
      }
    }
  }
}

# ============================================
# Resource Quota for Default Namespace
# ============================================
resource "kubernetes_resource_quota" "default_quota" {
  metadata {
    name      = "default-quota"
    namespace = "default"
  }

  spec {
    hard = {
      "requests.cpu"      = "10"
      "requests.memory"   = "20Gi"
      "limits.cpu"        = "20"
      "limits.memory"     = "40Gi"
      "pods"              = "100"
      "services"          = "20"
      "persistentvolumeclaims" = "5"
    }
  }
}

# ============================================
# Resource Limits for Prometheus Namespace
# ============================================
resource "kubernetes_limit_range" "prometheus_limits" {
  metadata {
    name      = "prometheus-limits"
    namespace = "prometheus"
  }

  spec {
    limit {
      type = "Container"

      max = {
        cpu    = "4"
        memory = "8Gi"
      }

      min = {
        cpu    = "10m"
        memory = "32Mi"
      }

      default = {
        cpu    = "1"
        memory = "1Gi"
      }

      default_request = {
        cpu    = "500m"
        memory = "512Mi"
      }
    }

    limit {
      type = "Pod"

      max = {
        cpu    = "8"
        memory = "16Gi"
      }

      min = {
        cpu    = "10m"
        memory = "32Mi"
      }
    }
  }
}

# ============================================
# Resource Quota for Prometheus Namespace
# ============================================
resource "kubernetes_resource_quota" "prometheus_quota" {
  metadata {
    name      = "prometheus-quota"
    namespace = "prometheus"
  }

  spec {
    hard = {
      "requests.cpu"      = "4"
      "requests.memory"   = "8Gi"
      "limits.cpu"        = "8"
      "limits.memory"     = "16Gi"
      "pods"              = "50"
    }
  }
}

# ============================================
# Resource Limits for ArgoCD Namespace
# ============================================
resource "kubernetes_limit_range" "argocd_limits" {
  metadata {
    name      = "argocd-limits"
    namespace = "argocd"
  }

  spec {
    limit {
      type = "Container"

      max = {
        cpu    = "2"
        memory = "2Gi"
      }

      min = {
        cpu    = "10m"
        memory = "32Mi"
      }

      default = {
        cpu    = "500m"
        memory = "512Mi"
      }

      default_request = {
        cpu    = "100m"
        memory = "128Mi"
      }
    }

    limit {
      type = "Pod"

      max = {
        cpu    = "4"
        memory = "4Gi"
      }

      min = {
        cpu    = "10m"
        memory = "32Mi"
      }
    }
  }
}

# ============================================
# Resource Quota for ArgoCD Namespace
# ============================================
resource "kubernetes_resource_quota" "argocd_quota" {
  metadata {
    name      = "argocd-quota"
    namespace = "argocd"
  }

  spec {
    hard = {
      "requests.cpu"      = "2"
      "requests.memory"   = "4Gi"
      "limits.cpu"        = "4"
      "limits.memory"     = "8Gi"
      "pods"              = "30"
    }
  }
}
