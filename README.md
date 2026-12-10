# AWS ECS Fargate Deployment Project

## Project Overview

This project demonstrates how to deploy a web application to AWS using Docker, Terraform, Amazon ECS and AWS Fargate.

The aim was to build a modular cloud infrastructure project and automate parts of the deployment process using GitHub Actions.

The application was successfully deployed and tested using HTTPS. Once testing was complete, the infrastructure was destroyed to avoid unnecessary AWS costs.

## Architecture

The following diagrams illustrate the AWS infrastructure and deployment process.

### 1. AWS Infrastructure Architecture

This diagram follows a conventional AWS architecture layout, showing the AWS Region, VPC, Availability Zones, public and private subnets, and the main AWS services.

```mermaid id="awsarch1"
flowchart TB
    User(["👤 User / Web Browser"])
    Internet(("Internet"))

    subgraph AWS["☁️ AWS Cloud"]
        direction TB

        Route53["Amazon Route 53<br/>DNS"]
        
        subgraph Region["AWS Region: eu-west-2 (London)"]
            direction TB

            ACM["AWS Certificate Manager<br/>TLS Certificate"]

            subgraph VPC["Amazon VPC - 10.0.0.0/16"]
                direction TB

                IGW["Internet Gateway"]

                subgraph AZA["Availability Zone A"]
                    direction TB
                    subgraph PublicA["Public Subnet"]
                        ALB["Application Load Balancer"]
                        NAT["NAT Gateway"]
                    end
                    subgraph PrivateA["Private Subnet"]
                        TaskA["ECS Fargate Task<br/>Docker / Nginx"]
                    end
                end

                subgraph AZB["Availability Zone B"]
                    direction TB
                    subgraph PublicB["Public Subnet"]
                        PublicBNote["Public subnet<br/>Load balancer availability"]
                    end
                    subgraph PrivateB["Private Subnet"]
                        TaskB["Private subnet<br/>Available for ECS scaling"]
                    end
                end

                TG["ALB Target Group<br/>Container port 80"]
            end

            ECR[("Amazon ECR<br/>Docker Image")]
            CW[("Amazon CloudWatch<br/>Container Logs")]
        end
    end

    User --> Internet
    Internet --> Route53
    Route53 -->|"DNS resolves to ALB"| ALB
    Internet --> IGW
    IGW --> ALB
    ACM -.->|"HTTPS certificate"| ALB
    ALB -->|"HTTP traffic"| TG
    TG --> TaskA
    ECR -.->|"Pulls container image"| TaskA
    TaskA -->|"Application logs"| CW
    NAT -.->|"Outbound internet access"| IGW

    classDef user fill:#ffffff,stroke:#232f3e,color:#232f3e,stroke-width:2px
    classDef network fill:#fce3cf,stroke:#ec7211,color:#232f3e,stroke-width:2px
    classDef compute fill:#e6d5f7,stroke:#8c4fff,color:#232f3e,stroke-width:2px
    classDef storage fill:#d1f2eb,stroke:#1d8102,color:#232f3e,stroke-width:2px
    classDef security fill:#d5e8ff,stroke:#147eba,color:#232f3e,stroke-width:2px
    classDef note fill:#f2f3f3,stroke:#879596,color:#232f3e,stroke-width:1px

    class User,Internet user
    class Route53,IGW,ALB,NAT,TG network
    class TaskA compute
    class ECR,CW storage
    class ACM security
    class PublicBNote,TaskB note

    style AWS fill:#ffffff,stroke:#232f3e,stroke-width:3px
    style Region fill:#f7faff,stroke:#527fff,stroke-width:2px
    style VPC fill:#fff8f0,stroke:#ec7211,stroke-width:3px
    style AZA fill:#ffffff,stroke:#879596,stroke-width:1px
    style AZB fill:#ffffff,stroke:#879596,stroke-width:1px
    style PublicA fill:#fff3e8,stroke:#ec7211,stroke-width:1px
    style PublicB fill:#fff3e8,stroke:#ec7211,stroke-width:1px
    style PrivateA fill:#f4edff,stroke:#8c4fff,stroke-width:1px
    style PrivateB fill:#f4edff,stroke:#8c4fff,stroke-width:1px
```

