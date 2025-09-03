# Interview Q&A Cheatsheet

**Q: How did you provision Azure?**  
A: Terraform modules created RG, ACR, Key Vault, and AKS with managed identity and Azure Monitor integration. Outputs feed into CI/CD.

**Q: How does your deployment pipeline work?**  
A: CI builds and scans Docker images, tags them with git SHA, pushes to ACR; CD updates k8s manifests and triggers a rolling update. `kubectl rollout status` monitors progress.

**Q: How are secrets managed?**  
A: Secrets are stored in Azure Key Vault. Pods mount via CSI Secrets Store driver; sensitive values can sync to k8s Secret only when necessary.

**Q: Observability?**  
A: Azure Monitor for cluster/container logs; Prometheus/Grafana for app metrics dashboards (K8s and app-specific).

**Q: Security posture?**  
A: RBAC, managed identity, ACR pull via AcrPull, image scanning (Trivy/ACR), least-privilege, ingress TLS (cert-manager), and optional NetworkPolicies.
