#!/bin/bash
set -e

CLUSTER_NAME="ciliumpoc"

echo "Applying egress-failover-automation..."
kubectl apply -f scripts/egress-failover-automation.yaml

echo "Waiting for cilium-node-cleaner to be ready..."
kubectl rollout status deployment/cilium-node-cleaner -n kube-system

echo "Egress failover automation deployed."