**How the architecture works:**

1. A user accesses the application through its domain name.
2. Amazon Route 53 resolves the domain to the Application Load Balancer.
3. The Internet Gateway provides internet connectivity to the public-facing load balancer.
4. The ALB uses the ACM certificate to establish a secure HTTPS connection.
5. The ALB forwards HTTP traffic to the target group on port 80.
6. The target group routes traffic to the ECS Fargate task in a private subnet.
7. The ECS task runs the Docker container, which uses Nginx to serve the application.
8. The container sends its logs to Amazon CloudWatch.
9. Amazon ECR stores the Docker image that ECS pulls when starting a task.

The VPC was configured across two Availability Zones, with public and private subnets in each. The deployed ECS service used private networking, while the Application Load Balancer was publicly accessible.

### 2. CI/CD Deployment Architecture

This diagram shows how GitHub Actions automated the application image build and upload process.

```mermaid id="awsarch2"
flowchart LR
    Developer(["Developer"])
    
    subgraph GitHub["GitHub"]
        Repo["GitHub Repository"]
        Actions["GitHub Actions"]
        OIDC["GitHub OIDC<br/>Authentication"]
    end

    subgraph AWS["AWS Cloud"]
        IAM["AWS IAM Role"]
        ECR[("Amazon ECR<br/>Docker Image Repository")]
        ECS["Amazon ECS<br/>AWS Fargate"]
        App["Running Application"]
    end

    Developer -->|"Git push"| Repo
    Repo -->|"Workflow trigger"| Actions
    Actions -->|"Authenticate"| OIDC
    OIDC -->|"Assume role"| IAM
    Actions -->|"Build Docker image"| Docker["Docker Build"]
    Docker -->|"Push image"| ECR
    ECR -->|"Pull image"| ECS
    ECS --> App

    classDef developer fill:#ffffff,stroke:#232f3e,color:#232f3e,stroke-width:2px
    classDef github fill:#e6e8eb,stroke:#6b7280,color:#232f3e,stroke-width:2px
    classDef security fill:#d5e8ff,stroke:#147eba,color:#232f3e,stroke-width:2px
    classDef container fill:#d1f2eb,stroke:#1d8102,color:#232f3e,stroke-width:2px
    classDef compute fill:#e6d5f7,stroke:#8c4fff,color:#232f3e,stroke-width:2px

    class Developer developer
    class Repo,Actions,Docker github
    class OIDC,IAM security
    class ECR container
    class ECS,App compute

    style GitHub fill:#f8f9fa,stroke:#6b7280,stroke-width:2px
    style AWS fill:#fff8f0,stroke:#ec7211,stroke-width:2px
```

**How the deployment process works:**

1. Code is pushed to the GitHub repository.
2. GitHub Actions starts the application build workflow.
3. GitHub Actions authenticates with AWS using OpenID Connect (OIDC).
4. AWS IAM provides temporary credentials through the configured IAM role.
5. Docker builds the application image.
6. The image is pushed to Amazon ECR.
7. Amazon ECS can pull the image when deploying a task.

### 3. Terraform Infrastructure Structure

Terraform was organised into reusable modules, with each module responsible for a specific part of the AWS infrastructure.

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
| Amazon CloudWatch | Container logging |
| GitHub Actions | CI/CD automation |
| Git and GitHub | Version control and source code management |
| Linux | Command-line environment |

## AWS Infrastructure

The infrastructure was provisioned using Terraform and split into reusable modules.

### Networking

- Created a custom VPC.
- Configured two public subnets and two private subnets across separate Availability Zones.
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