#!/bin/bash

# Deploy Terraform infrastructure layer by layer
# Usage: bash deploy-infrastructure.sh [--destroy]

set -e

TERRAFORM_DIR="terraform/layer"
LAYERS=("foundation" "network" "platform" "workloads")
DESTROY_MODE=false

# Parse arguments
if [ "$1" = "--destroy" ]; then
    DESTROY_MODE=true
fi

if [ "$DESTROY_MODE" = true ]; then
    echo "🗑️  Destroying infrastructure (reverse order)..."
    
    # Destroy in reverse order
    for ((i=${#LAYERS[@]}-1; i>=0; i--)); do
        layer="${LAYERS[i]}"
        echo ""
        echo "➤ Destroying $layer layer..."
        cd "$TERRAFORM_DIR/$layer"
        terraform destroy -auto-approve
        cd - > /dev/null
    done
    
    echo ""
    echo "✅ Destroy completed!"
else
    echo "🚀 Deploying infrastructure (layer by layer)..."
    
    for layer in "${LAYERS[@]}"; do
        echo ""
        echo "➤ Deploying $layer layer..."
        cd "$TERRAFORM_DIR/$layer"
        terraform init
        terraform apply -auto-approve
        cd - > /dev/null
    done
    
    echo ""
    echo "✅ Deployment completed!"
fi
