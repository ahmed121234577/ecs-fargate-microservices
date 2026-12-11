# Architecture Overview — ECS Fargate Microservices

## 1. High-Level Topology

The system deploys three containerized Node.js microservices (**`auth`**, **`orders`**, and **`notifications`**) on **Amazon ECS (AWS Fargate)** inside a multi-AZ VPC, provisioned modularly with **Terraform**.

```text
Internet
   │
   ▼
[ Application Load Balancer (Public Subnets, Ports 80 & 8080) ]
   ├── /auth*          ──► Target Group (Blue / Green) ──► ECS Fargate: auth (3001)
   ├── /orders*        ──► Target Group (Blue / Green) ──► ECS Fargate: orders (3002)
   └── /notifications* ──► Target Group (Blue / Green) ──► ECS Fargate: notifications (3003)

[ Private Subnets (Multi-AZ) ]
   ├── ECS Fargate Tasks (assign_public_ip = false)
   │     ├── App Container + X-Ray Daemon Sidecar (UDP 2000)
   │     └── Service-to-service calls via AWS Cloud Map (<service>.<domain>)
   ├── AWS Cloud Map Private DNS Namespace
   ├── Amazon ElastiCache (Redis 7.1, cache.t3.micro) on TCP 6379
   └── Outbound Internet via NAT Gateway (ECR pulls, CloudWatch logs, external calls)

[ Shared Control & Delivery Plane ]
   ├── Amazon ECR (container image repositories + scan on push)
   ├── Amazon CloudWatch Logs (/ecs/<project>/<service>)
   ├── AWS Secrets Manager (<project>/app-secrets)
   └── AWS CodePipeline + AWS CodeDeploy (ECS Blue/Green + auto rollback)
2. Core Components & Responsibilities
Networking (modules/network): Creates a custom VPC (10.20.0.0/16 default) across two Availability Zones with public subnets (ALB), private subnets (Fargate tasks and Redis), an Internet Gateway, a NAT Gateway, security groups, and an AWS Cloud Map private DNS namespace (service.local default).

Cluster, Registry, Logs & IAM (modules/ecs_cluster): Provisions the ECS Fargate cluster with Container Insights, per-service ECR repositories with image scanning on push, CloudWatch log groups, a Secrets Manager secret, and separated IAM roles:

Task Execution Role: Used by the ECS agent to pull container images from ECR and ship container logs to CloudWatch.

Task Runtime Role: Grants application tasks scoped runtime permissions (secretsmanager:GetSecretValue on the app secret ARN and X-Ray telemetry permissions).

Application Tier, Routing & Caching (modules/app_services): Configures the public ALB with path-based routing rules (/auth*, /orders*, /notifications*), Blue and Green target groups per service, a test listener on port 8080, AWS Cloud Map service discovery registrations, an ElastiCache Redis cluster in the private subnets, and Fargate task definitions including an xray-daemon sidecar.

Blue/Green CI/CD (modules/cicd): Sets up an S3 artifact store, CodeDeploy ECS applications and deployment groups (with automatic rollback on failure/alarm), and CodePipeline pipelines per service.

3. Security & Operational Boundaries
Private Compute Placement: Fargate tasks run in private subnets with assign_public_ip = false; external ingress enters only through the ALB security group.

Least-Privilege Security Groups: Redis accepts port 6379 only from the Fargate tasks security group, and Fargate tasks accept application ports (3001–3003) from the ALB security group and intra-VPC traffic.

Runtime Secret Handling: Application secrets live in AWS Secrets Manager rather than hardcoded in source code or container images.
