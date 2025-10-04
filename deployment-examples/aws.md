# Amazon Web Services Deployment Examples

## Amazon EKS (Elastic Kubernetes Service)

### 1. Create EKS Cluster
```bash
# Create cluster with eksctl
eksctl create cluster \
    --name react-ui-cluster \
    --version 1.27 \
    --region us-west-2 \
    --nodegroup-name standard-workers \
    --node-type t3.medium \
    --nodes 3 \
    --nodes-min 1 \
    --nodes-max 4 \
    --managed

# Install AWS Load Balancer Controller
kubectl apply -f https://github.com/kubernetes-sigs/aws-load-balancer-controller/releases/download/v2.6.0/v2_6_0_full.yaml
```

### 2. Deploy with Helm
```bash
# Deploy to EKS with ALB
helm install react-ui-app ./helm/react-ui-app \
    -f ./helm/react-ui-app/values-production.yaml \
    --set ingress.annotations."kubernetes\.io/ingress\.class"=alb \
    --set ingress.annotations."alb\.ingress\.kubernetes\.io/scheme"=internet-facing \
    --set ingress.annotations."alb\.ingress\.kubernetes\.io/target-type"=ip \
    --set ingress.hosts[0].host=your-app.your-domain.com
```

## AWS ECS Fargate (Serverless Containers)

### 1. Create ECS Task Definition
```json
{
  "family": "react-ui-app",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "executionRoleArn": "arn:aws:iam::ACCOUNT:role/ecsTaskExecutionRole",
  "containerDefinitions": [
    {
      "name": "react-ui-app",
      "image": "ACCOUNT.dkr.ecr.REGION.amazonaws.com/react-ui-app:latest",
      "portMappings": [
        {
          "containerPort": 80,
          "protocol": "tcp"
        }
      ],
      "essential": true,
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/react-ui-app",
          "awslogs-region": "us-west-2",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

### 2. Deploy Commands
```bash
# Build and push to ECR
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin ACCOUNT.dkr.ecr.us-west-2.amazonaws.com
docker build -t react-ui-app .
docker tag react-ui-app:latest ACCOUNT.dkr.ecr.us-west-2.amazonaws.com/react-ui-app:latest
docker push ACCOUNT.dkr.ecr.us-west-2.amazonaws.com/react-ui-app:latest

# Create ECS service
aws ecs create-service \
    --cluster react-ui-cluster \
    --service-name react-ui-app \
    --task-definition react-ui-app \
    --desired-count 2 \
    --launch-type FARGATE \
    --network-configuration "awsvpcConfiguration={subnets=[subnet-12345,subnet-67890],securityGroups=[sg-12345],assignPublicIp=ENABLED}"
```

## AWS App Runner (Fully Managed)

### 1. Deploy from Source
```bash
# Create apprunner.yaml
cat > apprunner.yaml << EOF
version: 1.0
runtime: docker
build:
  commands:
    build:
      - echo "No build commands needed - using Dockerfile"
run:
  runtime-version: latest
  command: nginx -g 'daemon off;'
  network:
    port: 80
EOF

# Deploy with AWS CLI
aws apprunner create-service \
    --service-name react-ui-app \
    --source-configuration '{
        "ImageRepository": {
            "ImageIdentifier": "public.ecr.aws/nginx/nginx:alpine",
            "ImageConfiguration": {
                "Port": "80"
            },
            "ImageRepositoryType": "ECR_PUBLIC"
        },
        "AutoDeploymentsEnabled": true
    }'
```