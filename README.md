This repository contains Terraform infrastructure-as-code for provisioning a highly available, secure and scalable AWS architecture built around Amazon ECS with AWS Fargate.

It defines and manages the foundational AWS resources required to run containerized workloads in a production-ready environment, following AWS best practices for security, availability, and operational excellence.

# Architecture Diagram
![Architecture Diagram](architecture-diagram.jpg)

# Architecture Overview

The infrastructure is deployed within a single AWS account and is logically divided into edge, compute, storage, security and observability layers.

## Edge and  Networking Layer
- **Amazon Route 53:** Provides DNS resolution for public-facing endpoints.
- **Amazon CloudFront:** Acts as the global edge caching and content delivery layer that reduces latency and improves performance for end users.
- **AWS WAF:** Integrated with CloudFront to provide web application firewall protection against common attack vectors and malicious traffic.
- **AWS Certificate Manager (ACM):** Manages TLS certificates used for HTTPS termination and in-transit encrypted traffic.

## Compute Layer
- **Amazon ECS (Elastic Container Service):** Provides container orchestration for running workloads.
- **AWS Fargate:** Serverless compute engine for containers, eliminating the need to manage EC2 instances.
- **ECS Services:** Ensure the desired number of tasks are running and support rolling updates.
- **Application Load Balancer (ALB):** Routes incoming traffic to ECS tasks and performs health checks.
- **ECS Task Definitions:** Define container runtime configuration, resource limits, and environment configuration.
- **ECS Service Auto Scaling:** Dynamically scales the number of running tasks based on load metrics.

Storage & Data Layer
- **Amazon Aurora PostgreSQL:** Fully managed relational database with multi-AZ availability and fault tolerance.
- **Amazon S3:** Used for object storage such as static assets and documents, with:
    - Server-side encryption
    - Versioning
    - Restricted access via IAM and bucket policies
- **Amazon ECR (Elastic Container Registry):** Stores container images consumed by ECS task definitions.

## Security & Secrets Management
- **AWS IAM:** Implements least-privilege access control across services and components.
- **AWS Secrets Manager:** Securely stores sensitive configuration values and secrets, injected into ECS tasks at runtime.
- **AWS KMS (Key Management Service):** Provides encryption keys for Secrets Manager, S3 and database storage for in-rest encryption.
- **Private Networking:** ECS tasks and databases run in private subnets, preventing direct public access.

## Observability & Operations
- **Amazon CloudWatch Logs:** Centralized logging for ECS tasks and infrastructure components.
- **Amazon CloudWatch Metrics and Alarms:** Enables monitoring, alerting, and operational visibility across the stack.
- **Amazon SNS:** Deliveres notifications from CloudWatch alarms across all infrastructure components.
