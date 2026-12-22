mock_provider "helm" {}

variables {
  domain          = "platform.example.com"
  gitops_repo_url = "https://github.com/my-org/platform-gitops.git"
  extra_values    = ["server: {replicas: 2}"]
}

run "root_application_follows_the_gitops_repo" {
  command = plan

  assert {
    condition     = yamldecode(helm_release.root_app.values[0]).applications.root.source.repoURL == "https://github.com/my-org/platform-gitops.git"
    error_message = "The root Application must point at the given repo."
  }

  assert {
    condition     = !can(yamldecode(helm_release.root_app.values[0]).applications.root.finalizers)
    error_message = "With a finalizer, deleting the root Application deletes everything in the cluster."
  }

  assert {
    condition     = yamldecode(helm_release.argocd.values[0]).configs.cm.url == "https://argocd.platform.example.com" && helm_release.argocd.values[1] == "server: {replicas: 2}"
    error_message = "Extra values must be added after the module's own."
  }
}
