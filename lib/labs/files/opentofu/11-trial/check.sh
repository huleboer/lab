#!/bin/bash
# check.sh - marks the trial exam. Reads only (a plan changes nothing). TF=terraform ./check.sh if you used that.
cd "$(dirname "$(readlink -f "$0")")" || exit 1
. ./env.sh
export TF=${TF:-tofu} TF_IN_AUTOMATION=1
pass=0 fail=0
ok() { if bash -c "$2" >/dev/null 2>&1; then echo "PASS  $1"; pass=$((pass + 1)); else echo "FAIL  $1"; fail=$((fail + 1)); fi; }
clean() { echo "cd $1 && \$TF plan -input=false -lock=false -detailed-exitcode"; }
ok "a: the machine and the group are in the state" "cd a-import && \$TF state list | grep -q '^aws_instance\.' && \$TF state list | grep -q '^aws_security_group\.'"
ok "a: nothing left to do"                         "$(clean a-import)"
ok "a: still one machine, now env=prod"            "aws ec2 describe-instances --filters Name=tag:Name,Values=trial-legacy Name=instance-state-name,Values=running --output json | jq -e '[.Reservations[].Instances[]] | length == 1 and (.[0].Tags | any(.Key == \"env\" and .Value == \"prod\"))'"
ok "b: nothing left to do"                         "$(clean b-broken)"
ok "b: the output names is a list of two"          "cd b-broken && \$TF output -json names | jq -e 'length == 2'"
ok "b: the password is an output, and hidden"      "cd b-broken && \$TF output -json | jq -e '.password.sensitive'"
ok "b: the parameter says how many"                "aws ssm get-parameter --name /trial/count --query Parameter.Value --output text | grep -qx 'There are 2 buckets'"
ok "c: three teams from one module"                "cd c-refactor && [ \$(\$TF state list | grep -c '^module\..*\[\".*aws_iam_role') = 3 ]"
ok "c: nothing left to do"                         "$(clean c-refactor)"
ok "d: two states in the bucket"                   "aws s3api head-object --bucket trial-state --key network.tfstate && aws s3api head-object --bucket trial-state --key app.tfstate"
ok "d: app reads the other state"                  "grep -rq terraform_remote_state d-share/app/*.tf"
ok "d: with a lock"                                "grep -rqE 'use_lockfile|dynamodb_table' d-share"
ok "d: nothing left to do, in both"                "$(clean d-share/network) && cd ../.. && $(clean d-share/app)"
ok "d: 443 is open in trial-app"                   "aws ec2 describe-security-groups --filters Name=group-name,Values=trial-app | jq -e '[.SecurityGroups[].IpPermissions[].FromPort] | contains([80, 443])'"
echo "$pass PASS, $fail FAIL"
