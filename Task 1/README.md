# Assumptions
- The local app uses React frontend + FastAPI backend + SQLite. For production setup, SQLite is replaced with Amazon RDS Aurora because SQLite is not production-suitable.
- Solve Intelligence already has applications running on Amazon ECS. Therefore, condidering Amazon ECS for compute layer.
- App will process sensitive documents and it must be protected (encryption at rest & transit).
- The team is small. Hence, the solution will be designed for low operational overhead, managed services, and automation.
- Intially, there will be 1K+ concurrent users anf they will grow to 10K+.
- The solution will consider SOC 2 requirement such as strong logging, access controls, monitoring, encryption and formal change control.
- For infra developement, following resources already exists:
    - VPC
    - ACM certificate
    - Amazon Cognito for user authentication

---

# Solution Overview
**Frontend / Presentation Tier**
In this architecture, the React frontend is built as static assets and hosted on Amazon S3. Amazon CloudFront is used as the global CDN layer to provide low-latency access for users across the US, Europe, and Asia. CloudFront integrates with AWS WAF to filter malicious traffic that helps meet SOC 2 security controls around perimeter protection. Route 53 provides DNS with health checks and HTTPS termination is handled through AWS Certificate Manager to ensure secure end-to-end communication. 

**Business Logic / Compute Tier**
The backend FastAPI service runs on Amazon ECS using AWS Fargate that provides a serverless container environment that eliminates the operational burden of managing EC2 instances. ECS tasks run in private subnets across multiple Availability Zones and are fronted by an Application Load Balancer (ALB). ECS Service Auto Scaling adjusts the number of Fargate tasks based on request-rate metrics that allows the platform to comfortably handle the required 1,000+ concurrent users and scale toward 10,000+ as demand grows. Sensitive credentials such as OpenAI API key, user credentials are stored in AWS Secrets Manager and encrypted using KMS. Logging and monitoring is  provided by native AWS CloudWatch service.

**Backend / Data Tier**
Amazon Aurora PostgreSQL is used to provide a fully managed, multi-AZ and fault-tolerant database. To handle high connection volumes during spikes, the backend connects via Amazon RDS Proxy that improves performance and resilience. User uploaded documents and application files are stored in Amazon S3 with bucket policies, server-side encryption using KMS and versioning to meet SOC 2 requirements. 

**Infrastructure**
All infrastructure is managed through Terraform. Github Actions pipeline for pushing new container images to Amazon ECR and triggering rolling deployments on ECS. 

---

# Architecure Diagram
![Architecture Diagram](architecture.jpg)
---

# Solution Workflow
- The React frontend is packaged into static assets and uploaded to an Amazon S3 bucket configured for secure static website hosting.
- Amazon CloudFront is placed in front of the S3 bucket to provide global content delivery. Amazon CloudFront reduces latency for users in the US, Europe and Asia while keeping infrastructure centralized in one region.
- CloudFront integrates with AWS WAF to block malicious requests and enforces SOC 2 perimeter security controls to protect the application from common web exploits.
- Route 53 manages DNS resolution and routes traffic ot CloudFront.
- HTTPS is enforced end-to-end using ACM issued TLS certificates attached to CloudFront that ensures encrypted communication and compliance with security requirements.
- The application uses Amazon Cognito to authenticate users that issues secure JWT tokens that the frontend attaches to every API request for strong identity management and access control.
- Users interact with the frontend to submit inputs or trigger actions which the UI sends to the backend over secure HTTPS via the Application Load Balancer.
- Backend logic is implemented using FastAPI running inside containerized workloads hosted on Amazon ECS with AWS Fargate that removes the need to manage servers and aligning with the requirement for operational simplicity.
- ECS services run across multiple private subnets in different Availability Zones that increases reliability and ensures that the compute resources remain protected within the VPC.
- The Application Load Balancer distributes incoming traffic across multiple ECS tasks that performes health checks and automatically removes unhealthy containers from rotation.
- ECS Service Auto Scaling monitors request count metrics to automatically scale Fargate tasks up or down that ensures support for a baseline of 1,000+ concurrent users and capacity to scale to 10,000+ during growth or peak events.
- Sensitive secrets such as the OpenAI API key are stored in AWS Secrets Manager and injected as environment variables securely at runtime.
- The FastAPI backend processes user requests, interacts with external APIs, applies business logic and performs necessary validation and transformation tasks.
- Application logs and metrics are captured by CloudWatch to provide full observability and help diagnose performance or functional issues.
- Persistent application data is stored in Amazon Aurora PostgreSQL which automatically scales based on load and provides multi-AZ durability to meet the 99.9% uptime requirement.
- The backend communicates with Aurora through Amazon RDS Proxy that reduces connection overhead, improves throughput and maintains stability during traffic spikes.
- User-uploaded documents, artifacts or application-generated files are stored in Amazon S3 with strict bucket policies, server-side encryption (KMS) and versioning for secure and compliant data storage.
- All infrastructure components including ECS services, ALB, Aurora, RDS Proxy, VPC networking and IAM policies are provisioned through Terraform.
- Github Actions pipelines build container images, push them to Amazon ECR and trigger rolling deployments on ECS that enables safe and automated release management.
- This end-to-end workflow ensures the application operates with high availability, global performance, strict security, minimal operational overhead and seamless coordination across the frontend, backend and data layers.

