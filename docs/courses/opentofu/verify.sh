#!/bin/bash
# verify.sh - read-only checker for the OpenTofu course (docs/courses/opentofu/), on the cloud lab. It asks
# Docker and the AWS emulator, and reads your files; it changes nothing. Not done, or cleaned up = FAIL.
#   mklab ssh cloud cloud1 'bash -s' < docs/courses/opentofu/verify.sh
pass=0 fail=0
ok() { # LABEL SHELL-COMMAND
    if bash -c "$2" >/dev/null 2>&1; then printf 'PASS  %s\n' "$1"; pass=$((pass + 1))
    else printf 'FAIL  %s\n' "$1"; fail=$((fail + 1)); fi
}
head_() { printf '\n%s\n' "$1"; }
cd "$HOME/opentofu" 2>/dev/null || { echo "no ~/opentofu: run this on cloud1, as your own user"; exit 1; }
export AWS_ENDPOINT_URL=http://localhost:4566 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=eu-north-1
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null
export STATE='tofu state list'

head_ "The lab"
ok "tofu, tflint, trivy, docker"            "command -v tofu && command -v tflint && command -v trivy && docker ps"
ok "the AWS emulator answers"               "aws sts get-caller-identity"

head_ "1. First steps"
ok "01-first has a lock file"               "test -s 01-first/.terraform.lock.hcl"
ok "  the container web is up on 127.0.0.1" "docker port web | grep -q '127.0.0.1:'"
ok "  and made by tofu"                     "cd 01-first && \$STATE | grep -q '^docker_container\.'"

head_ "2. State"
ok "02-state: the state is encrypted"       "jq -e .encrypted_data 02-state/terraform.tfstate"
ok "  the backup of it too"                 "! test -e 02-state/terraform.tfstate.backup || jq -e .encrypted_data 02-state/terraform.tfstate.backup"
ok "a state in the bucket tofu-state"       "aws s3api list-objects-v2 --bucket tofu-state --query 'Contents[].Key' | grep -q tfstate"
ok "  with versions"                        "aws s3api get-bucket-versioning --bucket tofu-state | grep -q Enabled"

head_ "3. Modules"
ok "a module without a provider block"      "ls 03-modules/modules/*/*.tf && ! grep -rqE '^provider ' 03-modules/modules"
ok "  with validation"                      "grep -rq 'validation {' 03-modules/modules"
ok "  used with for_each"                   "cd 03-modules && \$STATE | grep -q '^module\..*\[\"'"

head_ "4. Checks"
ok "04-checks: tidy"                        "tofu fmt -check -recursive 04-checks"
ok "  valid"                                "cd 04-checks && tofu validate"
ok "  no SSH from everywhere"               "! grep -q '\"0.0.0.0/0\"\]' 04-checks/main.tf"
ok "  tests with a mock"                    "grep -rq mock_provider 04-checks/tests"

head_ "5. The language"
ok "05-language: a dynamic block"           "grep -rq 'dynamic \"' 05-language/*.tf"
ok "  a precondition and a check"           "grep -rq precondition 05-language/*.tf && grep -rqE '^check ' 05-language/*.tf"
ok "  the same provider twice"              "grep -rqE 'alias +=' 05-language/*.tf"

head_ "6. Secrets"
ok "06-secrets: an ephemeral value"         "grep -rqE '^ephemeral ' 06-secrets"
ok "  in a write-only argument"             "grep -rq '_wo ' 06-secrets && jq -e '[.. | .data_json_wo? | select(. != null)] | length == 0' \$(find 06-secrets -name terraform.tfstate)"

head_ "7. In operation"
ok "monolith: three from one module"        "cd 07-operations/monolith && [ \$(\$STATE | grep -c '^module\..*\[\".*random_pet') = 3 ]"
ok "network and app: a state each"          "aws s3api head-object --bucket tofu-state --key network.tfstate && aws s3api head-object --bucket tofu-state --key app.tfstate"

head_ "8. Terraform"
ok "a folder made with terraform"           "grep -rq registry.terraform.io 08-terraform/.terraform.lock.hcl"
ok "three rules in the policy"              "[ \$(grep -cE '^deny contains' 08-policy/policy/main.rego) -ge 3 ]"

head_ "9. All of it"
ok "two environments"                       "ls -d 09-capstone/environments/dev 09-capstone/environments/prod"
ok "tests"                                  "find 09-capstone -name '*.tftest.hcl' | grep -q ."
ok "a pipeline"                             "find 09-capstone -name .terraform -prune -o \( -path '*/.github/workflows/*' -o -name .gitlab-ci.yml \) -print | grep -q ."
ok "README.md"                              "find 09-capstone -maxdepth 1 -name README.md -size +500c | grep -q ."

printf '\n%d PASS, %d FAIL\n' "$pass" "$fail"
