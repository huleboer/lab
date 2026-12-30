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

head_ "2. AWS"
ok "a VPC with four subnets"                "aws ec2 describe-vpcs --filters Name=cidr,Values=10.20.0.0/16 --query 'Vpcs[].VpcId' --output text | xargs -I{} aws ec2 describe-subnets --filters Name=vpc-id,Values={} | jq -e '.Subnets | length == 4'"
ok "  in two zones"                         "aws ec2 describe-subnets | jq -e '[.Subnets[] | select(.CidrBlock | startswith(\"10.20.\")) | .AvailabilityZone] | unique | length == 2'"
ok "a route to an internet gateway"         "aws ec2 describe-route-tables | jq -e 'any(.RouteTables[].Routes[]?; (.GatewayId // \"\") | startswith(\"igw-\"))'"
ok "a bucket with versions and index.html"  "for b in \$(aws s3api list-buckets --query 'Buckets[].Name' --output text); do aws s3api get-bucket-versioning --bucket \$b | grep -q Enabled && aws s3api head-object --bucket \$b --key index.html && exit 0; done; exit 1"
ok "a role that may only GetObject"         "aws iam get-role-policy --role-name web --policy-name read-pages | jq -e '[.PolicyDocument.Statement] | flatten | all(.Action == \"s3:GetObject\" or .Action == [\"s3:GetObject\"])'"

head_ "3-4. Azure and Google Cloud"
ok "03-azure: network, NSG and a role"      "cd 03-azure && \$STATE | grep -q azurerm_virtual_network && \$STATE | grep -q azurerm_network_security_group && \$STATE | grep -q azurerm_role_assignment"
ok "04-gcp: network, account and a right"   "cd 04-gcp && \$STATE | grep -q google_compute_network && \$STATE | grep -q google_service_account && \$STATE | grep -q google_storage_bucket_iam_member"
ok "  the page is there"                    "curl -fs 'http://localhost:4588/storage/v1/b/course-local-pages/o/index.html?alt=media' | grep -q ."

head_ "10. All of it"
ok "two environments"                       "ls -d 10-capstone/environments/dev 10-capstone/environments/prod"
ok "tests"                                  "find 10-capstone -name '*.tftest.hcl' | grep -q ."
ok "a pipeline"                             "find 10-capstone -name .terraform -prune -o \( -path '*/.github/workflows/*' -o -name .gitlab-ci.yml \) -print | grep -q ."
ok "README.md"                              "find 10-capstone -maxdepth 1 -name README.md -size +500c | grep -q ."

printf '\n%d PASS, %d FAIL\n' "$pass" "$fail"
