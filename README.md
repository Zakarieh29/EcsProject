# AWS ECS Fargate Deployment Project

## Project Overview

This project demonstrates the deployment of a containerised web application on AWS using Terraform, Docker, Amazon ECS, AWS Fargate and GitHub Actions.

The objective was to build a cloud infrastructure environment that follows common industry practices, including Infrastructure as Code (IaC), private networking, secure HTTPS communication and CI/CD automation.

The application was successfully deployed, tested and accessed over HTTPS before the infrastructure was destroyed to avoid unnecessary AWS costs.

## Architecture

The diagram below illustrates the AWS infrastructure and CI/CD pipeline, including networking, container orchestration, security and monitoring services.

![AWS ECS Fargate Architecture](app/images/aws-ecs-fargate-architecture.png)

> **Architecture Note:** The diagram illustrates a potential multi-AZ architecture. The actual project deployed a single NAT Gateway and one running ECS Fargate task to reduce costs. The additional NAT Gateway and ECS task illustrate potential high-availability improvements.

### How Traffic Flows

1. A user accesses the application through its custom domain.
2. Amazon Route 53 resolves the domain to the Application Load Balancer.
3. Incoming HTTPS traffic reaches the Application Load Balancer through the Internet Gateway.
4. The Application Load Balancer uses a TLS certificate provided by AWS Certificate Manager.
5. The load balancer terminates HTTPS and forwards HTTP traffic to registered targets on port 80.
6. The ECS Fargate task running in a private subnet receives the request.
7. Nginx serves the web application from inside the Docker container.
8. The response is returned to the user through the Application Load Balancer.

The NAT Gateway provides outbound internet connectivity for resources within private subnets. It is not used for incoming website traffic.

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure provider |
| Terraform | Infrastructure as Code |
| Amazon ECS | Container orchestration |
| AWS Fargate | Serverless container hosting |
| Amazon ECR | Container image registry |
| Docker | Application containerisation |
| Nginx | Web server |
| Node.js | Application build environment |
| Amazon VPC | Network isolation |
| Internet Gateway | Public internet connectivity |
| NAT Gateway | Outbound internet connectivity |
| Application Load Balancer | Application traffic distribution |
| Amazon Route 53 | DNS management |
| AWS Certificate Manager | TLS certificate management |
| Amazon CloudWatch | Container logging |
| Amazon S3 | Remote Terraform state storage |
| AWS IAM | Identity and access management |
| GitHub Actions | CI/CD automation |
| OpenID Connect (OIDC) | Secure AWS authentication |
| Git and GitHub | Version control |
| Bash | Command-line operations |

## AWS Infrastructure

The infrastructure was deployed in the AWS London region (`eu-west-2`) using Terraform.

Each infrastructure component was organised into a reusable Terraform module.

### Virtual Private Cloud (VPC)

A custom VPC was created to provide an isolated networking environment for the application.

The networking infrastructure included:

- Two Availability Zones.
- Two public subnets.
- Two private subnets.
- An Internet Gateway.
- A NAT Gateway.
- An Elastic IP address.
- Public and private route tables.
- Security groups.

The public subnets hosted internet-facing infrastructure, while the private subnets provided an isolated environment for the application containers.

### Internet Gateway

An Internet Gateway was attached to the VPC to provide connectivity between the VPC and the internet.

This allowed users to access the internet-facing Application Load Balancer.

### NAT Gateway

A NAT Gateway was deployed within a public subnet to provide outbound internet connectivity for resources running in private subnets.

This allowed ECS Fargate tasks to communicate with AWS service endpoints without requiring public IP addresses.

A single NAT Gateway was deployed to reduce infrastructure costs.

### Route Tables

Public and private route tables were configured to control how network traffic travelled through the VPC.

| Route Table | Destination | Target |
|---|---|---|
| Public | 0.0.0.0/0 | Internet Gateway |
| Private | 0.0.0.0/0 | NAT Gateway |
| Public and Private | VPC network | Local |

The public route table directed internet-bound traffic through the Internet Gateway.

The private route table directed outbound internet traffic through the NAT Gateway.

Local routes allowed resources within the VPC to communicate with each other.

### Security Groups

Security groups were configured to control network access between infrastructure components.

**Application Load Balancer Security Group:**

- Allowed inbound HTTP traffic on port 80.
- Allowed inbound HTTPS traffic on port 443.
- Allowed outbound traffic.

**ECS Security Group:**

- Allowed inbound traffic on port 80 from the Application Load Balancer security group.
- Allowed outbound traffic.
- Prevented direct inbound access from the public internet.

### Application Load Balancer (ALB)

An internet-facing Application Load Balancer was deployed across two public subnets.

The load balancer was configured with:

- An HTTP listener on port 80.
- An HTTPS listener on port 443.
- HTTP-to-HTTPS redirection.
- An ACM TLS certificate.
- An IP-based target group.
- Application health checks.

