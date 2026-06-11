#!/bin/bash
set -e

CLUSTER_NAME="ciliumpoc"
TARGET_IP=$(cat .external_ip)

if [ -z "$TARGET_IP" ]; then
    echo "Error: .external_ip not found. Run 03-setup-external-target.sh first."
    exit 1
fi

echo "Deploying demo workload..."
kubectl apply -f - <<EOF
apiVersion: v1
kind: Namespace
metadata:
  name: demo
---
apiVersion: v1
kind: Pod
metadata:
  name: client
  namespace: demo
  labels:
    app: test-app
spec:
  containers:
  - name: netshoot
    image: nicolaka/netshoot
    command: ["sleep", "infinite"]
  # Ensure it doesn't land on gateway nodes
  affinity:
    nodeAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        nodeSelectorTerms:
        - matchExpressions:
          - key: egress-gateway
            operator: DoesNotExist
EOF

echo "Workload deployed."
echo "Waiting for pod to be ready..."
kubectl wait --for=condition=Ready pod/client -n demo --timeout=2m
