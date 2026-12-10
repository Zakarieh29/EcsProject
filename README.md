# AWS ECS Fargate Deployment Project

## Project Overview

This project demonstrates how to deploy a web application to AWS using Docker, Terraform, Amazon ECS and AWS Fargate.

The aim was to build a modular cloud infrastructure project and automate parts of the deployment process using GitHub Actions.

The application was successfully deployed and tested using HTTPS. Once testing was complete, the infrastructure was destroyed to avoid unnecessary AWS costs.

## Architecture

The diagrams below show how the application was accessed and how the deployment process worked.

### 1. Application Architecture

This diagram shows what happened when someone visited the website.

```mermaid
flowchart TB
    User(["👤 User / Web Browser"])
    DNS["🌐 Amazon Route 53<br/>Resolves the domain"]
    ALB["⚖️ Application Load Balancer<br/>Public subnets"]
    ACM["🔒 AWS Certificate Manager<br/>HTTPS certificate"]
    TG["🎯 Target Group<br/>Forwards traffic to port 80"]
    ECS["☁️ Amazon ECS Service<br/>AWS Fargate"]
    Container["🐳 Docker Container<br/>Nginx"]
    App["💻 Web Application"]

    subgraph VPC["🛜 Amazon VPC"]
        direction TB
        subgraph Public["Public Subnets"]
            ALB
        end

        subgraph Private["Private Subnets"]
            ECS
            Container
            App
        end

        TG
    end

    User -->|"HTTPS request"| DNS
    DNS -->|"Resolves to ALB"| ALB
    ACM -.->|"Provides TLS certificate"| ALB
    ALB -->|"Forwards HTTP traffic"| TG
    TG --> ECS
    ECS --> Container
    Container --> App

    classDef user fill:#dbeafe,stroke:#2563eb,color:#1e3a8a,stroke-width:2px
    classDef dns fill:#fef3c7,stroke:#d97706,color:#78350f,stroke-width:2px
    classDef network fill:#ffedd5,stroke:#ea580c,color:#7c2d12,stroke-width:2px
    classDef security fill:#dcfce7,stroke:#16a34a,color:#14532d,stroke-width:2px
    classDef compute fill:#ede9fe,stroke:#7c3aed,color:#4c1d95,stroke-width:2px
    classDef app fill:#fce7f3,stroke:#db2777,color:#831843,stroke-width:2px

    class User user
    class DNS dns
    class ALB,TG network
    class ACM security
    class ECS compute
    class Container,App app

    style VPC fill:#f1f5f9,stroke:#64748b,stroke-width:2px
    style Public fill:#fff7ed,stroke:#ea580c,stroke-width:2px
    style Private fill:#f5f3ff,stroke:#7c3aed,stroke-width:2px
```

**How the request flows:**

1. A user visits the application using its domain name.
2. Route 53 resolves the domain to the Application Load Balancer.
3. The ALB uses the ACM certificate to provide a secure HTTPS connection.
4. The ALB forwards the request to the target group.
5. The target group directs traffic to the ECS service.
6. ECS runs the Docker container using AWS Fargate.
7. Nginx serves the web application to the user.

### 2. CI/CD Architecture

This diagram shows how the application image was built and uploaded to AWS.

