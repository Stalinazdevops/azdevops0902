# Fullstack AKS Extended v2 – Project (Interview-Ready)

This package contains a full-stack, production-like reference implementation to demo in interviews.
You can deploy React + .NET API to Azure Kubernetes Service (AKS) using Terraform + CI/CD,
with monitoring, security, and ingress best practices.

## Quick Start (Dev)
1. **Provision Azure resources with Terraform**
   ```bash
   cd terraform/environments/dev
   terraform init
   terraform plan -var="acr_name=<uniqueacrname>"
   terraform apply -auto-approve -var="acr_name=<uniqueacrname>"
   ```

2. **Get AKS credentials**
   ```bash
   az aks get-credentials -g $(terraform output -raw rg_name) -n $(terraform output -raw aks_name) --overwrite-existing
   ```

3. **Build & Push images (manual sample)**
   ```bash
   ACR=$(terraform output -raw acr_login_server)
   docker build -t $ACR/frontend-react:v1 ./frontend
   docker build -t $ACR/backend-dotnet:v1 ./backend
   az acr login --name ${ACR%%.*}
   docker push $ACR/frontend-react:v1
   docker push $ACR/backend-dotnet:v1
   az aks update -g $(terraform output -raw rg_name) -n $(terraform output -raw aks_name) --attach-acr ${ACR%%.*}
   ```

4. **Install cluster addons (Ingress, CSI)**
   ```bash
   helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
   helm install ingress-nginx ingress-nginx/ingress-nginx -n ingress-nginx --create-namespace

   helm repo add secrets-store-csi-driver https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts
   helm install csi-secrets secrets-store-csi-driver/secrets-store-csi-driver -n kube-system

   helm repo add csi-secrets-store-provider-azure https://azure.github.io/secrets-store-csi-driver-provider-azure/charts
   helm install csi-azure csi-secrets-store-provider-azure/csi-secrets-store-provider-azure -n kube-system
   ```

5. **Deploy k8s objects**
   - Set your ACR and Key Vault values in manifests (`<youracr>`, `<your-kv-name>`, `<tenantId>`).
   ```bash
   kubectl apply -f k8s/base/
   kubectl apply -f k8s/backend/
   kubectl apply -f k8s/frontend/
   kubectl apply -f k8s/ingress/
   ```

6. **Check rollout**
   ```bash
   kubectl get pods -n app
   kubectl rollout status deployment/frontend -n app
   kubectl rollout status deployment/backend -n app
   ```

## What You’ll Say in Interviews
- Terraform IaC creates RG, ACR, Key Vault, AKS (managed identity + Azure Monitor).
- CI builds, scans, and pushes images to ACR; CD deploys with kubectl/helm.
- NGINX Ingress routes `/*` to frontend and `/api/*` to backend.
- Secrets come from Azure Key Vault via CSI Driver with optional k8s secret sync.
- Logs in Azure Monitor; app metrics in Prometheus/Grafana (folder includes starter values).
- RBAC and NetworkPolicy-ready layout; image scanning with Trivy.

See `docs/architecture.md` and `docs/interview-qa.md` for diagrams & talking points.
