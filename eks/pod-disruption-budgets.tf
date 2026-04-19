# ============================================
# Pod Disruption Budgets (PDBs)
# ============================================
# Ensures minimum availability during disruptions (node terminations, updates)

# ============================================
# ArgoCD Server PDB
# ============================================
resource "kubernetes_pod_disruption_budget_v1" "argocd_server" {
  metadata {
    name      = "argocd-server-pdb"
    namespace = "argocd"
  }

  spec {
    min_available = 1

    selector {
      match_labels = {
        "app.kubernetes.io/name"     = "argocd-server"
        "app.kubernetes.io/component" = "server"
      }
    }
  }

  depends_on = [
    kubernetes_namespace_v1.argocd
  ]
}

# ============================================
# ArgoCD Application Controller PDB
# ============================================
resource "kubernetes_pod_disruption_budget_v1" "argocd_controller" {
  metadata {
    name      = "argocd-controller-pdb"
    namespace = "argocd"
  }

  spec {
    min_available = 1

    selector {
      match_labels = {
        "app.kubernetes.io/name"     = "argocd-application-controller"
        "app.kubernetes.io/component" = "application-controller"
      }
    }
  }

  depends_on = [
    kubernetes_namespace_v1.argocd
  ]
}

# ============================================
# Prometheus Server PDB
# ============================================
resource "kubernetes_pod_disruption_budget_v1" "prometheus_server" {
  metadata {
    name      = "prometheus-server-pdb"
    namespace = "prometheus"
  }

  spec {
    min_available = 2

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "prometheus"
      }
    }
  }

  depends_on = [
    kubernetes_namespace_v1.prometheus
  ]
}

# ============================================
# Grafana PDB
# ============================================
resource "kubernetes_pod_disruption_budget_v1" "grafana" {
  metadata {
    name      = "grafana-pdb"
    namespace = "prometheus"
  }

  spec {
    min_available = 1

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "grafana"
      }
    }
  }

  depends_on = [
    kubernetes_namespace_v1.prometheus
  ]
}

# ============================================
# AlertManager PDB
# ============================================
resource "kubernetes_pod_disruption_budget_v1" "alertmanager" {
  metadata {
    name      = "alertmanager-pdb"
    namespace = "prometheus"
  }

  spec {
    min_available = 1

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "alertmanager"
      }
    }
  }

  depends_on = [
    kubernetes_namespace_v1.prometheus
  ]
}

# ============================================
# LB Controller PDB
# ============================================
resource "kubernetes_pod_disruption_budget_v1" "lb_controller" {
  metadata {
    name      = "lb-controller-pdb"
    namespace = "aws-loadbalancer-controller"
  }

  spec {
    min_available = 2

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "aws-load-balancer-controller"
      }
    }
  }

  depends_on = [
    kubernetes_namespace_v1.aws_loadbalancer_controller
  ]
}

# ============================================
# Note: Health Probes are configured via Helm values
# ============================================
# These probes are set in:
# - eks/argocd-helm.tf (startup, readiness, liveness)
# - eks/prometheus.tf (startup, readiness, liveness)
# - eks/helm-lb-controller.tf (startup, readiness, liveness)
#
# Example configuration (in Helm values):
#
# livenessProbe:
#   httpGet:
#     path: /health
#     port: 8080
#   initialDelaySeconds: 30
#   periodSeconds: 10
#   timeoutSeconds: 5
#   failureThreshold: 3
#
# readinessProbe:
#   httpGet:
#     path: /health/ready
#     port: 8080
#   initialDelaySeconds: 5
#   periodSeconds: 5
#   timeoutSeconds: 3
#   failureThreshold: 2
#
# startupProbe:
#   httpGet:
#     path: /health/startup
#     port: 8080
#   failureThreshold: 30
#   periodSeconds: 10
