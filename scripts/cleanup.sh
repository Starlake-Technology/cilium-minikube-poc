#!/bin/bash
CLUSTER_NAME="ciliumpoc"

echo "Deleting minikube cluster ${CLUSTER_NAME}..."
minikube delete -p "${CLUSTER_NAME}"

echo "Stopping external echo server..."
docker rm -f echo-server 2>/dev/null || true

echo "Removing temporary files..."
rm -f .external_ip

echo "Cleanup complete."