```mermaid
flowchart LR
    Developer["👨‍💻 Developer"]
    GitHub["📁 GitHub Repository"]
    Actions["⚙️ GitHub Actions<br/>Build workflow"]
    Docker["🐳 Docker Image"]
    ECR["📦 Amazon ECR"]
    ECS["☁️ Amazon ECS / Fargate"]
    App["🚀 Running Application"]

    Developer -->|"Push code"| GitHub
    GitHub -->|"Triggers workflow"| Actions
    Actions -->|"Builds image"| Docker
    Docker -->|"Pushes image"| ECR
    ECR -->|"Image pulled by ECS"| ECS
    ECS --> App

    classDef developer fill:#dbeafe,stroke:#2563eb,color:#1e3a8a,stroke-width:2px
    classDef source fill:#f3e8ff,stroke:#9333ea,color:#581c87,stroke-width:2px
    classDef automation fill:#fef3c7,stroke:#d97706,color:#78350f,stroke-width:2px
    classDef container fill:#ffedd5,stroke:#ea580c,color:#7c2d12,stroke-width:2px
    classDef registry fill:#dcfce7,stroke:#16a34a,color:#14532d,stroke-width:2px
    classDef deployment fill:#ede9fe,stroke:#7c3aed,color:#4c1d95,stroke-width:2px
    classDef running fill:#fce7f3,stroke:#db2777,color:#831843,stroke-width:2px

    class Developer developer
    class GitHub source
    class Actions automation
    class Docker container
    class ECR registry
    class ECS deployment
    class App running
```

**How the deployment flow works:**

1. Code is pushed to the GitHub repository.
2. GitHub Actions starts the application build workflow.
3. Docker builds the application image.
4. The workflow authenticates with AWS and pushes the image to Amazon ECR.
5. ECS can pull the image from ECR when deploying a task.

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Amazon ECS | Container orchestration |
| AWS Fargate | Serverless container hosting |
| Amazon ECR | Docker image storage |
| Docker | Containerisation |
| Nginx | Web server |
| AWS VPC | Network isolation |
| Application Load Balancer | Distributes incoming traffic |
| Route 53 | DNS management |
| AWS Certificate Manager | HTTPS certificate management |
| GitHub Actions | CI/CD automation |
| Linux | Command-line environment |
| Git and GitHub | Version control and source code management |

## AWS Infrastructure

The infrastructure was provisioned using Terraform and split into reusable modules.

### Networking

- Created a custom VPC.
- Configured two public subnets and two private subnets across separate availability zones.
- Created an Internet Gateway for internet connectivity.
- Configured a NAT Gateway to allow resources in private subnets to access the internet when required.
- Configured route tables and security groups.

### Application Load Balancer

- Created an internet-facing Application Load Balancer.
- Configured an HTTP listener on port 80.
- Configured an HTTPS listener on port 443.
- Redirected HTTP traffic to HTTPS.
- Configured a target group to forward traffic to the ECS application.

### Amazon ECS and Fargate

- Created an ECS cluster.
- Configured a Fargate task definition.
- Created an ECS service.
- Configured the container to run in private subnets.
- Connected the ECS service to the Application Load Balancer target group.
- Configured CloudWatch logging for container logs.

### Amazon ECR

- Created an ECR repository to store the Docker image.
- Configured the repository for image scanning on push.
- Used GitHub Actions to build and push the application image.

### Route 53 and ACM

- Created a Route 53 hosted zone.
- Configured DNS records to point the application domain to the load balancer.
- Requested and validated an SSL/TLS certificate using AWS Certificate Manager.
- Configured HTTPS access to the application.

## Terraform Structure

The Terraform configuration was organised into modules to keep the infrastructure manageable and reusable.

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

Each module manages a separate part of the AWS infrastructure. The root Terraform configuration connects the modules together using variables and outputs.

## Docker

The application was containerised using Docker.

A multi-stage Docker build was used:

1. A Node.js Alpine image was used for the build stage.
2. The application was built.
3. The built application files were copied into an Nginx Alpine image.
4. Nginx served the application on port 80.

This approach keeps the final runtime image separate from the build environment.

## CI/CD – GitHub Actions

Three GitHub Actions workflows were created to automate different parts of the project.

### 1. Terraform CI

**File:** `.github/workflows/terraform-ci.yml`

This workflow can be manually triggered from GitHub Actions.

It performs:

- Terraform formatting checks.
- Terraform initialisation.
- Terraform validation.
- Terraform planning.

The workflow checks the Terraform configuration and produces a plan without automatically applying infrastructure changes.

### 2. Application CI/CD

**File:** `.github/workflows/app-ci-cd.yml`

