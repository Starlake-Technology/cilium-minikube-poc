#!/bin/bash
set -e

CLUSTER_NAME="ciliumpoc"
TARGET_IP=$(cat .external_ip)

if [ -z "$TARGET_IP" ]; then
    echo "Error: .external_ip not found. Run 03-setup-external-target.sh first."
    exit 1
fi

echo "Deploying CiliumEgressGatewayPolicy..."
kubectl apply -f - <<EOF
apiVersion: cilium.io/v2
kind: CiliumEgressGatewayPolicy
metadata:
  name: egress-ha
  annotations:
    version: "1"
spec:
  selectors:
    - podSelector:
        matchLabels:
          app: test-app
  destinationCIDRs:
    - ${TARGET_IP}/32
  egressGateways:
    - nodeSelector:
        matchLabels:
          egress-gateway: "true"
  egressGateway:
    nodeSelector:
      matchLabels:
        dummy-label: dummy
EOF

echo "Policy deployed."
