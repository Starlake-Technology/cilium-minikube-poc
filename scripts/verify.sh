#!/bin/bash
set -e

CLUSTER_NAME="ciliumpoc"
TARGET_IP=$(cat .external_ip)

echo "--- Node Information ---"
kubectl get nodes -o wide -L egress-gateway

echo ""
echo "--- Testing Egress SNAT ---"
# We use -s to be silent and jq to parse the response from mendhak/http-https-echo
RESPONSE=$(kubectl exec -n demo client -- curl -s "http://${TARGET_IP}")
EGRESS_IP=$(echo "$RESPONSE" | jq -r '.ip' | sed 's/.*://')

# Fallback: if jq failed or output is empty
if [ -z "$EGRESS_IP" ] || [ "$EGRESS_IP" == "null" ]; then
    echo "Raw response from echo server:"
    echo "$RESPONSE"
else
    echo "Current Egress IP detected by echo-server: ${EGRESS_IP}"

    NODE_NAME=$(kubectl get nodes -o json | jq -r ".items[] | select(.status.addresses[] | select(.address==\"$EGRESS_IP\")) | .metadata.name")
    if [ -n "$NODE_NAME" ]; then
        echo "This corresponds to node: ${NODE_NAME}"
    else
        echo "Could not map Egress IP to a cluster node. It might be the node's external IP or a masqueraded IP."
    fi
fi

echo ""
echo "To test High Availability failover:"
echo "1. Identify the node currently acting as gateway (e.g., ciliumpoc-m03)."
echo "2. Run: minikube node stop ${NODE_NAME} -p ${CLUSTER_NAME}"
echo "3. Run this verify script again to see if the egress IP changed to the other gateway node."
