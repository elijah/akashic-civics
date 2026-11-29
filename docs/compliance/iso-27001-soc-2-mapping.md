# ISO 27001 / SOC 2 Control Mapping

## Scope

This document maps the Akashic Civics Enhancement 16 implementation to ISO 27001:2022 and SOC 2 Type II control requirements. All controls are implemented via the modular umbrella Helm chart at `helm/akashic-civics/`.

---

## ISO 27001:2022 Controls

| Control | Requirement | Implementation | Evidence Artifact |
|---|---|---|---|
| **A.9 Access Control** | 9.1-9.4: User access management, privilege restriction, role-based access | Kong API gateway with JWT/OIDC/OAuth2 authentication, per-client rate limiting, API key fallback; mTLS between services; NetworkPolicies restrict ingress/egress | `helm/akashic-civics/charts/api-gateway/`, `helm/akashic-civics/charts/security/charts/` |
| **A.10 Cryptography** | 10.1-10.3: Encryption in transit and at rest, key management, certificate management | TLS termination via cert-manager; mTLS between services enforced through NetworkPolicies; Sealed Secrets for credential rotation; cert-manager ClusterIssuer and Certificate resources deployed | `helm/akashic-civics/charts/security/`, `helm/akashic-civics/charts/observability/` |
| **A.12 Operations Security** | 12.1-12.7: Operational procedures, privilege management, logging, backups, malware protection, logging channels | Prometheus + Loki + Jaeger + Grafana + Alertmanager stack; automated backups via volume snapshots; audit policy enforcement; Alertmanager routing for alerts | `helm/akashic-civics/charts/observability/`, `helm/akashic-civics/charts/security/` |
| **A.14 Security Requirements** | 14.1-14.2: Security requirements in development contracts, system security testing | Vulnerability scanning via Trivy in CI; image signing; CI pipeline gating (helm lint, trivy scan) | `.github/workflows/ci.yml`, `.github/workflows/deploy.yml` |

---

## SOC 2 Type II Controls

| Control | Requirement | Implementation | Evidence Artifact |
|---|---|---|---|
| **CC6.1 System Operations** | Change management, capacity management, vulnerability management | Helm chart versioning + semantic release; CI/CD with `helm lint`, `trivy` image scanning; alerts for resource thresholds; health checks and PDBs | `.github/workflows/`, `helm/akashic-civics/` |
| **CC7.2 Transmission Security** | Encryption of data in transit | mTLS between services; Kong API gateway terminates TLS with cert-manager certificates; all external traffic via HTTPS | `helm/akashic-civics/charts/security/`, `helm/akashic-civics/charts/api-gateway/` |
| **CC7.3 Data Protection** | Data classification, retention, disposal | Immutable audit log storage via configured `storageClass: immutable`; WORM bucket integration documented; data retention policies in dashboard configurations | `helm/akashic-civics/charts/security/templates/audit-policy.yaml`, `helm/akashic-civics/charts/observability/` |

---

## Compliance Evidence Checklist

- [ ] **TLS deployment** — All external traffic served via HTTPS with valid cert-manager certificates; mTLS enforced between services
- [ ] **Secret management** — All credentials stored in Sealed Secrets; no plaintext secrets in Helm values; CI pipeline validates secret rotation
- [ ] **Audit logging** — Request audit policy captures Kubernetes API access; immutable storage configured; logs forwarded to SIEM-ready output
- [ ] **Network segmentation** — NetworkPolicies restrict inter-service communication; ingress only via API gateway
- [ ] **Monitoring & alerting** — Prometheus + Loki + Jaeger + Grafana + Alertmanager fully deployed; Alertmanager rules configured for disparity gap and missing rate thresholds
- [ ] **API gateway controls** — Kong enforces rate limiting, JWT/OIDC validation, schema validation; API versioning deployed
- [ ] **Certificate management** — cert-manager ClusterIssuer and Certificate resources deployed; TLS certificates valid for ingress and mTLS services
- [ ] **Schema validation** — Kong schema plugin validates API request/response bodies against defined schemas
- [ ] **OIDC authentication** — Kong OIDC plugin configured for OpenID Connect authentication against corporate IdP

---

*Generated as part of Enhancement 16: Deployment Hardening & Advanced Monitoring / API Gateway*