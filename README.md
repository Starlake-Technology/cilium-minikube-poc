# Cilium Egress Gateway PoC

This repository contains scripts to automate the creation of a Proof of Concept (PoC) for Cilium Egress Gateway using Minikube.

## Architecture

- **Minikube Cluster**: Named `ciliumpoc` with 4 nodes.
  - `ciliumpoc`: Control Plane.
  - `ciliumpoc-m02`: Worker node (labeled `node-role.kubernetes.io/worker=`).
  - `ciliumpoc-m03`: Gateway node 1 (labeled `egress-gateway=true`, tainted `dedicated=egress-gateway:NoSchedule`).
  - `ciliumpoc-m04`: Gateway node 2 (labeled `egress-gateway=true`, tainted `dedicated=egress-gateway:NoSchedule`).
- **External Target**: A Docker container running `mendhak/http-https-echo` on the same Docker network as Minikube.
- **Cilium**: Installed via Helm with Egress Gateway enabled.
- **Workload**: A pod in the `demo` namespace labeled `app=test-app`.
- **Policy**: `CiliumEgressGatewayPolicy` configured to route traffic from the test pod to the external target via the gateway nodes.

## Prerequisites

- [Minikube](https://minikube.sigs.k8s.io/docs/start/)
- [Cilium CLI](https://docs.cilium.io/en/stable/gettingstarted/k8s-install-default/#install-the-cilium-cli)
- [Helm](https://helm.sh/docs/intro/install/)
- Docker

## Setup Instructions

### 1. Create the Cluster
Provision the 4-node cluster and apply labels/taints.
```bash
./scripts/01-create-cluster.sh
```

### 2. Install Cilium
Install Cilium with Egress Gateway features enabled.
```bash
./scripts/02-install-cilium.sh
```

### 3. Setup External Target
Run the echo server in a Docker container.
```bash
./scripts/03-setup-external-target.sh
```

### 4. Deploy Workload
Deploy the test pod.
```bash
./scripts/04-deploy-workload.sh
```

### 5. Deploy Policy
Deploy the Egress Gateway policy.
```bash
./scripts/05-deploy-policy.sh
```

### 6. Deploy Failover Automation
Apply the egress failover automation to handle node health monitoring.
```bash
./scripts/06-egress-failover.sh
```

## Verification

### Check Egress SNAT
Run the verification script to see which Gateway IP is being used.
```bash
./scripts/verify.sh
```
The output will show the IP detected by the echo server and which node it corresponds to.

### Test High Availability (Failover)
1. Identify the current gateway node from the `verify.sh` output.
2. Stop that node:
   ```bash
   minikube node stop <node-name> -p ciliumpoc
   ```
3. Run the verification script again:
   ```bash
   ./scripts/verify.sh
   ```
   You should see that the traffic now originates from the other gateway node's IP, demonstrating failover.

## Cleanup
To remove the cluster and the echo server:
```bash
./scripts/cleanup.sh
```