The Application Load Balancer forwarded incoming requests to healthy ECS tasks running within the private subnets.

### Amazon ECS and AWS Fargate

Amazon Elastic Container Service (ECS) was used to orchestrate and manage the application containers.

AWS Fargate was used as the compute platform, removing the requirement to provision and manage EC2 instances.

The ECS infrastructure included:

- An ECS cluster.
- An ECS task definition.
- An ECS service.
- An ECS task execution IAM role.
- Private subnet placement.
- Application Load Balancer integration.
- CloudWatch logging.

The ECS service maintained the desired number of running application tasks.

| ECS Configuration | Value |
|---|---|
| Launch Type | Fargate |
| CPU | 256 units (0.25 vCPU) |
| Memory | 512 MiB |
| Desired Task Count | 1 |
| Network Mode | awsvpc |
| Container Port | 80 |
| Public IP | Disabled |

### Amazon Elastic Container Registry (ECR)

Amazon ECR was used as a private container image registry.

The application Docker image was built and pushed to ECR using GitHub Actions.

When an ECS task was started, it retrieved the application image from the ECR repository.

### Amazon Route 53

Amazon Route 53 was used to manage DNS records for the application.

A hosted zone and an alias record were configured to direct the application domain to the Application Load Balancer.

This allowed users to access the application using a custom domain instead of the default AWS load balancer DNS address.

### AWS Certificate Manager (ACM)

AWS Certificate Manager was used to provision and manage the TLS certificate for the application.

The certificate was validated using DNS records in Route 53 and attached to the HTTPS listener on the Application Load Balancer.

This provided encrypted communication between users and the load balancer.

### Amazon CloudWatch

Amazon CloudWatch was configured to collect logs generated by the application containers.

The log group was configured with a retention period of seven days.

This provided visibility into application activity and supported troubleshooting.

### AWS Identity and Access Management (IAM)

IAM roles and policies were configured to provide the permissions required by ECS and GitHub Actions.

GitHub Actions authenticated with AWS using OpenID Connect (OIDC).

This removed the requirement to store long-lived AWS access keys within GitHub.

## Terraform and Infrastructure as Code

Terraform was used to provision, configure and manage the AWS infrastructure.

The infrastructure was organised into reusable modules to improve maintainability, readability and reusability.

### Terraform Directory Structure

```text
Infra/
│
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── backend.tf
│
└── modules/
    │
    ├── vpc/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── route53/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── acm/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── alb/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── ecr/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    └── ecs/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### Terraform Modules

| Module | Responsibility |
|---|---|
| VPC | Networking, subnets, gateways and route tables |
| Route 53 | DNS management |
| ACM | TLS certificate provisioning and validation |
| ALB | Load balancing, listeners and target groups |
| ECR | Container image repository |
| ECS | Container orchestration and Fargate deployment |

The root Terraform configuration connects the modules using variables and outputs.

### Remote Terraform State

Terraform state was stored remotely in an Amazon S3 bucket.

The backend was configured with:

- Remote Terraform state storage.
- S3 bucket versioning.
- Server-side encryption using SSE-S3.

Using remote state allows Terraform to access infrastructure state from different environments, including GitHub Actions.

The S3 state bucket was intentionally retained after the infrastructure was destroyed.

## Docker and Application Containerisation

Docker was used to package the application into a portable container image.

A multi-stage Docker build was implemented to separate the application build environment from the runtime environment.

### Build Stage

- Used a Node.js 22 Alpine base image.
- Installed application dependencies.
- Built the application.

### Runtime Stage

- Used an Nginx Alpine base image.
- Copied the compiled application files into the Nginx web server.
- Exposed port 80.
- Served the application using Nginx.

### Docker Build Process

```mermaid
flowchart LR
    A["Application Source Code"] --> B["Node.js Build Stage"]
    B --> C["Compiled Application"]
    C --> D["Nginx Runtime Image"]
    D --> E["Final Docker Image"]
    E --> F["Amazon ECR"]

    classDef source fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef build fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef docker fill:#e0f2fe,stroke:#0284c7,color:#0c4a6e
    classDef aws fill:#ffedd5,stroke:#ea580c,color:#7c2d12

    class A source
    class B,C build
    class D,E docker
    class F aws
