# Architecture & Flow

```mermaid
flowchart LR
  U((User)) -->|HTTPS| I[NGINX Ingress]
  subgraph AKS
    I --> FE[Frontend (React/NGINX)]
    I --> BE[Backend (.NET API)]
    FE --> FE_SVC[Service: ClusterIP]
    BE --> BE_SVC[Service: ClusterIP]
  end
  FE & BE --> ACR[(Azure Container Registry)]
  KV[(Azure Key Vault)] -. CSI .-> FE
  KV -. CSI .-> BE
  AKS --> AM[Azure Monitor/Log Analytics]
  AKS --> PM[Prometheus] --> GF[Grafana]
  Dev[CI] -->|Build/Scan/Push| ACR
  CD[CD] -->|kubectl/helm| AKS
```

**Key Points**
- Separation of concerns: infra (Terraform), app (React/.NET), platform (AKS).
- Managed identity AKS + ACR pull permission (AcrPull) via role assignment.
- Ingress → Services → Deployments pattern; HPAs for autoscaling.
- Secrets mounted via Key Vault CSI; optional secret sync to k8s Secret for env vars.
