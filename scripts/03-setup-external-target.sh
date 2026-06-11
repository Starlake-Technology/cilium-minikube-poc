#!/bin/bash
set -e

CLUSTER_NAME="ciliumpoc"
NETWORK_NAME="${CLUSTER_NAME}"

echo "Starting external echo server..."
# Remove if exists
docker rm -f echo-server 2>/dev/null || true

docker run -d --name echo-server --network "${NETWORK_NAME}" -e HTTP_PORT=80 mendhak/http-https-echo

TARGET_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' echo-server)

echo "External target is running at: ${TARGET_IP}"
echo "You can use this IP in your CiliumEgressGatewayPolicy."

# Save it to a file for other scripts
echo "${TARGET_IP}" > .external_ip