```

### Benefits of Multi-Stage Builds

- Smaller final container images.
- Separation of build and runtime dependencies.
- Reduced unnecessary packages.
- Improved portability.
- Consistent application environments.

## CI/CD Pipeline

GitHub Actions was used to automate infrastructure validation, container image builds and infrastructure destruction.

Three main workflows were created to provide greater control over the infrastructure and application lifecycle.

### CI/CD Architecture

```mermaid
flowchart LR
    A["Developer"] --> B["GitHub Repository"]
    B --> C["GitHub Actions"]
    C --> D["Docker Build"]
    D --> E["Amazon ECR"]
    E -->|"Image retrieved when a task starts"| F["Amazon ECS / Fargate"]

    C -.-> G["AWS IAM / OIDC"]
    G -.->|"Temporary credentials"| C

    classDef developer fill:#e0f2fe,stroke:#0284c7,color:#0c4a6e
    classDef github fill:#f3f4f6,stroke:#374151,color:#111827
    classDef docker fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef aws fill:#ffedd5,stroke:#ea580c,color:#7c2d12
    classDef security fill:#fee2e2,stroke:#dc2626,color:#7f1d1d

    class A developer
    class B,C github
    class D docker
    class E,F aws
    class G security
```

### 1. Terraform CI Workflow

**Workflow file:** `.github/workflows/terraform-ci.yml`

This workflow validates the Terraform infrastructure configuration before infrastructure changes are applied.

The workflow performs:

1. Repository checkout.
2. AWS authentication using OIDC.
3. Terraform setup.
4. Terraform formatting checks.
5. Terraform initialisation.
6. Terraform validation.
7. Terraform planning.

The workflow does not automatically apply infrastructure changes.

This provides an opportunity to review proposed infrastructure changes before deployment.

### 2. Application CI/CD Workflow

**Workflow file:** `.github/workflows/app-ci-cd.yml`

This workflow automates the application container build and image publishing process.

The workflow performs:

1. Repository checkout.
2. AWS authentication using OIDC.
3. Authentication with Amazon ECR.
4. Docker image building.
5. Docker image tagging.
6. Pushing the Docker image to Amazon ECR.

The workflow can be triggered by application changes or manually through GitHub Actions.

The published image is available for ECS to retrieve when deploying a new task.

The workflow does not automatically force an ECS service redeployment after publishing a new image.

### 3. Terraform Destroy Workflow

**Workflow file:** `.github/workflows/terraform-destroy.yml`

This workflow was created to automate infrastructure cleanup.

The workflow requires manual execution and a confirmation input of `DESTROY` before proceeding.

The workflow performs:

1. Repository checkout.
2. AWS authentication using OIDC.
3. Terraform initialisation.
4. Terraform destroy planning.
5. Displaying the destroy plan.
6. Applying the destroy plan.

This workflow allowed the deployed infrastructure to be removed after testing was complete.

## Security

Several security practices were implemented throughout the project.

- Application containers were deployed within private subnets.
- ECS tasks did not require public IP addresses.
- Security groups controlled network access.
- ECS inbound traffic was restricted to the Application Load Balancer.
- HTTPS was configured using AWS Certificate Manager.
- HTTP requests were redirected to HTTPS.
- GitHub Actions authenticated using OIDC.
- Long-lived AWS access keys were not required by GitHub Actions.
- Terraform state was stored in an encrypted S3 bucket.
- IAM roles were used to provide permissions to AWS services.

## HTTPS and Custom Domain

The application was successfully deployed and accessed using the following URL:

**https://tm.zakarie-h.com**

The custom domain was configured using Amazon Route 53, with a TLS certificate provided by AWS Certificate Manager.

The Application Load Balancer handled HTTPS traffic and forwarded requests to the application container.

> The application is currently offline because the infrastructure was destroyed after successful testing.

## Project Screenshots

The following screenshots provide evidence of the successful application deployment, HTTPS configuration and GitHub Actions workflows.

### Live Application

The application successfully running on AWS ECS Fargate and accessible through its custom domain using HTTPS.

![Live Application](app/images/website-live.png)

### AWS Certificate Manager

The successfully issued and validated TLS certificate used by the Application Load Balancer.

![AWS Certificate Manager](app/images/acm-certificate.png)

### Terraform CI Workflow

The Terraform CI workflow successfully completing infrastructure validation and planning.

![Terraform CI Workflow](app/images/terraform-ci-success.png)

### Application CI/CD Workflow

The application workflow successfully building and pushing the Docker image to Amazon ECR.

![Application CI/CD Workflow](app/images/app-ci-cd-success.png)

### Terraform Destroy Workflow

The Terraform Destroy workflow successfully removing the deployed infrastructure.

![Terraform Destroy Workflow](app/images/terraform-destroy-success.png)

## Deployment and Testing

The infrastructure and application were successfully deployed and tested.

The following checks were completed:

- [x] Terraform configuration validated successfully.
- [x] AWS infrastructure provisioned successfully.
- [x] Docker image built successfully.
- [x] Docker image pushed to Amazon ECR.
- [x] ECS cluster and service deployed.
- [x] ECS Fargate task running successfully.
- [x] ECS service reached a stable state.
- [x] Application Load Balancer health checks passed.
- [x] Route 53 DNS resolution configured.
- [x] ACM certificate successfully validated.
- [x] HTTPS application access confirmed.
- [x] GitHub Actions workflows completed successfully.
- [x] Infrastructure successfully destroyed after testing.

### Application Connectivity Test

The following command was used to verify that the application was accessible over HTTPS.

```bash
curl -I https://tm.zakarie-h.com
```

The application returned a successful HTTP response.

```text
HTTP/1.1 200 OK
Server: nginx
```

This confirmed that the application was successfully accessible through the configured AWS infrastructure.

## Challenges and Troubleshooting

Throughout the project, several technical challenges were encountered and resolved.

### Terraform Module Dependencies

Infrastructure components depended on resources created by other Terraform modules.

Variables and outputs were used to pass information between modules and establish the required dependencies.

### AWS Region Configuration

The ECR repository was initially located in a different AWS region from the Terraform configuration.

A repository was established in the London region (`eu-west-2`) to maintain consistency across the infrastructure.

### ACM Certificate Validation

Challenges were encountered when configuring DNS validation for the ACM certificate.

The Terraform configuration was updated to correctly process the certificate's domain validation records and create the required Route 53 records.

### Container Port Configuration

The application container port and Application Load Balancer target group port needed to be aligned.

The configuration was updated to ensure that traffic was correctly forwarded to the Nginx web server on port 80.

### GitHub Actions Authentication

GitHub Actions was configured to authenticate with AWS using OpenID Connect (OIDC).

This required configuring an IAM identity provider, IAM role, trust policy and the permissions required by the workflows.

### IAM Permissions

Permission-related issues were encountered during infrastructure management and destruction.

The relevant IAM policies were updated to provide the permissions required by Terraform.

### ECR Repository Destruction

Terraform initially encountered an issue destroying the ECR repository because it contained Docker images.

The existing images were removed, and the Terraform ECR configuration was updated to support repository deletion during infrastructure cleanup.

These challenges provided practical experience in troubleshooting cloud infrastructure and understanding how different AWS services interact.

## Cost Management and Infrastructure Cleanup

Cloud cost management was an important consideration throughout the project.

To reduce unnecessary AWS charges:

- A single NAT Gateway was deployed.
- The ECS service was configured with one running task.
- Infrastructure was deployed for testing and validation.
- A dedicated Terraform Destroy workflow was created.
- The deployed application infrastructure was destroyed after testing.
- Unused ECR images and repositories were removed.
- AWS CLI commands were used to check for remaining project resources.

The Terraform state S3 bucket was intentionally retained.

## Project Status

| Component | Status |
|---|---|
| Infrastructure Deployment | Completed |
| Application Deployment | Completed |
| HTTPS Configuration | Completed |
| Terraform CI Workflow | Successful |
| Application CI/CD Workflow | Successful |
| Terraform Destroy Workflow | Successful |
| Infrastructure Cleanup | Completed |
| Live Application | Offline to reduce costs |

> The application is not currently running on AWS. It was successfully deployed, tested and subsequently destroyed to avoid unnecessary ongoing infrastructure costs.

## Future Improvements

Potential improvements to this project include:

- Implementing separate development, staging and production environments.
- Adding automated ECS service redeployment to the application pipeline.
- Implementing manual approval stages for production deployments.
- Configuring ECS Service Auto Scaling.
- Deploying multiple ECS tasks across Availability Zones.
- Deploying a NAT Gateway in each Availability Zone for improved resilience.
- Implementing blue-green deployments.
- Adding automated application testing.
- Adding container vulnerability scanning to the CI/CD pipeline.
- Configuring CloudWatch alarms and monitoring dashboards.
- Implementing AWS WAF for additional application protection.
- Further refining IAM permissions using the principle of least privilege.
- Implementing Terraform state locking.
- Exploring VPC endpoints to reduce NAT Gateway dependency.

## Skills Demonstrated

This project provided hands-on experience with:

- AWS cloud infrastructure.
- Infrastructure as Code.
- Terraform module development.
- Cloud networking.
- VPC architecture.
- Public and private subnet configuration.
- Route tables and network gateways.
- Containerisation.
- Container orchestration.
- CI/CD pipeline development.
- GitHub Actions.
- Identity and Access Management.
- Secure cloud authentication.
- DNS and HTTPS configuration.
- Application load balancing.
- Cloud monitoring and logging.
- Infrastructure troubleshooting.
- Cloud cost optimisation.
- Infrastructure lifecycle management.

## Key Takeaways

This project strengthened my understanding of how cloud infrastructure, networking, containerisation and automation work together to deliver a secure and accessible application.

It also provided practical experience in building and troubleshooting infrastructure using tools and practices commonly found in Cloud Engineering and DevOps environments.

The project demonstrates the infrastructure lifecycle, from provisioning and application deployment through to testing, troubleshooting and automated infrastructure cleanup.