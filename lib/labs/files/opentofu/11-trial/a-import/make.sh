#!/bin/bash
# Makes, by hand as it were, what task a is about. Run it once.
set -euo pipefail
: "${AWS_ENDPOINT_URL:?first: . ~/opentofu/11-trial/env.sh}"
[[ $AWS_ENDPOINT_URL == http://localhost:* ]] || { echo "only for the emulator"; exit 1; }
sg=$(aws ec2 describe-security-groups --filters Name=group-name,Values=trial-legacy --query 'SecurityGroups[0].GroupId' --output text)
if [[ $sg == None ]]; then
    sg=$(aws ec2 create-security-group --group-name trial-legacy --description "made by hand" --query GroupId --output text)
    aws ec2 authorize-security-group-ingress --group-id "$sg" --protocol tcp --port 443 --cidr 10.0.0.0/8 >/dev/null
fi
id=$(aws ec2 describe-instances --filters Name=tag:Name,Values=trial-legacy Name=instance-state-name,Values=running,pending \
    --query 'Reservations[0].Instances[0].InstanceId' --output text)
if [[ $id == None ]]; then
    ami=$(aws ec2 describe-images --query 'Images[0].ImageId' --output text)
    id=$(aws ec2 run-instances --image-id "$ami" --instance-type t3.micro --security-group-ids "$sg" \
        --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=trial-legacy},{Key=env,Value=test}]' \
        --query 'Instances[0].InstanceId' --output text)
fi
echo "security group: $sg"
echo "machine:        $id"
