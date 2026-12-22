#!/usr/bin/env bash
# Destroys the Argo CD and cluster stacks. Everything in the cluster, including databases, is lost.
# Load balancers are created by a controller, not by Terraform, and block the VPC from being
# deleted, so they have to go first, while the controller is still running.
# Usage: scripts/teardown.sh   (needs AWS credentials and settings.tfvars)
set -euo pipefail
cd "$(dirname "$0")/.."

setting() { sed -nE "s/^$1 *= *\"([^\"]*)\".*/\1/p" settings.tfvars; }
name=$(setting name)
region=$(setting region)
[[ -n "$name" && -n "$region" ]] || { echo "name or region missing in settings.tfvars" >&2; exit 1; }

read -rp "This permanently destroys cluster '$name' and all data in it. Type the cluster name to continue: " answer
[[ "$answer" == "$name" ]] || { echo "Aborted."; exit 1; }

# A private kubeconfig, so this can never act on whatever cluster kubectl currently points at
KUBECONFIG=$(mktemp)
export KUBECONFIG
trap 'rm -f "$KUBECONFIG"' EXIT
aws eks update-kubeconfig --region "$region" --name "$name" >/dev/null

echo "Pausing Argo CD so it does not recreate what is deleted next"
kubectl -n argocd scale statefulset argocd-application-controller --replicas=0

if kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1; then
  kubectl delete gateways.gateway.networking.k8s.io --all -A --timeout=5m
fi
kubectl delete ingress --all -A --timeout=5m
kubectl get svc -A -o json \
  | jq -r '.items[] | select(.spec.type == "LoadBalancer") | "\(.metadata.namespace) \(.metadata.name)"' \
  | while read -r ns svc; do kubectl -n "$ns" delete svc "$svc" --timeout=5m; done

vpc=$(aws eks describe-cluster --region "$region" --name "$name" --query cluster.resourcesVpcConfig.vpcId --output text)
leftover() {
  aws elbv2 describe-load-balancers --region "$region" \
    --query "LoadBalancers[?VpcId=='$vpc'].LoadBalancerArn" --output text
}
lbs=$(leftover)
for _ in {1..30}; do
  [[ -z "$lbs" ]] && break
  echo "Waiting for load balancers to disappear"
  sleep 10
  lbs=$(leftover)
done
[[ -z "$lbs" ]] || { echo "Load balancers still exist, stopping before Terraform: $lbs" >&2; exit 1; }

for stack in argocd cluster; do
  terraform -chdir="$stack" destroy -var-file=../settings.tfvars
done

echo "Disks left behind by databases (delete them yourself if the data is not needed):"
# shellcheck disable=SC2016 # the backticks are JMESPath, not a command
aws ec2 describe-volumes --region "$region" \
  --filters "Name=tag:kubernetes.io/cluster/$name,Values=owned" "Name=status,Values=available" \
  --query 'Volumes[].[VolumeId,Size,Tags[?Key==`kubernetes.io/created-for/pvc/name`]|[0].Value]' --output text
