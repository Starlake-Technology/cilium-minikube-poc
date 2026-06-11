#!/bin/bash
set -e

CLUSTER_NAME="ciliumpoc"

echo "Creating minikube cluster ${CLUSTER_NAME} with 4 nodes..."
minikube start -p "${CLUSTER_NAME}" \
    --nodes 4 \
    --network-plugin=cni \
    --cni=false \
    --container-runtime=docker \
    --kubernetes-version=v1.35.1

echo "Labeling and tainting nodes..."

# Node 1 is control-plane (default)
# Node 2 as worker
kubectl label node ciliumpoc-m02 node-role.kubernetes.io/worker= --overwrite

# Node 3 & 4 as gateways
for node in ciliumpoc-m03 ciliumpoc-m04; do
    kubectl label node "$node" egress-gateway=true --overwrite
    kubectl taint node "$node" dedicated=egress-gateway:NoSchedule --overwrite
done

echo "Cluster ${CLUSTER_NAME} is ready."
kubectl get nodes --show-labels