This workflow builds and pushes the Docker image to Amazon ECR.

It performs:

- AWS authentication using GitHub Actions and OpenID Connect (OIDC).
- Docker image building.
- Authentication with Amazon ECR.
- Image tagging.
- Pushing the image to the ECR repository.

### 3. Terraform Destroy

**File:** `.github/workflows/terraform-destroy.yml`

This workflow was created to allow the infrastructure to be destroyed through GitHub Actions.

It requires a confirmation input before proceeding.

It performs:

- Terraform initialisation.
- Terraform destroy planning.
- Review of the destroy plan.
- Terraform destroy application.

This made it possible to remove the deployed infrastructure after testing and reduce ongoing AWS costs.

## HTTPS and Domain

The application was successfully accessed using:

**https://tm.zakarie-h.com**

AWS Certificate Manager was used to provision an SSL/TLS certificate, with DNS validation through Route 53.

The Application Load Balancer handled HTTPS traffic and redirected HTTP requests to HTTPS.

## Screenshots

The following screenshots show the project working and the GitHub Actions workflows completing successfully.

Add the screenshots to the `docs/images/` directory in the repository using the filenames below.

### Live Website

Shows the application successfully running and accessible over HTTPS.

![Live website](docs/images/website-live.png)

### AWS Certificate Manager

Shows the certificate created and validated through AWS Certificate Manager.

![ACM certificate](docs/images/acm-certificate.png)

### Terraform CI Workflow

Shows the Terraform validation and planning workflow completing successfully.

![Terraform CI workflow](docs/images/terraform-ci-success.png)

### Application CI/CD Workflow

Shows the Docker build and image push workflow completing successfully.

![Application CI/CD workflow](docs/images/app-ci-cd-success.png)

### Terraform Destroy Workflow

Shows the infrastructure cleanup workflow completing successfully.

![Terraform destroy workflow](docs/images/terraform-destroy-success.png)

## Deployment and Testing

The project was successfully deployed to AWS.

The following checks were carried out:

- Terraform configuration passed validation.
- Docker image was built successfully.
- Docker image was pushed to Amazon ECR.
- ECS service reached a stable state.
- ECS task was running successfully.
- Application Load Balancer health checks passed.
- HTTPS access to the application was confirmed.
- The website returned an HTTP `200 OK` response when tested using `curl`.
- GitHub Actions workflows completed successfully.

Example command used to test the website:

```bash
curl -I https://tm.zakarie-h.com
```

## Infrastructure Cleanup

After confirming that the application was working, the infrastructure was destroyed using the Terraform Destroy GitHub Actions workflow.

This was done to avoid unnecessary ongoing AWS charges.

The Terraform state S3 bucket was retained so the project state could be preserved.

**Important:** The application is not currently running in AWS. It was successfully deployed and tested before the infrastructure was destroyed.

## What I Learned

Throughout this project, I gained practical experience with:

- Building AWS infrastructure using Terraform.
- Organising Terraform code into reusable modules.
- Understanding AWS networking, including VPCs, public and private subnets, route tables and gateways.
- Deploying containerised applications using Amazon ECS and Fargate.
- Building Docker images using multi-stage builds.
- Storing and managing container images using Amazon ECR.
- Configuring an Application Load Balancer.
- Setting up DNS records using Route 53.
- Provisioning and validating SSL/TLS certificates using AWS Certificate Manager.
- Automating infrastructure checks and application image builds using GitHub Actions.
- Using GitHub Actions OIDC to authenticate with AWS.
- Managing Terraform state remotely using Amazon S3.
- Understanding the importance of cleaning up cloud infrastructure to control costs.

## Final Notes

This project was built as a practical learning exercise to develop my understanding of AWS, Terraform, Docker, containers and CI/CD.

The infrastructure was successfully deployed, tested and then destroyed to avoid unnecessary costs.

The GitHub repository contains the Terraform configuration, Docker application files and GitHub Actions workflows used throughout the project.