## Changelog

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
