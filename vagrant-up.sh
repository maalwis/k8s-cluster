#!/bin/bash
set -e

cd "$(dirname "$0")/vagrant"

echo "Starting Kubernetes VMs..."
vagrant up

echo "All VMs started."