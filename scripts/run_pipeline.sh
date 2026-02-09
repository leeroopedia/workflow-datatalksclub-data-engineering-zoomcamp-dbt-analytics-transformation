#!/usr/bin/env bash
# Run the full dbt pipeline: seed -> build -> test -> docs
# Usage: ./scripts/run_pipeline.sh [target]
# Example: ./scripts/run_pipeline.sh dev
#          ./scripts/run_pipeline.sh prod

set -euo pipefail

TARGET="${1:-dev}"

echo "=== Running dbt Analytics Pipeline (target: ${TARGET}) ==="
echo ""

# Step 1: Install/update packages
echo "[1/5] Installing dbt packages..."
dbt deps
echo ""

# Step 2: Load seed data
echo "[2/5] Loading seed data..."
dbt seed --target "${TARGET}"
echo ""

# Step 3: Build all models
echo "[3/5] Building models..."
dbt build --target "${TARGET}"
echo ""

# Step 4: Run tests
echo "[4/5] Running tests..."
dbt test --target "${TARGET}"
echo ""

# Step 5: Generate documentation
echo "[5/5] Generating documentation..."
dbt docs generate --target "${TARGET}"
echo ""

echo "=== Pipeline complete! ==="
echo ""
echo "To view documentation:"
echo "  dbt docs serve --target ${TARGET}"
