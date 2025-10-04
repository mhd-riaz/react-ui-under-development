# Google Cloud Platform Deployment Examples

## Google Kubernetes Engine (GKE)

### 1. Create GKE Cluster
```bash
# Create cluster
gcloud container clusters create react-ui-cluster \
    --zone=us-central1-a \
    --num-nodes=3 \
    --enable-autoscaling \
    --min-nodes=1 \
    --max-nodes=10

# Get credentials
gcloud container clusters get-credentials react-ui-cluster --zone=us-central1-a
```

### 2. Deploy with Helm
```bash
# Deploy to GKE
helm install react-ui-app ./helm/react-ui-app \
    -f ./helm/react-ui-app/values-production.yaml \
    --set ingress.annotations."kubernetes\.io/ingress\.class"=gce \
    --set ingress.hosts[0].host=your-app.your-domain.com
```

## Google Cloud Run (Serverless)

### 1. Build and Deploy
```bash
# Build and deploy to Cloud Run
gcloud run deploy react-ui-app \
    --source . \
    --platform managed \
    --region us-central1 \
    --allow-unauthenticated

# Custom domain
gcloud run domain-mappings create \
    --service react-ui-app \
    --domain your-app.your-domain.com
```

## Google Cloud Build (CI/CD)

### cloudbuild.yaml
```yaml
steps:
  # Build the container image
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/react-ui-app:$SHORT_SHA', '.']
  
  # Push the container image to Container Registry
  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/react-ui-app:$SHORT_SHA']
  
  # Deploy to Cloud Run
  - name: 'gcr.io/cloud-builders/gcloud'
    args:
    - 'run'
    - 'deploy'
    - 'react-ui-app'
    - '--image'
    - 'gcr.io/$PROJECT_ID/react-ui-app:$SHORT_SHA'
    - '--region'
    - 'us-central1'
    - '--platform'
    - 'managed'
    - '--allow-unauthenticated'

images:
- 'gcr.io/$PROJECT_ID/react-ui-app:$SHORT_SHA'
```