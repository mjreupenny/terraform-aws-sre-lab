# terraform-aws-sre-lab

A hands-on SRE lab using Terraform + LocalStack to simulate AWS infrastructure locally — no cloud costs required.

## What's Built

| Component | Resource | SRE Concept |
|---|---|---|
| VPC | VPC, subnets, route tables, IGW | Network isolation, multi-AZ |
| ALB | Application Load Balancer + health checks | Traffic distribution, fault tolerance |
| EC2 | Launch template + Auto Scaling Group | Horizontal scaling, self-healing |
| CloudWatch | CPU alarms + scaling policies | Observability, auto-remediation |

## Architecture

```
Internet
    │
    ▼
[ALB - public subnets]
    │
    ├── AZ-a: [EC2 ASG] private subnet
    └── AZ-b: [EC2 ASG] private subnet
```

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/)
- [Terraform >= 1.7](https://developer.hashicorp.com/terraform/install)
- [LocalStack CLI](https://docs.localstack.cloud/getting-started/installation/) (optional but useful)

## Quick Start

### 1. Start LocalStack

```bash
docker-compose up -d
# Verify it's healthy
curl http://localhost:4566/_localstack/health
```

### 2. Init and Apply

```bash
cd environments/local
terraform init
terraform plan
terraform apply -auto-approve
```

### 3. Verify

```bash
# List VPCs
aws --endpoint-url=http://localhost:4566 ec2 describe-vpcs

# List ALBs
aws --endpoint-url=http://localhost:4566 elbv2 describe-load-balancers

# List ASGs
aws --endpoint-url=http://localhost:4566 autoscaling describe-auto-scaling-groups
```

### 4. Tear Down

```bash
terraform destroy -auto-approve
docker-compose down
```

## Module Structure

```
modules/
├── vpc/     # VPC, subnets, route tables, IGW
├── alb/     # ALB, security group, target group, listener
└── ec2/     # Launch template, ASG, CloudWatch alarms, scaling policies

environments/
├── local/   # LocalStack (dev/test)
└── prod/    # Real AWS (swap provider endpoints, add S3 backend)
```

## Extending This Lab

- [ ] Add NAT Gateway to `environments/prod` for private subnet egress
- [ ] Add S3 remote state + DynamoDB locking for `prod`
- [ ] Add RDS module with multi-AZ failover
- [ ] Add Prometheus + Grafana via `docker-compose` for metrics
- [ ] Add chaos engineering scripts (random instance termination)
- [ ] Add runbooks in `/docs/runbooks/`

## SRE Concepts Demonstrated

- **High Availability**: Multi-AZ subnets, ASG across two AZs
- **Self-Healing**: ELB health checks remove unhealthy instances automatically
- **Auto-Scaling**: CloudWatch alarms trigger scale-out/in on CPU thresholds
- **Zero-Downtime Deploys**: Rolling instance refresh with min 50% healthy
- **Least Privilege**: EC2 instances only reachable from ALB security group
- **Infrastructure as Code**: 100% reproducible, version-controlled infrastructure

## License

MIT
