#!/bin/bash
set -e

CLUSTER_NAME="ciliumpoc"

# Ensure we are on the right context
kubectl config use-context "${CLUSTER_NAME}"

echo "Adding Cilium Helm repo..."
helm repo add cilium https://helm.cilium.io/ || true
helm repo update

echo "Installing Cilium via Helm..."
helm upgrade --install cilium cilium/cilium --version 1.19.4 \
    --namespace kube-system \
    --set egressGateway.enabled=true \
    --set bpf.masquerade=true \
    --set kubeProxyReplacement=true \
    --set k8sServiceHost=$(minikube ip -p "${CLUSTER_NAME}") \
    --set k8sServicePort=8443

echo "Waiting for Cilium to be ready..."
cilium status --wait

echo "Waiting for nodes to be ready..."
kubectl wait --for=condition=Ready nodes --all --timeout=5m

echo "Cilium is installed and egress gateway is enabled."
