# ============================================
# Network Policies for Zero-Trust Networking
# ============================================
# Default deny all + selective allow

# ============================================
# Default Namespace: Deny All
# ============================================
resource "kubernetes_network_policy" "deny_all_default" {
  metadata {
    name      = "deny-all-ingress-egress"
    namespace = "default"
  }

  spec {
    pod_selector {}

    policy_types = ["Ingress", "Egress"]
  }
}

# ============================================
# Allow DNS (Required for All Namespaces)
# ============================================
resource "kubernetes_network_policy" "allow_dns_default" {
  metadata {
    name      = "allow-dns-egress"
    namespace = "default"
  }

  spec {
    pod_selector {}

    policy_types = ["Egress"]

    egress {
      to {
        namespace_selector {
          match_labels = {
            name = "kube-system"
          }
        }
      }

      ports {
        protocol = "UDP"
        port     = "53"
      }
    }

    # Allow DNS TCP as fallback
    egress {
      to {
        namespace_selector {
          match_labels = {
            name = "kube-system"
          }
        }
      }

      ports {
        protocol = "TCP"
        port     = "53"
      }
    }
  }
}

# ============================================
# Prometheus: Allow Metrics Scraping
# ============================================
resource "kubernetes_network_policy" "allow_prometheus_scrape" {
  metadata {
    name      = "allow-prometheus-scrape"
    namespace = "prometheus"
  }

  spec {
    pod_selector {}

    policy_types = ["Ingress"]

    ingress {
      from {
        pod_selector {
          match_labels = {
            "app.kubernetes.io/name" = "prometheus"
          }
        }
        namespace_selector {
          match_labels = {
            name = "prometheus"
          }
        }
      }

      ports {
        protocol = "TCP"
        port     = "9090"
      }
    }

    ingress {
      from {
        pod_selector {
          match_labels = {
            "app.kubernetes.io/name" = "grafana"
          }
        }
        namespace_selector {
          match_labels = {
            name = "prometheus"
          }
        }
      }

      ports {
        protocol = "TCP"
        port     = "9090"
      }
    }
  }
}

# ============================================
# Prometheus: Allow Egress for Scraping
# ============================================
resource "kubernetes_network_policy" "prometheus_egress_scrape" {
  metadata {
    name      = "prometheus-egress-scrape"
    namespace = "prometheus"
  }

  spec {
    pod_selector {
      match_labels = {
        "app.kubernetes.io/name" = "prometheus"
      }
    }

    policy_types = ["Egress"]

    egress {
      to {
        namespace_selector {}
      }

      ports {
        protocol = "TCP"
        port     = "10250"  # Kubelet metrics
      }

      ports {
        protocol = "TCP"
        port     = "9100"   # Node exporter
      }

      ports {
        protocol = "TCP"
        port     = "8080"   # App metrics
      }

      ports {
        protocol = "TCP"
        port     = "9090"   # Prometheus API
      }
    }

    # DNS egress
    egress {
      to {
        namespace_selector {
          match_labels = {
            name = "kube-system"
          }
        }
      }

      ports {
        protocol = "UDP"
        port     = "53"
      }
    }
  }
}

# ============================================
# ArgoCD: Allow Ingress from ALB
# ============================================
resource "kubernetes_network_policy" "argocd_ingress" {
  metadata {
    name      = "argocd-allow-ingress"
    namespace = "argocd"
  }

  spec {
    pod_selector {
      match_labels = {
        "app.kubernetes.io/name" = "argocd-server"
      }
    }

    policy_types = ["Ingress"]

    ingress {
      from {
        namespace_selector {
          match_labels = {
            name = "aws-loadbalancer-controller"
          }
        }
      }

      ports {
        protocol = "TCP"
        port     = "8080"
      }

      ports {
        protocol = "TCP"
        port     = "8083"
      }
    }
  }
}

# ============================================
# ArgoCD: Allow Controller to API Server
# ============================================
resource "kubernetes_network_policy" "argocd_controller_egress" {
  metadata {
    name      = "argocd-controller-egress"
    namespace = "argocd"
  }

  spec {
    pod_selector {
      match_labels = {
        "app.kubernetes.io/name" = "argocd-application-controller"
      }
    }

    policy_types = ["Egress"]

    # To Kubernetes API server
    egress {
      to {
        ip_block {
          cidr = "10.16.0.0/16"  # VPC CIDR
        }
      }

      ports {
        protocol = "TCP"
        port     = "443"
      }
    }

    # DNS
    egress {
      to {
        namespace_selector {
          match_labels = {
            name = "kube-system"
          }
        }
      }

      ports {
        protocol = "UDP"
        port     = "53"
      }
    }

    # To git repositories (HTTPS)
    egress {
      to {
        ip_block {
          cidr = "0.0.0.0/0"
        }
      }

      ports {
        protocol = "TCP"
        port     = "443"
      }
    }
  }
}

# ============================================
# LB Controller: Allow API Communication
# ============================================
resource "kubernetes_network_policy" "lb_controller_egress" {
  metadata {
    name      = "lb-controller-egress"
    namespace = "aws-loadbalancer-controller"
  }

  spec {
    pod_selector {
      match_labels = {
        "app.kubernetes.io/name" = "aws-load-balancer-controller"
      }
    }

    policy_types = ["Egress"]

    # To Kubernetes API
    egress {
      to {
        ip_block {
          cidr = "10.16.0.0/16"
        }
      }

      ports {
        protocol = "TCP"
        port     = "443"
      }
    }

    # DNS
    egress {
      to {
        namespace_selector {
          match_labels = {
            name = "kube-system"
          }
        }
      }

      ports {
        protocol = "UDP"
        port     = "53"
      }
    }

    # To AWS API (via VPC endpoint)
    egress {
      to {
        ip_block {
          cidr = "0.0.0.0/0"
        }
      }

      ports {
        protocol = "TCP"
        port     = "443"
      }
    }
  }
}

# ============================================
# kube-system: Allow internal communication
# ============================================
resource "kubernetes_network_policy" "kube_system_internal" {
  metadata {
    name      = "kube-system-internal"
    namespace = "kube-system"
  }

  spec {
    pod_selector {}

    policy_types = ["Ingress", "Egress"]

    ingress {
      from {
        namespace_selector {
          match_labels = {
            name = "kube-system"
          }
        }
      }
    }

    egress {
      to {
        namespace_selector {
          match_labels = {
            name = "kube-system"
          }
        }
      }
    }

    # Allow external HTTPS for webhooks
    egress {
      to {
        ip_block {
          cidr = "0.0.0.0/0"
        }
      }

      ports {
        protocol = "TCP"
        port     = "443"
      }
    }
  }
}