---

# Meeting the requirements
Below is the list requirement and how the architecture meets it.
- Handle 1k -> 10k+ concurrent users
    - ECS Fargate tasks: horizontally scale based on Request count with Service Auto Scaling.
    - Application Load Balancer supports high throughput.
    - Use Aurora Postgres to handle DB connection and use RDS Proxy to reduce DB connection pressure.
    - CloudFront's edge location caching reduces load on backend for static assets and cached API responses.
- 99.9% uptime SLA
    - Deploy services in multi-AZ within a region
    - ALB + ECS across AZs. Aurora Multi-AZ with failover.
    - Health checks, automatic failover, CloudWatch Alarms + autoscaling and backups.
- Global user base (US, Europe, Asia)
    - CloudFront with edge location for service global traffic with low latency.
- SOC 2 compliance
    - IAM least privilege, roles for ECS tasks.
    - End to end data in transit encryption using ACM.
    - Data in rest encryption using KMS.
    - Secrets in Secrets Manager
- Logging & Monitoring
    - CloudWatch Logs, metrics and  Alarms
- Network Controls
    - VPC with private subnets for containers and DBs. ALB in public subnets.
    - Security Groups & NACLs, strict ingress/egress rules.
- Fast iteration (multiple deploys/day)
    - ECR + GitHub Actions for CI building images and publishing.
    - Terraform for infra changes, with plan -> review -> apply gating.
    - ECS rolling deployments.

---

# Alternative Solutions?
- **EKS (Kubernetes):** Amazon EKS provides full Kubernetes flexibility, strong portability and access to a large ecosystem of extensions and tooling. However, the operational complexity of managing clusters, node scaling, upgrades and add ons is significant for a small engineering team that makes it less suitable than a simpler Fargate based ECS design.
- **AWS App Runner:** AWS App Runner offers an extremely simplified way to deploy and scale container based applications with minimal configuration effort. Although it is attractive for simplicity, it does not provide the same level of control over VPC networking, private connectivity, traffic routing and security isolation that this application requires for handling sensitive data under SOC 2 controls.
- **Lambda with API Gateway:** A serverless design using AWS Lambda and API Gateway could greatly reduce infrastructure management effort and provide automatic scaling based on demand. However, the FastAPI backend regularly performs longer running operations and may handle larger payloads that makes Lambda execution limits and cold start behavior unsuitable for the real time needs of this editor and review workflow. Also, Lambda has limitation on concurrent executions.
- **EC2 Autoscaling with ECS EC2 Mode:**  Running ECS tasks on EC2 instances through an autoscaling group could lower compute costs at high scale and provide more control over the underlying infrastructure. The downside is that the team would need to manage operating system patching, instance updates, capacity reservations and failure handling.

---

# Scope for enhancement (future improvements)
- Active-active multi-region with data partitioning or conflict resolution for full regional failover.
- Data Loss Prevention (DLP) and automatic PII scanning for document storage.
- Customer-managed HSM (CloudHSM) for higher security guarantees of keys.
- Automated compliance evidence tooling (AWS Audit Manager) to prepare SOC 2 artifacts.
- Service Mesh (for example, App Mesh) for richer observability and service-to-service mTLS in future.
- Observability improvements: Prometheus and grafana with Opentelemetry for tracing.
- Cost optimization: use Savings Plans, right-size tasks, use Spot for non-critical workers and VPC gatewaye for s3 access (free).
- Zero trust / Identity-aware proxy (for example: AWS PrivateLink (S3, Secrets manager)) for internal APIs.
