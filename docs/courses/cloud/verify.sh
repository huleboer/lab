#!/bin/bash
# verify.sh - read-only checker for the cloud course (docs/courses/cloud/). It asks the emulators and
# reads your files; it changes nothing and never calls a real cloud. Not done, or cleaned up = FAIL.
#   mklab ssh cloud cloud1 'bash -s' < docs/courses/cloud/verify.sh
pass=0 fail=0
ok() { # LABEL SHELL-COMMAND
    if bash -c "$2" >/dev/null 2>&1; then printf 'PASS  %s\n' "$1"; pass=$((pass + 1))
    else printf 'FAIL  %s\n' "$1"; fail=$((fail + 1)); fi
}
head_() { printf '\n%s\n' "$1"; }
cd "$HOME/cloud" 2>/dev/null || { echo "no ~/cloud: run this on cloud1, as your own user"; exit 1; }
export AWS_ENDPOINT_URL=http://localhost:4566 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=eu-north-1
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null
export STATE='tofu state list'

head_ "The lab"
ok "tofu, aws, az, gcloud"                  "command -v tofu && command -v aws && command -v az && command -v gcloud"
ok "the AWS emulator answers"               "aws sts get-caller-identity"
ok "the Azure emulator answers, trusted"    "curl -fs https://localhost:4577/_floci/tls-cert"
ok "the Google Cloud emulator answers"      "curl -fs 'http://localhost:4588/storage/v1/b?project=course-local'"

head_ "2. OpenTofu"
ok "02-first has a lock file"               "test -s 02-first/.terraform.lock.hcl"
ok "  the container web is up on 127.0.0.1" "docker port web | grep -q '127.0.0.1:'"
ok "  and made by tofu"                     "cd 02-first && \$STATE | grep -q '^docker_container\.'"

head_ "3. State"
ok "03-state: the state is encrypted"       "jq -e .encrypted_data 03-state/terraform.tfstate"
ok "  the backup of it too"                 "! test -e 03-state/terraform.tfstate.backup || jq -e .encrypted_data 03-state/terraform.tfstate.backup"
ok "a state in the bucket tofu-state"       "aws s3api list-objects-v2 --bucket tofu-state --query 'Contents[].Key' | grep -q tfstate"
ok "  with versions"                        "aws s3api get-bucket-versioning --bucket tofu-state | grep -q Enabled"

head_ "4. Modules"
ok "a module without a provider block"      "ls 04-modules/modules/*/*.tf && ! grep -rqE '^provider ' 04-modules/modules"
ok "  with validation"                      "grep -rq 'validation {' 04-modules/modules"
ok "  used with for_each"                   "cd 04-modules && \$STATE | grep -q '^module\..*\[\"'"

head_ "5. Checks"
ok "05-checks: tidy"                        "tofu fmt -check -recursive 05-checks"
ok "  valid"                                "cd 05-checks && tofu validate"
ok "  no SSH from everywhere"               "! grep -q '\"0.0.0.0/0\"\]' 05-checks/main.tf"
ok "  tests with a mock"                    "grep -rq mock_provider 05-checks/tests"

head_ "6. AWS"
ok "a VPC with four subnets"                "aws ec2 describe-vpcs --filters Name=cidr,Values=10.20.0.0/16 --query 'Vpcs[].VpcId' --output text | xargs -I{} aws ec2 describe-subnets --filters Name=vpc-id,Values={} | jq -e '.Subnets | length == 4'"
ok "  in two zones"                         "aws ec2 describe-subnets | jq -e '[.Subnets[] | select(.CidrBlock | startswith(\"10.20.\")) | .AvailabilityZone] | unique | length == 2'"
ok "a route to an internet gateway"         "aws ec2 describe-route-tables | jq -e 'any(.RouteTables[].Routes[]?; (.GatewayId // \"\") | startswith(\"igw-\"))'"
ok "a bucket with versions and index.html"  "for b in \$(aws s3api list-buckets --query 'Buckets[].Name' --output text); do aws s3api get-bucket-versioning --bucket \$b | grep -q Enabled && aws s3api head-object --bucket \$b --key index.html && exit 0; done; exit 1"
ok "a role that may only GetObject"         "aws iam get-role-policy --role-name web --policy-name read-pages | jq -e '[.PolicyDocument.Statement] | flatten | all(.Action == \"s3:GetObject\" or .Action == [\"s3:GetObject\"])'"

head_ "7-8. Azure and Google Cloud"
ok "07-azure: network, NSG and a role"      "cd 07-azure && \$STATE | grep -q azurerm_virtual_network && \$STATE | grep -q azurerm_network_security_group && \$STATE | grep -q azurerm_role_assignment"
ok "08-gcp: network, account and a right"   "cd 08-gcp && \$STATE | grep -q google_compute_network && \$STATE | grep -q google_service_account && \$STATE | grep -q google_storage_bucket_iam_member"
ok "  the page is there"                    "curl -fs 'http://localhost:4588/storage/v1/b/course-local-pages/o/index.html?alt=media' | grep -q ."

head_ "14. All of it"
ok "two environments"                       "ls -d 14-capstone/environments/dev 14-capstone/environments/prod"
ok "tests"                                  "find 14-capstone -name '*.tftest.hcl' | grep -q ."
ok "a pipeline"                             "find 14-capstone -name .terraform -prune -o \( -path '*/.github/workflows/*' -o -name .gitlab-ci.yml \) -print | grep -q ."
ok "README.md"                              "find 14-capstone -maxdepth 1 -name README.md -size +500c | grep -q ."

printf '\n%d PASS, %d FAIL\n' "$pass" "$fail"
