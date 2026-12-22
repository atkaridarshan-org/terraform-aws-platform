#!/usr/bin/env bash
# Every check that CI runs except the security scan. Needs terraform, tflint, terraform-docs and shellcheck.
# Uses no AWS account: the tests run against a fake AWS provider.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== format and lint"
terraform fmt -check -recursive
shellcheck scripts/*.sh examples/complete/scripts/*.sh
tflint --init --config="$PWD/.tflint.hcl" >/dev/null
tflint --recursive --config="$PWD/.tflint.hcl"

echo "== module docs match the code"
for module in modules/*/; do
  terraform-docs --config .terraform-docs.yml --output-check "$module"
done

# Work on a copy, in which the example uses the modules of this checkout instead of the released ones.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R modules examples "$work"
find "$work" -type d -name .terraform -prune -exec rm -rf {} +
sed -i.bak -E 's#"git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//(modules/[a-z-]+)\?ref=[^"]+"#"../../../\1"#' "$work"/examples/complete/*/main.tf

# Download each provider once. Modules have no lock file, so Terraform would otherwise ignore the cache.
export TF_PLUGIN_CACHE_DIR=${TF_PLUGIN_CACHE_DIR:-$work/plugins}
export TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=1
mkdir -p "$TF_PLUGIN_CACHE_DIR"

# Proves that nothing below reaches AWS
unset AWS_PROFILE AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null AWS_EC2_METADATA_DISABLED=true

for module in "$work"/modules/*/; do
  echo "== test modules/$(basename "$module")"
  terraform -chdir="$module" init -input=false >/dev/null
  terraform -chdir="$module" test
done

for stack in "$work"/examples/complete/*/; do
  [[ -f "$stack/main.tf" ]] || continue
  echo "== validate examples/complete/$(basename "$stack")"
  terraform -chdir="$stack" init -backend=false -input=false -lockfile=readonly >/dev/null
  terraform -chdir="$stack" validate
done
