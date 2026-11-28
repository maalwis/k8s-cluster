#!/bin/bash
set -e

cd "$(dirname "$0")/vagrant"

echo "Gracefully shutting down Kubernetes VMs..."
vagrant halt

echo "All VMs stopped. Existing configurations are preserved."