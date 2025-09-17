
# AWS 3-Tier Mini-Project (Terraform + CloudWatch + GitHub Actions)

This starter repo provisions a simple 3-tier-ish stack:
- **VPC** with public & private subnets
- **Web tier**: one EC2 (public subnet) running Nginx
- **App tier**: (optional) app runs on the same EC2 for simplicity
- **DB tier**: RDS PostgreSQL (private subnets, not publicly accessible)
- **S3**: bucket for logs/assets
- **IAM**: EC2 instance role (S3 read + CloudWatch agent)
- **Monitoring**: CloudWatch Alarms + SNS notifications
- **CI/CD**: GitHub Actions to plan/apply via OIDC role assumption

> NOTE: This is a minimal lab for learning. Review limits, costs, and security before using in a real environment.

---

## Prereqs
- Terraform >= 1.5
- AWS account + credentials
- A verified email for SNS alerts
- A GitHub repo (if you’ll use the Actions workflow)

## Variables to set
Create a `terraform.tfvars` with values like:
```hcl
project        = "playngo-mini"
region         = "eu-west-1"
azs            = ["eu-west-1a", "eu-west-1b"]
my_ip_cidr     = "X.X.X.X/32"  # your home IP for SSH
key_pair_name  = "my-keypair"  # existing EC2 key pair name
alert_email    = "you@example.com"
github_org     = "your-org-or-user"
github_repo    = "your-repo-name"
db_username    = "appuser"
db_password    = "ChangeMe_Secure!"
```

## Quick start
```bash
cd terraform
terraform init
terraform plan
terraform apply
```
Outputs include:
- `web_public_ip`
- `s3_bucket_name`
- `rds_endpoint`

Visit: `http://<web_public_ip>`

## Teardown
```bash
terraform destroy
```
> If destroy fails due to S3 not empty, empty the bucket first.

## CI/CD via GitHub Actions (optional)
- Push this repo to GitHub
- In AWS, the Terraform will create a role (`github_actions_role`) that your GH workflow can assume via OIDC.
- In GitHub repo settings, add the following Actions permission: **Read and write permissions** for workflows (or keep default and rely on role).
- Update `.github/workflows/infra.yml` `aws-region` & TF workspace if needed.

## Cost & safety
- Use **t4g.micro** or **t3.micro** where possible.
- NAT Gateways are intentionally **not** created to avoid cost.
- RDS is in private subnets and not public.
- Security groups are least-privilege for the lab.