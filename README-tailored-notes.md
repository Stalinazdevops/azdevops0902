
Tailored files for your repo at /mnt/data/project_src (extracted from your uploaded zip).

Files added:
- azure-pipelines-infra.yml  -> tailored to terraform/environments/dev path found in your repo
- azure-pipelines-app.yml    -> tailored to use backend/Dockerfile and frontend/Dockerfile present in your repo
- copies of backend/, frontend/, k8s/ from your repo for quick review

What you should do next:
1. Review terraform/environments/dev/backend.tf and ensure remote state is configured.
2. In Azure DevOps create service connections:
   - Azure Resource Manager (azure-spn)
   - Docker Registry (acr-sc) for your ACR (or use AzureRM + Docker@2)
   - Kubernetes connection (aks-sc) OR use az aks get-credentials during the pipeline as provided.
3. Set pipeline variables in App pipeline: ACR_NAME, AZ_RG, AKS_NAME
4. Run the Infra pipeline first, then the App pipeline.

Notes on ports & images:
- Backend expected to listen on port 8080 (adjust backend k8s manifest if your app uses different port)
- Frontend served on port 80 from nginx build

If you want, I can now:
- update backend k8s manifest to reflect exact container port from backend project (I can inspect Program.cs or launchSettings.json)
- or open specific files you want me to modify automatically.

