#!/usr/bin/env bash
# Setup script for the dbt Analytics Transformation project
# This script installs dependencies and prepares the project for development

set -euo pipefail

echo "=== dbt Analytics Transformation - Setup ==="
echo ""

# Check Python version
python3 --version || { echo "ERROR: Python 3 is required"; exit 1; }

# Create virtual environment if it doesn't exist
if [ ! -d ".venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv .venv
fi

# Activate virtual environment
echo "Activating virtual environment..."
source .venv/bin/activate

# Install dependencies
echo "Installing Python dependencies..."
pip install --quiet --upgrade pip
pip install --quiet -r requirements.txt

# Install dbt packages (dbt_utils, codegen)
echo "Installing dbt packages..."
dbt deps

# Copy example profiles if user doesn't have one
if [ ! -f "$HOME/.dbt/profiles.yml" ]; then
    echo ""
    echo "NOTE: No profiles.yml found at ~/.dbt/profiles.yml"
    echo "An example profile has been provided at profiles/profiles.example.yml"
    echo "Copy it to ~/.dbt/ and update with your configuration:"
    echo ""
    echo "  mkdir -p ~/.dbt"
    echo "  cp profiles/profiles.example.yml ~/.dbt/profiles.yml"
    echo ""
fi

echo ""
echo "=== Setup complete! ==="
echo ""
echo "Next steps:"
echo "  1. Configure your profile:  cp profiles/profiles.example.yml ~/.dbt/profiles.yml"
echo "  2. Load seed data:          dbt seed"
echo "  3. Build all models:        dbt build"
echo "  4. Run tests:               dbt test"
echo "  5. Generate docs:           dbt docs generate && dbt docs serve"
