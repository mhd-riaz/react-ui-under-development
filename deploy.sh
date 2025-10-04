#!/bin/bash

# Universal Deployment Script for React UI App
# Supports both Docker (local) and Kubernetes deployments

set -e

# Configuration
APP_NAME="react-ui-app"
DEPLOYMENT_TYPE="${1:-docker}"  # docker or k8s
ENVIRONMENT="${ENVIRONMENT:-production}"
NAMESPACE="${NAMESPACE:-default}"
DOMAIN_NAME="${DOMAIN_NAME:-localhost}"
HOST_PORT="${HOST_PORT:-3000}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

show_usage() {
    echo "Usage: $0 [docker|k8s] [options]"
    echo ""
    echo "Deployment Types:"
    echo "  docker    Deploy locally using Docker (default)"
    echo "  k8s       Deploy to Kubernetes cluster"
    echo ""
    echo "Environment Variables:"
    echo "  ENVIRONMENT   Target environment (dev/staging/production)"
    echo "  DOMAIN_NAME   Your domain name (default: localhost)"
    echo "  HOST_PORT     Port for Docker deployment (default: 3000)"
    echo "  NAMESPACE     Kubernetes namespace (default: default)"
    echo ""
    echo "Examples:"
    echo "  $0 docker                    # Deploy with Docker locally"
    echo "  $0 k8s                       # Deploy to Kubernetes"
    echo "  DOMAIN_NAME=myapp.com $0 docker  # Deploy with custom domain"
}

check_prerequisites() {
    log_info "Checking prerequisites for $DEPLOYMENT_TYPE deployment..."
    
    # Common prerequisites
    if ! command -v docker >/dev/null 2>&1; then
        log_error "Docker is not installed"
        exit 1
    fi
    
    if ! docker info >/dev/null 2>&1; then
        log_error "Docker daemon is not running"
        exit 1
    fi
    
    # Kubernetes-specific prerequisites
    if [ "$DEPLOYMENT_TYPE" == "k8s" ]; then
        if ! command -v kubectl >/dev/null 2>&1; then
            log_error "kubectl is not installed"
            log_info "Install from: https://kubernetes.io/docs/tasks/tools/"
            exit 1
        fi
        
        if ! command -v helm >/dev/null 2>&1; then
            log_error "Helm is not installed"
            log_info "Install from: https://helm.sh/docs/intro/install/"
            exit 1
        fi
        
        if ! kubectl cluster-info >/dev/null 2>&1; then
            log_error "Cannot connect to Kubernetes cluster"
            exit 1
        fi
    fi
    
    # Check if we're in the right directory
    if [ ! -f "package.json" ]; then
        log_error "package.json not found. Run from project root directory."
        exit 1
    fi
    
    log_success "Prerequisites check passed"
}

deploy_docker() {
    log_info "Deploying with Docker..."
    
    # Stop existing container if running
    if docker ps -q -f name=${APP_NAME}-container | grep -q .; then
        log_info "Stopping existing container"
        docker stop ${APP_NAME}-container
        docker rm ${APP_NAME}-container
    fi
    
    # Build and run
    log_info "Building Docker image..."
    docker build -t $APP_NAME:latest .
    
    log_info "Starting container on port $HOST_PORT..."
    docker run -d \
        --name ${APP_NAME}-container \
        --restart unless-stopped \
        -p $HOST_PORT:80 \
        -e NODE_ENV=production \
        $APP_NAME:latest
    
    # Verify deployment
    sleep 3
    if docker ps -q -f name=${APP_NAME}-container | grep -q .; then
        log_success "Docker deployment successful!"
        echo ""
        echo "🎉 Application URLs:"
        echo "   Local: http://localhost:$HOST_PORT"
        if [ "$DOMAIN_NAME" != "localhost" ]; then
            echo "   Domain: http://$DOMAIN_NAME:$HOST_PORT"
        fi
        echo ""
        echo "📋 Management commands:"
        echo "   View logs: docker logs ${APP_NAME}-container"
        echo "   Stop app:  docker stop ${APP_NAME}-container"
        echo "   Cleanup:   ./deploy.sh cleanup"
    else
        log_error "Container failed to start"
        exit 1
    fi
}

deploy_kubernetes() {
    log_info "Deploying to Kubernetes..."
    
    # Build image (for local clusters)
    CONTEXT=$(kubectl config current-context)
    if echo "$CONTEXT" | grep -E "(kind|minikube|docker-desktop)" >/dev/null; then
        log_info "Local cluster detected - building image locally"
        docker build -t $APP_NAME:latest .
        
        # Load to cluster
        if echo "$CONTEXT" | grep -q "kind"; then
            kind load docker-image $APP_NAME:latest
        elif echo "$CONTEXT" | grep -q "minikube"; then
            minikube image load $APP_NAME:latest
        fi
    fi
    
    # Create namespace if it doesn't exist
    kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -
    
    # Deploy with Helm
    HELM_ARGS=""
    if [ -f "helm/react-ui-app/values-${ENVIRONMENT}.yaml" ]; then
        HELM_ARGS="-f helm/react-ui-app/values-${ENVIRONMENT}.yaml"
    fi
    
    helm upgrade --install $APP_NAME ./helm/react-ui-app \
        --namespace $NAMESPACE \
        $HELM_ARGS \
        --set image.repository=$APP_NAME \
        --set image.tag=latest \
        --set ingress.hosts[0].host=$DOMAIN_NAME \
        --wait
    
    # Show status
    kubectl get pods,services -n $NAMESPACE -l app.kubernetes.io/name=react-ui-app
    
    log_success "Kubernetes deployment successful!"
    echo ""
    echo "🎉 Deployment complete!"
    echo "   Namespace: $NAMESPACE"
    echo "   Environment: $ENVIRONMENT"
    if kubectl get ingress -n $NAMESPACE >/dev/null 2>&1; then
        echo "   URL: http://$DOMAIN_NAME"
    fi
}

cleanup() {
    log_info "Cleaning up deployments..."
    
    # Docker cleanup
    if docker ps -q -f name=${APP_NAME}-container | grep -q .; then
        docker stop ${APP_NAME}-container
        docker rm ${APP_NAME}-container
        log_success "Docker container removed"
    fi
    
    # Remove Docker image
    if docker images -q $APP_NAME:latest | grep -q .; then
        docker rmi $APP_NAME:latest
        log_success "Docker image removed"
    fi
    
    # Kubernetes cleanup (if helm release exists)
    if helm list -n $NAMESPACE | grep -q $APP_NAME; then
        helm uninstall $APP_NAME -n $NAMESPACE
        log_success "Kubernetes deployment removed"
    fi
    
    log_success "Cleanup complete!"
}

main() {
    echo -e "${BLUE}🚀 React UI App Universal Deployment${NC}"
    echo "======================================"
    
    # Handle special commands
    case "$1" in
        "help"|"-h"|"--help")
            show_usage
            exit 0
            ;;
        "cleanup"|"clean")
            cleanup
            exit 0
            ;;
    esac
    
    # Validate deployment type
    if [ "$DEPLOYMENT_TYPE" != "docker" ] && [ "$DEPLOYMENT_TYPE" != "k8s" ]; then
        log_error "Invalid deployment type: $DEPLOYMENT_TYPE"
        show_usage
        exit 1
    fi
    
    check_prerequisites
    
    case "$DEPLOYMENT_TYPE" in
        "docker")
            deploy_docker
            ;;
        "k8s")
            deploy_kubernetes
            ;;
    esac
}

# Handle script interruption
trap 'echo -e "\n${RED}Deployment interrupted${NC}"; exit 1' INT TERM

# Run main function
main "$@"