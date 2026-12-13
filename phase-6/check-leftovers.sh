#!/usr/bin/env bash
# shellcheck disable=SC2016  # backticks below are JMESPath literals for --query, not shell
# Phase 6: run at the end of every cloud session, after `terraform destroy`.
# Lists things in your AWS account that commonly keep costing money.
# Anything printed under a heading is still there: check whether you meant it.
#
#   bash check-leftovers.sh               # default region ap-south-1
#   AWS_REGION=us-east-1 bash check-leftovers.sh

set -uo pipefail
region="${AWS_REGION:-ap-south-1}"
echo "Account: $(aws sts get-caller-identity --query Account --output text)   Region: $region"

check() {
  local title="$1"; shift
  local out
  out="$("$@" 2>&1)"
  printf '\n== %s ==\n' "$title"
  if [[ -z "$out" || "$out" == "None" ]]; then echo "(none)"; else echo "$out"; fi
}

check "Running or stopped EC2 instances" \
  aws ec2 describe-instances --region "$region" \
  --filters Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query 'Reservations[].Instances[].[InstanceId,InstanceType,State.Name,Tags[?Key==`Name`]|[0].Value]' --output text

check "Unattached EBS volumes" \
  aws ec2 describe-volumes --region "$region" --filters Name=status,Values=available \
  --query 'Volumes[].[VolumeId,Size,VolumeType]' --output text

check "Elastic IPs (charged when idle)" \
  aws ec2 describe-addresses --region "$region" --query 'Addresses[].[PublicIp,AllocationId,InstanceId]' --output text

check "NAT gateways (charged per hour)" \
  aws ec2 describe-nat-gateways --region "$region" --filter Name=state,Values=available,pending \
  --query 'NatGateways[].[NatGatewayId,VpcId]' --output text

check "Load balancers" \
  aws elbv2 describe-load-balancers --region "$region" --query 'LoadBalancers[].[LoadBalancerName,Type]' --output text

check "Non-default VPCs" \
  aws ec2 describe-vpcs --region "$region" --filters Name=isDefault,Values=false \
  --query 'Vpcs[].[VpcId,CidrBlock,Tags[?Key==`Name`]|[0].Value]' --output text

check "S3 buckets (all regions; the state bucket is expected)" \
  aws s3 ls

printf '\nAlso check: Billing > Bills, and Free Tier usage in the console.\n'
