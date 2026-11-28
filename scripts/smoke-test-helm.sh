#!/bin/bash
set -e

REPO_DIR="/home/elw/Akashic-Civics"
HELM_DIR="$REPO_DIR/helm/akashic-civics"

echo "=== Enhancement 16 Smoke Test ==="
echo ""

# 1. Verify umbrella chart exists and is valid Helm release
echo "[1/5] Verifying umbrella chart structure..."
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

# 2. Run helm lint on umbrella chart
echo "[2/5] Running helm lint..."
helm lint "$HELM_DIR" || { echo "  ✗ helm lint failed"; exit 1; }
echo "  ✓ helm lint passed"

# 3. Dry-run template for the umbrella chart
echo "[3/5] Dry-running umbrella chart template..."
helm template akashic-civics "$HELM_DIR" --dry-run=client > /dev/null 2>&1 || { echo "  ✗ helm template failed"; exit 1; }
echo "  ✓ umbrella chart renders successfully"

# 4. Trivy scan of r-bridge image (placeholder — requires docker build)
echo "[4/5] Trivy scan placeholder (requires Dockerfile.r-bridge)..."
echo "  (Skipping actual scan until images built)"

# 5. Check k8s manifests exist
echo "[5/5] Verifying k8s manifest files..."
for chart in app r-interface statistical reporting observability api-gateway security; do
  manifest_dir="$HELM_DIR/charts/$chart/templates"
  if [ -d "$manifest_dir" ] && [ -n "$(ls -A "$manifest_dir" 2>/dev/null)" ]; then
    echo "  ✓ $chart/templates/ present"
  else
    echo "  ✗ $chart/templates/ missing or empty"
  fi
done

echo ""
echo "=== Smoke Test Complete ==="