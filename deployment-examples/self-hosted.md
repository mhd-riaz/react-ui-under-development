# Self-Hosted Deployment Examples

## Docker on Single Server

### 1. Basic Docker Deployment
```bash
# Using the universal deployment script
./deploy.sh docker

# Or build and run manually
docker build -t react-ui-app .
docker run -d --name react-ui-app -p 80:80 --restart unless-stopped react-ui-app

# With custom domain and SSL (using Traefik)
docker run -d --name react-ui-app \
    --label "traefik.enable=true" \
    --label "traefik.http.routers.react-ui-app.rule=Host(\`your-domain.com\`)" \
    --label "traefik.http.routers.react-ui-app.tls.certresolver=letsencrypt" \
    react-ui-app
```

### 2. Docker Compose with Reverse Proxy
```yaml
# docker-compose.prod.yml
version: '3.8'
services:
  react-ui-app:
    build: .
    container_name: react-ui-app
    restart: unless-stopped
    networks:
      - web

  traefik:
    image: traefik:v2.9
    container_name: traefik
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - ./traefik.yml:/etc/traefik/traefik.yml
      - ./acme.json:/acme.json
    networks:
      - web

networks:
  web:
    external: true
```

## Self-Hosted Kubernetes

### 1. K3s Installation (Lightweight Kubernetes)
```bash
# Install K3s
curl -sfL https://get.k3s.io | sh -

# Copy kubeconfig
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $USER:$USER ~/.kube/config

# Verify
kubectl get nodes
```

### 2. MicroK8s Installation (Ubuntu)
```bash
# Install MicroK8s
sudo snap install microk8s --classic

# Enable required addons
microk8s enable dns dashboard ingress storage

# Get kubeconfig
microk8s config > ~/.kube/config
```

### 3. Deploy with Universal Script
```bash
# Deploy to self-hosted cluster
./deploy.sh k8s

# Or with Helm manually
helm install react-ui-app ./helm/react-ui-app \
    --set ingress.enabled=true \
    --set ingress.hosts[0].host=your-domain.com \
    --set resources.requests.cpu=100m \
    --set resources.requests.memory=128Mi
```

## Raspberry Pi Deployment

### 1. ARM64 Docker Build
```bash
# Build for ARM64
docker buildx build --platform linux/arm64 -t react-ui-app:arm64 .

# Or use multi-arch build
docker buildx build --platform linux/amd64,linux/arm64 -t react-ui-app:latest .
```

### 2. Docker Compose for Pi
```yaml
# docker-compose.pi.yml
version: '3.8'
services:
  react-ui-app:
    build:
      context: .
      platforms:
        - linux/arm64
    container_name: react-ui-app
    ports:
      - "80:80"
    restart: unless-stopped
    deploy:
      resources:
        limits:
          memory: 256M
        reservations:
          memory: 128M
```

## VM/VPS Deployment

### 1. Ubuntu/Debian Setup
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Clone and deploy
git clone https://github.com/your-username/react-ui-under-development.git
cd react-ui-under-development
./deploy.sh docker
```

### 2. CentOS/RHEL Setup
```bash
# Install Docker
sudo yum install -y yum-utils
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo yum install docker-ce docker-ce-cli containerd.io
sudo systemctl start docker
sudo systemctl enable docker

# Add user to docker group
sudo usermod -aG docker $USER
```