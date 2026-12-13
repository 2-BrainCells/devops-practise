# Phase 6 practice files

| File | Use |
| --- | --- |
| `check-leftovers.sh` | After every `terraform destroy`: lists EC2, volumes, IPs, NAT gateways, load balancers, VPCs and buckets still in the account |

The Terraform exercises build on the answer key's layout, so start from an empty folder and write your own `main.tf` first. Order:

1. Level 1: `../../solutions/hello-ops/terraform/docker-local/` (no cloud)
2. Session 3: create an admin IAM user with MFA in the console; stop using root; set a budget alert
3. Session 6 / Level 2: `terraform/aws/bootstrap` once, then `terraform/aws/envs/dev`
4. Level 3: drift (change a security group rule in the console, then `terraform plan`), `terraform/aws/import-example`, and the `terraform.yml` workflow

Drift drill, step by step:

```bash
cd terraform/aws/envs/dev && terraform apply
# Console: EC2 > Security groups > dev-hello-ops-app > add inbound rule 8080 from 0.0.0.0/0
terraform plan        # shows Terraform wants to REMOVE the rule you added by hand
# Decide: keep it (add it to the code) or let `terraform apply` remove it
```
