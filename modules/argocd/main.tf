resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.12"
  namespace        = "argocd"
  create_namespace = true

  values = concat([yamlencode({
    dex           = { enabled = false }
    notifications = { enabled = false }
    configs = {
      cm = { url = "https://argocd.${var.domain}" }
      # The shared load balancer ends TLS and forwards plain HTTP
      params = { "server.insecure" = true }
    }
  })], var.extra_values)
}

resource "helm_release" "root_app" {
  name       = "root"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.10"
  namespace  = helm_release.argocd.namespace

  # No resources finalizer: removing the root app must never delete everything it manages.
  values = [yamlencode({
    applications = {
      root = {
        namespace = "argocd"
        project   = "default"
        source = {
          repoURL        = var.gitops_repo_url
          path           = var.gitops_path
          targetRevision = var.gitops_revision
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = "argocd"
        }
        syncPolicy = {
          automated = { prune = true, selfHeal = true }
        }
      }
    }
  })]
}
