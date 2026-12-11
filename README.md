# ECS Fargate Microservices (Terraform + Docker)

A modular Infrastructure-as-Code (IaC) and containerized microservices architecture built with **Node.js**, **Docker**, and **Terraform**. The system runs three decoupled services (**`auth`**, **`orders`**, and **`notifications`**) on **Amazon ECS (AWS Fargate)** behind an **Application Load Balancer**, using **AWS Cloud Map** for internal service discovery, **Amazon ElastiCache (Redis)** for shared session/cache state, **AWS Secrets Manager** for runtime secrets, **AWS X-Ray** for distributed tracing, and **AWS CodePipeline + CodeDeploy** for automated Blue/Green deployments.

---

## Architecture Overview

```text
Internet
   │
   ▼
[ Application Load Balancer (Public Subnets — Ports 80 & 8080) ]
   ├── /auth*          ──► Target Group (Blue / Green) ──► ECS Fargate: auth (3001)
   ├── /orders*        ──► Target Group (Blue / Green) ──► ECS Fargate: orders (3002)
   └── /notifications* ──► Target Group (Blue / Green) ──► ECS Fargate: notifications (3003)

[ Private Subnets (Multi-AZ) ]
   ├── ECS Fargate Tasks (assign_public_ip = false)
   │     ├── Service Container + AWS X-Ray Daemon Sidecar (UDP 2000)
   │     └── Service-to-Service DNS via AWS Cloud Map (<service>.service.local)
   ├── AWS Cloud Map Private DNS Namespace
   ├── Amazon ElastiCache (Redis 7.1, cache.t3.micro — TCP 6379)
   └── Outbound Internet via NAT Gateway (ECR image pulls & CloudWatch Logs)

[ Shared Control, Security & Delivery Plane ]
   ├── Amazon ECR (per-service repositories with scan-on-push)
   ├── Amazon CloudWatch Logs (/ecs/<project>/<service>)
   ├── AWS Secrets Manager (<project>/app-secrets)
   ├── Least-Privilege IAM (separate Task Execution Role & Task Runtime Role)
   └── AWS CodePipeline + AWS CodeDeploy (ECS Blue/Green + auto-rollback)
```

---

## Repository Structure

```text
.
├── .gitignore
├── docker-compose.yml
├── README.md
├── docs/
│   └── architecture.md
├── services/
│   ├── auth/
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── src/index.js
│   ├── orders/
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── src/index.js
│   └── notifications/
│       ├── Dockerfile
│       ├── package.json
│       └── src/index.js
└── infra/
    └── terraform/
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        ├── versions.tf
        └── modules/
            ├── network/        # Multi-AZ VPC, public/private subnets, IGW, NAT, SGs, Cloud Map DNS
            ├── ecs_cluster/    # ECS Fargate cluster, ECR repos, CloudWatch logs, Secrets Manager, IAM roles
            ├── app_services/   # ALB, Blue/Green target groups, listener rules, ElastiCache Redis, ECS tasks/services
            └── cicd/           # S3 artifact store, CodeDeploy Blue/Green apps/groups, CodePipeline pipelines
```

---

## Microservices Breakdown

| Service | Port | ALB Path | Purpose |
| :--- | :--- | :--- | :--- |
| **`auth`** | `3001` | `/auth*` | Health checks and authentication/session endpoints |
| **`orders`** | `3002` | `/orders*` | Order creation/listing and downstream call to `notifications` |
| **`notifications`** | `3003` | `/notifications*` | Notification dispatch and delivery log |

All container images use multi-stage `node:22-alpine` Dockerfiles and execute under a non-root user (`appuser`).

---

## Key Design & Security Decisions

* **Private Compute Isolation:** ECS Fargate tasks run strictly inside private subnets (`assign_public_ip = false`) with no direct internet exposure; external traffic enters only through the public ALB.
* **Least-Privilege Security Groups:**
  * ALB accepts inbound HTTP (`80`, `8080`) from `0.0.0.0/0`.
  * Fargate tasks accept ports `3001`–`3003` only from the ALB security group and internal VPC CIDR.
  * ElastiCache Redis accepts port `6379` exclusively from the Fargate tasks security group.
* **Separated IAM Roles:**
  * **Task Execution Role:** Scoped to ECS infrastructure operations (pulling images from ECR and writing logs to CloudWatch).
  * **Task Runtime Role:** Scoped to application runtime needs (`secretsmanager:GetSecretValue` on the specific application secret ARN and X-Ray telemetry permissions).
* **Zero-Downtime Blue/Green Releases:** ECS services use the `CODE_DEPLOY` deployment controller paired with Blue/Green target groups, a production listener (`80`), a test listener (`8080`), and automatic rollback on deployment failure or alarm triggers.

---

## Local Verification (Docker Compose)

Run and test all three services locally on a shared Docker bridge network:

```bash
# Build and start containers
docker compose up --build -d

# Verify health endpoints
curl -s http://localhost:3001/health
curl -s http://localhost:3002/health
curl -s http://localhost:3003/health

# Create an order (triggers internal call from orders -> notifications)
curl -s -X POST http://localhost:3002/orders \
  -H "Content-Type: application/json" \
  -d '{"item":"cloud-lab-pass","quantity":1,"username":"ahmed"}'

# Verify recorded notification
curl -s http://localhost:3003/notifications
```

Stop and remove local containers when done:

```bash
docker compose down
```

---

## Terraform Usage

Initialize, format, and validate the infrastructure code:

```bash
cd infra/terraform
terraform init
terraform fmt -recursive
terraform validate
```

### Configuration Variables (`infra/terraform/variables.tf`)

| Variable | Default | Description |
| :--- | :--- | :--- |
| `aws_region` | `us-east-1` | Target AWS deployment region |
| `project_name` | `ecs-microservices` | Prefix applied to all AWS resources |
| `vpc_cidr` | `10.20.0.0/16` | CIDR block for the custom VPC |
| `service_discovery_domain` | `service.local` | Private DNS namespace in AWS Cloud Map |

### Deployment & Cost Cleanup

When deploying to an AWS account:

1. Build and push each service image to its corresponding ECR repository URL from `terraform output ecr_repository_urls`.
2. Review changes with `terraform plan` before running `terraform apply`.
3. **Cost Warning:** Stateful and managed networking resources (NAT Gateway, Application Load Balancer, ECS Fargate tasks, and ElastiCache Redis) incur hourly AWS charges while active. Always run `terraform destroy` after testing to prevent ongoing charges.