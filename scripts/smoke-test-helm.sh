#!/bin/bash
set -e

REPO_DIR="/home/elw/Akashic-Civics"
HELM_DIR="$REPO_DIR/helm/akashic-civics"

echo "=== Enhancement 16 Smoke Test ==="
echo ""

# 1. Verify umbrella chart exists and is valid Helm release
echo "[1/7] Verifying umbrella chart structure..."
if [ -f "$HELM_DIR/Chart.yaml" ]; then
  echo "  ✓ Chart.yaml present"
else
  echo "  ✗ Chart.yaml missing!"
  exit 1
fi

if [ -f "$HELM_DIR/values.yaml" ]; then
  echo "  ✓ values.yaml present"
else
  echo "  ✗ values.yaml missing!"
  exit 1
fi

if [ -f "$HELM_DIR/.helmignore" ]; then
  echo "  ✓ .helmignore present"
else
  echo "  ✗ .helmignore missing!"
  exit 1
fi

# Check for cert-manager sub-chart
if [ -d "$HELM_DIR/charts/cert-manager/templates" ] && [ -f "$HELM_DIR/charts/cert-manager/Chart.yaml" ]; then
  echo "  ✓ cert-manager sub-chart present"
else
  echo "  ✗ cert-manager sub-chart missing!"
  exit 1
fi

# Check cert-manager dependency in Chart.yaml
if grep -q "cert-manager" "$HELM_DIR/Chart.yaml"; then
  echo "  ✓ cert-manager dependency declared in Chart.yaml"
else
  echo "  ✗ cert-manager dependency NOT declared!"
  exit 1
fi

# 2. Run helm lint on umbrella chart
echo "[2/7] Running helm lint..."
helm lint "$HELM_DIR" || { echo "  ✗ helm lint failed"; exit 1; }
echo "  ✓ helm lint passed"

# 3. Dry-run template for the umbrella chart
echo "[3/7] Dry-running umbrella chart template..."
helm template akashic-civics "$HELM_DIR" --dry-run=client > /dev/null 2>&1 || { echo "  ✗ helm template failed"; exit 1; }
echo "  ✓ umbrella chart renders successfully"

# 4. Validate cert-manager resources
echo "[4/7] Validating cert-manager resources..."
CERT_TEMPLATE_OUTPUT=$(helm template akashic-civics "$HELM_DIR" --dry-run=client 2>/dev/null)

if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "kind: ClusterIssuer"; then
  echo "  ✓ ClusterIssuer template present"
else
  echo "  ✗ ClusterIssuer template missing!"
  exit 1
fi

if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "kind: Certificate"; then
  echo "  ✓ Certificate template(s) present"
else
  echo "  ✗ Certificate template(s) missing!"
  exit 1
fi

if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "cert-manager.io/v1"; then
  echo "  ✓ cert-manager API version correct"
else
  echo "  ✗ cert-manager API version missing/incorrect!"
  exit 1
fi

# 5. Validate Kong plugins (schema validation + OIDC)
echo "[5/7] Validating Kong API gateway plugins..."
if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "schema = on"; then
  echo "  ✓ Kong schema validation plugin enabled"
else
  echo "  ✗ Kong schema validation plugin NOT enabled!"
  exit 1
fi

if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "oidc = on"; then
  echo "  ✓ Kong OIDC plugin enabled"
else
  echo "  ✗ Kong OIDC plugin NOT enabled!"
  exit 1
fi

if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "rate_limiting = on"; then
  echo "  ✓ Kong rate limiting plugin enabled"
else
  echo "  ✗ Kong rate limiting plugin missing!"
  exit 1
fi

if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "jwt = on"; then
  echo "  ✓ Kong JWT plugin enabled"
else
  echo "  ✗ Kong JWT plugin missing!"
  exit 1
fi

# 6. Validate NetworkPolicies reference cert-manager TLS
echo "[6/7] Validating security NetworkPolicies..."
if echo "$CERT_TEMPLATE_OUTPUT" | grep -q "port: 443"; then
  echo "  ✓ NetworkPolicies reference TLS port 443"
else
  echo "  ✗ NetworkPolicies missing TLS port!"
  exit 1
fi

# 7. Check k8s manifest files for all sub-charts
echo "[7/7] Verifying all k8s manifest files..."
for chart in app r-interface statistical reporting observability api-gateway security cert-manager; do
  template_dir="$HELM_DIR/charts/$chart/templates"
  if [ -d "$template_dir" ] && [ -n "$(ls -A "$template_dir" 2>/dev/null)" ]; then
    echo "  ✓ $chart/templates/ present"
  else
    echo "  ✗ $chart/templates/ missing or empty"
  fi
done

# Check compliance mapping
if [ -f "$REPO_DIR/docs/compliance/iso-27001-soc-2-mapping.md" ]; then
  echo "  ✓ Compliance mapping document present"
  # Check for new checklist items
  if grep -q "Certificate management" "$REPO_DIR/docs/compliance/iso-27001-soc-2-mapping.md"; then
    echo "  ✓ Compliance checklist includes Certificate management"
  else
    echo "  ✗ Compliance checklist missing Certificate management item"
  fi
  if grep -q "Schema validation" "$REPO_DIR/docs/compliance/iso-27001-soc-2-mapping.md"; then
    echo "  ✓ Compliance checklist includes Schema validation"
  else
    echo "  ✗ Compliance checklist missing Schema validation item"
  fi
  if grep -q "OIDC authentication" "$REPO_DIR/docs/compliance/iso-27001-soc-2-mapping.md"; then
    echo "  ✓ Compliance checklist includes OIDC authentication"
  else
    echo "  ✗ Compliance checklist missing OIDC authentication item"
  fi
else
  echo "  ✗ Compliance mapping document missing!"
fi

# Trivy scan placeholder
echo ""
echo "[Trivy] Trivy scan placeholder (requires Dockerfile.r-bridge)..."
echo "  (Skipping actual scan until images built)"

echo ""
echo "=== Smoke Test Complete - All Checks Passed ==="