## Changelog

### 0.6.1

#### generic

- Driver: 580.95.05 → 595.91.07
- Warning: NVIDIA lists the 580 series as the last to support Maxwell, Pascal, and Volta GPUs (for example V100, P100). `autoUpgrade` is on, so nodes with these GPUs may move to a driver that does not support them. On those clusters, set `generic-gpu-operator.driver.version` to a 580.x release.
- Breaking for older GPUs: driver 580 was the last branch to support Maxwell, Pascal, and Volta (for example V100, P100). Because `autoUpgrade` is on, nodes with these GPUs move to 595 and fail to initialize. Set `generic-gpu-operator.driver.version` to `"580.95.05"` for clusters that use them.

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v26.7.2/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v26.7.2/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v26.7.2/deployments/gpu-operator/crds/nvidia.com_gpuclusters.yaml
```

### 0.6.0

Covers changes since 0.4.7, the last final release. There was no final 0.5.0.

#### aws-eks

- GPU Operator: v25.3.4 → v26.7.2
- Toolkit: v1.17.8 → v1.20.2
- Device plugin: new pin, v0.20.2
- DCGM Exporter: 4.3.1-4.4.0 → 4.6.1-4.8.4
- New GPU types: g7 family (`g7.2xlarge` to `g7.48xlarge`)
- CDI enabled

#### gcp-gke-standard

- DCGM Exporter chart: 4.4.0 → 4.8.4
- Removed unused `mapPodsMetrics` value

#### azure-aks

- GPU Operator: v25.3.4 → v26.7.2
- Toolkit: v1.17.8 → v1.20.2
- Device plugin: new pin, v0.20.2
- DCGM Exporter: 4.3.1-4.4.0 → 4.6.1-4.8.4
- CDI setting added, disabled

#### civo-talos

- GPU Operator: v25.3.4 → v26.7.2
- Device plugin: new pin, v0.20.2
- DCGM Exporter: 4.3.1-4.4.0 → 4.6.1-4.8.4
- CDI setting added, disabled

#### generic

- GPU Operator: v25.3.4 → v26.7.2
- Toolkit: v1.17.8 → v1.20.2
- Device plugin: new pin, v0.20.2
- DCGM Exporter: 4.3.1-4.4.0 → 4.6.1-4.8.4
- Driver: 570.148.08 → 580.95.05
- CDI enabled

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v26.7.2/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v26.7.2/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v26.7.2/deployments/gpu-operator/crds/nvidia.com_gpuclusters.yaml
```

### 0.4.7

#### aws-eks

- New GPU types: g7e family (`g7e.2xlarge` to `g7e.48xlarge`)

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.4/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.4/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```

### 0.4.6

#### gcp-gke-standard

- New GPU type: `nvidia-rtx-pro-6000`

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.4/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.4/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```

### 0.4.5

#### aws-eks

- GPU Operator: v25.3.2 → v25.3.4
- DCGM Exporter: 4.2.3-4.1.3 → 4.3.1-4.4.0

#### gcp-gke-standard

- DCGM Exporter chart: 4.1.3 → 4.4.0

#### azure-aks

- GPU Operator: v25.3.2 → v25.3.4
- DCGM Exporter: 4.2.3-4.1.3 → 4.3.1-4.4.0

#### civo-talos

- GPU Operator: v25.3.2 → v25.3.4
- DCGM Exporter: 4.2.3-4.1.3 → 4.3.1-4.4.0

#### generic

- GPU Operator: v25.3.2 → v25.3.4
- DCGM Exporter: 4.2.3-4.1.3 → 4.3.1-4.4.0

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.4/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.4/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```

### 0.4.4

#### aws-eks

- New GPU type: `p5.4xlarge`

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```

### 0.4.3

#### aws-eks

- New GPU types: `p6-b200.48xlarge`, g6f family (`g6f.xlarge` to `g6f.4xlarge`), `gr6f.4xlarge`, `gr6.4xlarge`, `gr6.8xlarge`, g3 family (`g3.4xlarge` to `g3.16xlarge`, `g3s.xlarge`)

#### gcp-gke-standard

- New GPU types: `nvidia-h100-mega-80gb`, `nvidia-h200-141gb`, `nvidia-b200`

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```

### 0.4.2

#### aws-eks

- DCGM Exporter ServiceMonitor enabled

#### gcp-gke-standard

- DCGM Exporter ServiceMonitor enabled

#### azure-aks

- DCGM Exporter ServiceMonitor enabled

#### civo-talos

- DCGM Exporter ServiceMonitor enabled

#### generic

- DCGM Exporter ServiceMonitor enabled

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```

### 0.4.1

#### aws-eks

- GPU Operator: v25.3.1 → v25.3.2
- MIG strategy set to `mixed`; fixed MIG detection and permissions for GPU Feature Discovery and device plugin

#### azure-aks

- GPU Operator: v25.3.1 → v25.3.2
- MIG strategy set to `mixed`; fixed MIG detection and permissions for GPU Feature Discovery and device plugin

#### civo-talos

- GPU Operator: v25.3.1 → v25.3.2
- MIG strategy set to `mixed`; fixed MIG detection and permissions for GPU Feature Discovery and device plugin

#### generic

- GPU Operator: v25.3.1 → v25.3.2
- MIG strategy set to `mixed`; fixed MIG detection and permissions for GPU Feature Discovery and device plugin

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.2/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```

### 0.4.0

#### gcp-gke-standard

- Reverted to the standalone DCGM Exporter chart (4.1.3) instead of GPU Operator

If you are applying this chart using ArgoCD, you need to apply the following CRDs:

```shell
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.1/deployments/gpu-operator/crds/nvidia.com_nvidiadrivers.yaml
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/gpu-operator/refs/tags/v25.3.1/deployments/gpu-operator/crds/nvidia.com_clusterpolicies.yaml
```
