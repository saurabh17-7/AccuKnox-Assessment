
# Wisecow – Containerization and Kubernetes Deployment

## Project Overview

This project demonstrates the containerization and deployment of the Wisecow application on Kubernetes with an automated CI/CD pipeline and secure HTTPS communication using TLS.

Developed as part of the AccuKnox technical assessment.

## Technology Stack

- Docker
- Docker Hub
- Kubernetes
- Minikube
- GitHub Actions
- NGINX Ingress Controller
- OpenSSL
- Linux (Ubuntu / WSL2)
- Bash

## System Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions CI]
    C --> D[Docker Build]
    D --> E[Docker Hub]
    E --> F[Continuous Deployment]
    F --> G[Kubernetes Deployment]
    H[User HTTPS Request] --> I[NGINX Ingress - TLS]
    I --> J[Kubernetes Service]
    J --> K[Wisecow Pod 1]
    J --> L[Wisecow Pod 2]
    G --> K
    G --> L
```

## Project Structure

```text
wisecow/
├── .github/
│   └── workflows/
│       └── ci.yaml
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── screenshots/
├── .dockerignore
├── .gitattributes
├── .gitignore
├── Dockerfile
├── LICENSE
├── README.md
└── wisecow.sh
```

## Prerequisites

- Docker
- Kubernetes CLI (kubectl)
- Minikube
- OpenSSL
- Git

## 1. Clone the Repository

```bash
git clone https://github.com/saurabh17-7/AccuKnox-Assessment.git
cd AccuKnox-Assessment
```

## 2. Build and Run the Docker Container

```bash
docker build -t wisecow:local .
docker run -d --name wisecow-container -p 4499:4499 wisecow:local
```

Access the application at:

http://localhost:4499

## 3. Deploy on Kubernetes

Start Minikube:

```bash
minikube start --driver=docker --cpus=2 --memory=2200
```

Apply the Kubernetes manifests:

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

Verify the deployment:

```bash
kubectl get pods
kubectl get svc
```

The deployment maintains two application replicas and exposes the application through a NodePort service.

## 4. Configure TLS and HTTPS

Enable the NGINX Ingress Controller:

```bash
minikube addons enable ingress
```

Generate a self-signed TLS certificate:

```bash
mkdir -p tls

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout tls/tls.key \
  -out tls/tls.crt \
  -subj "/CN=wisecow.local" \
  -addext "subjectAltName=DNS:wisecow.local"
```

Create the Kubernetes TLS secret:

```bash
kubectl create secret tls wisecow-tls \
  --cert=tls/tls.crt \
  --key=tls/tls.key
```

Apply the Ingress configuration:

```bash
kubectl apply -f k8s/ingress.yaml
```

Add the following entry to the local hosts file:

```text
127.0.0.1 wisecow.local
```

Start HTTPS port forwarding:

```bash
kubectl port-forward -n ingress-nginx \
  service/ingress-nginx-controller 8443:443
```

Access the application at:

https://wisecow.local:8443

Verify the TLS certificate:

```bash
curl --cacert tls/tls.crt \
  --resolve wisecow.local:8443:127.0.0.1 \
  https://wisecow.local:8443
```

Note: A self-signed certificate is used for local demonstration. Browsers may display a certificate trust warning.

## 5. CI/CD Pipeline

The GitHub Actions workflow automates:

- Source code checkout
- Docker image building
- Docker Hub authentication
- Docker image publishing
- Image tagging with the Git commit SHA
- Kubernetes deployment updates
- Deployment rollout verification

### Continuous Integration

The CI pipeline runs on pushes to the main branch and publishes Docker images to Docker Hub.

Docker Hub repository:

https://hub.docker.com/r/strsau/wisecow

### Continuous Deployment

Local continuous deployment is controlled by the repository
variable ENABLE_LOCAL_CD. Set it to true in a trusted private
repository with a configured self-hosted runner.

When disabled, the CI pipeline continues to build and publish
Docker images while the deployment job is skipped.

### Required GitHub Secrets

| Secret | Purpose |
|--------|---------|
| DOCKERHUB_USERNAME | Docker Hub username |
| DOCKERHUB_TOKEN | Docker Hub access token |

## 6. Implementation Screenshots

### HTTPS Application

![HTTPS Application](screenshots/https-application.png)

### Successful CI/CD Pipeline

![CI/CD Pipeline](screenshots/cicd-pipeline.png)

### Docker Hub Images

![Docker Hub](screenshots/dockerhub.png)

### Running Kubernetes Pods

![Kubernetes Pods](screenshots/kubernetes-pods.png)

### Kubernetes Service and Ingress

![Service and Ingress](screenshots/service-ingress.png)

### TLS Verification

![TLS Verification](screenshots/tls-verification.png)

## 7. Security Considerations

- Docker Hub credentials are stored using GitHub Actions Secrets.
- TLS private keys are excluded from version control.
- Kubernetes Secrets are used to configure TLS.
- Container CPU and memory resource limits are configured.
- Commit SHA-based image tags provide deployment traceability.
- Local self-hosted runners should only be used in trusted environments.

## 8. Assessment Implementation

- Dockerfile for application containerization
- Kubernetes Deployment and Service manifests
- Automated Docker image build and publishing
- Continuous Deployment demonstration
- NGINX Ingress configuration
- TLS-enabled HTTPS communication



---

## Problem Statement 2 – Bash-Based Monitoring

As part of the AccuKnox technical assessment, two additional monitoring solutions have been implemented using Bash scripting.

### Objective 1 – System Health Monitor

- CPU, memory and disk utilization monitoring
- Running process monitoring
- Configurable resource thresholds
- Automatic alerts and log generation

### Objective 4 – Application Health Checker

- HTTP and HTTPS availability monitoring
- Application UP/DOWN detection
- Response time measurement
- TLS certificate verification
- Automatic logging and exit codes

Both scripts have been tested using normal and failure scenarios, including the locally deployed Wisecow Kubernetes application.

[View Problem Statement 2 – Documentation, Scripts and Test Results](problem-statement-2/README.md)

## Original Application

https://github.com/nyrahul/wisecow

## Author

**Saurabh Pawar**

B.Tech – Electronics and Telecommunication Engineering

GitHub: https://github.com/saurabh17-7
