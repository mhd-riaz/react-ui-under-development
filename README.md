# React UI App Template

A production-ready React application template with Docker containerization and Kubernetes deployment using GitHub Actions (optimized for GitHub free tier).

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- Docker Desktop
- kubectl
- Helm 3+
- GitHub account (free tier compatible)

### Development
```bash
# Install dependencies
npm install

# Start development server
npm start

# Run tests
npm test

# Build for production
npm run build
```

### Local Docker Testing
```bash
# Build and run with Docker
npm run docker:build
npm run docker:run

# Or use Docker Compose
npm run docker:compose
```

## 🛠 Template Setup for New Projects

### 1. Use This Template
1. Click "Use this template" on GitHub
2. Create your new repository
3. Clone to your local machine

### 2. Customize for Your Project
```bash
# Update package.json
# Change name, description, repository URL

# Update Helm chart
# Edit helm/react-ui-app/Chart.yaml
# Edit helm/react-ui-app/values.yaml

# Update Docker image name in GitHub Actions
# Edit .github/workflows/ci-cd.yml
```

### 3. Configure Deployment Environment

Choose your deployment target:

#### For Self-Hosted/Local Docker:
```bash
# Set your domain (optional)
export DOMAIN_NAME="your-domain.com"
export HOST_PORT="3000"

# Deploy locally
./deploy.sh docker
```

#### For Kubernetes (Any Provider):
```bash
# Configure kubectl for your cluster (GKE, EKS, AKS, or self-hosted)
kubectl config current-context

# Update Helm values for your environment
# Edit helm/react-ui-app/values.yaml
# Update domain names, resource limits, etc.

# Deploy
./deploy.sh k8s
```

#### For Cloud Services:
- **Google Cloud Run:** `gcloud run deploy --source .`
- **AWS App Runner:** Use the Dockerfile
- **Azure Container Apps:** Use the Dockerfile
- **Vercel:** Connect GitHub repo (uses build artifacts)

## � Environment Variables

Configure deployment by setting these environment variables:

```bash
# Deployment target
export ENVIRONMENT="production"        # dev, staging, production
export NAMESPACE="default"            # Kubernetes namespace
export DOMAIN_NAME="your-app.com"     # Your domain name

# Build configuration
export BUILD_LOCAL="true"             # Build locally (true/false)
export DOCKER_IMAGE="react-ui-app"    # Docker image name

# For cloud deployments, set registry URL:
# export DOCKER_IMAGE="gcr.io/project/react-ui-app"        # GCP
# export DOCKER_IMAGE="account.dkr.ecr.region.amazonaws.com/react-ui-app"  # AWS
# export DOCKER_IMAGE="registry.azurecr.io/react-ui-app"   # Azure
```

## 🛠 Cloud Provider Setup

### Google Cloud Platform (GCP)
```bash
# Configure project and cluster
gcloud config set project YOUR_PROJECT_ID
gcloud container clusters get-credentials YOUR_CLUSTER --zone YOUR_ZONE

# Set environment for GCP
export DOCKER_IMAGE="gcr.io/YOUR_PROJECT_ID/react-ui-app"
export BUILD_LOCAL="false"  # Use Cloud Build
```

### Amazon Web Services (AWS)
```bash
# Configure cluster access
aws eks update-kubeconfig --region YOUR_REGION --name YOUR_CLUSTER

# Set environment for AWS
export DOCKER_IMAGE="YOUR_ACCOUNT.dkr.ecr.YOUR_REGION.amazonaws.com/react-ui-app"
export BUILD_LOCAL="false"  # Use CodeBuild
```

### Microsoft Azure
```bash
# Configure cluster access
az aks get-credentials --resource-group YOUR_RG --name YOUR_CLUSTER

# Set environment for Azure
export DOCKER_IMAGE="YOUR_REGISTRY.azurecr.io/react-ui-app"
export BUILD_LOCAL="false"  # Use Azure DevOps
```

## 🔄 CI/CD Pipeline (GitHub Actions)

### Automatic Testing & Building
- **Trigger:** Push to `main` branch or pull request
- **GitHub Actions:** Test, build, and create artifacts
- **Deployment:** Choose your preferred method below

### Pipeline Steps
1. ✅ Install dependencies
2. ✅ Run tests
3. ✅ Build React app
4. ✅ Upload build artifacts
5. ✅ Notify deployment ready

## 🏗 Deployment Options

Choose the deployment method that fits your infrastructure:

### Option 1: Universal Deployment Script (Recommended)
One script handles both Docker and Kubernetes deployments:

```bash
# Docker deployment (local)
./deploy.sh docker

# Kubernetes deployment
./deploy.sh k8s

# Environment-specific K8s deployment
ENVIRONMENT=dev ./deploy.sh k8s
ENVIRONMENT=production ./deploy.sh k8s

# Cleanup everything
./deploy.sh cleanup

# Help
./deploy.sh help
```

### Option 2: Docker Compose
For local development with additional services:
```bash
# Basic deployment
docker-compose up --build

# With nginx proxy for custom domain
docker-compose --profile proxy up --build

# Cleanup
docker-compose down
```

### Option 3: NPM Scripts
Convenient shortcuts:
```bash
npm run deploy          # Deploy with Docker locally
npm run deploy:k8s      # Deploy to Kubernetes
npm run deploy:dev      # Deploy to dev environment
npm run deploy:prod     # Deploy to production
npm run cleanup         # Clean up all deployments
```

### Installation

1. Install dependencies:
```bash
npm install
```

2. Start the development server:
```bash
npm start
```

3. Open [http://localhost:3000](http://localhost:3000) to view it in the browser.

### Building for Production

```bash
npm run build
```

This builds the app for production to the `build` folder.

## Features

- Professional placeholder design
- Clear "not for sale" messaging
- Responsive layout
- Modern animations and styling
- Built with React for easy customization

## Deployment

After running `npm run build`, you can deploy the contents of the `build` folder to any static hosting service.