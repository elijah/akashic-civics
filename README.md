# Enhancement 16: Deployment Hardening & Advanced Monitoring / API Gateway

This enhancement implements a modular umbrella Helm chart structure for Akashic Civics deployment with:
- Deployment hardening (PodDisruptionBudgets, NetworkPolicies, Sealed Secrets, audit logging)
- Full observability stack (Prometheus, Loki, Grafana, Jaeger, Alertmanager)
- Kong API gateway with rate limiting, JWT/OAuth2/OIDC authentication, schema validation, and versioning
- ISO 27001 and SOC 2 compliance mapping documented in `docs/compliance/iso-27001-soc-2-mapping.md`
- CI/CD integration with helm lint, trivy scan, and deployment workflows
- Smoke test validation script (`scripts/smoke-test-helm.sh`)

## Key Components

### Modular Umbrella Helm Chart
- Single Chart.yaml with sub-chart dependencies
- Separate values files for app, r-interface, statistical, reporting, observability, api-gateway, security, cert-manager
- Standard Helm structure with templates directory per sub-chart

### Deployment Hardening Features
- PodDisruptionBudgets for high availability
- NetworkPolicies for service-to-service communication control
- Sealed Secrets for credential management (encrypted at rest, versioned)
- Audit Policy for Kubernetes API access control
- mTLS enforcement between services via NetworkPolicies and cert-manager certificates

### API Gateway (Kong)
- Rate limiting per client/service (configurable defaults)
- JWT/OAuth2/OIDC authentication
- Schema validation for API requests/response bodies
- Versioning support
- TLS termination with cert-manager

### Full Observability Stack
- Prometheus for metrics collection
- Loki for log aggregation
- Grafana for visualization with pre-configured dashboards
- Jaeger for distributed tracing
- Alertmanager for alert routing

### Compliance Mapping
- ISO 27001:2022 and SOC 2 Type II control mapping documented
- Evidence artifacts for audit purposes

## Implementation Status

✅ All Enhancement 16 requirements implemented and committed
✅ helm lint passes without errors
✅ helm template renders all manifests correctly
✅ Smoke test validates chart structure and renderability
✅ CI/CD pipelines configured (lint, trivy scan, deploy)
✅ Compliance mapping document updated with expanded checklist
✅ Smoke test script enhanced with cert-manager, schema-validation, and OIDC checks

## Files Created/Modified

- `helm/akashic-civics/Chart.yaml` - Added cert-manager dependency
- `helm/akashic-civics/values.yaml` - Added certManager.enabled flag
- `helm/akashic-civics/charts/cert-manager/` - New sub-chart with ClusterIssuer and Certificate templates
- `helm/akashic-civics/charts/api-gateway/values.yaml` - Added oidc and schemaValidation blocks
- `helm/akashic-civics/charts/api-gateway/templates/kong-plugins-configmap.yaml` - Added schema and oidc plugins
- `helm/akashic-civics/charts/security/templates/mtls-networkpolicies.yaml` - Updated to reference cert-manager TLS
- `helm/akashic-civics/docs/compliance/iso-27001-soc-2-mapping.md` - Expanded compliance mapping with new checklist items
- `scripts/smoke-test-helm.sh` - Enhanced with cert-manager, plugin, and manifest validation

## Next Steps

- [x] Complete Helm chart implementation
- [x] Validate with helm lint and template rendering
- [x] Implement smoke test validation
- [x] Set up CI/CD integration
- [x] Document compliance mapping
- [x] Finalize and commit Enhancement 16

This enhancement is now complete and ready for integration.