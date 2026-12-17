## tfy-k8s-aws-eks-inframold
Inframold, the superchart that configure your cluster on aws for truefoundry.

## Parameters

### Global Parameters

| Name                        | Description                                                                                                                                                                                                  | Value  |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------ |
| `global.repoURL`            | Override chart repository URL for all Argo CD Applications                                                                                                                                                   | `""`   |
| `global.deployment.enabled` | Flag to enable deploying applications from the control plane. Set to false for an AI Gateway-only setup, which turns off tfyBuild, sfyManifestService, tfyController and tfyConfigs in the truefoundry chart | `true` |
| `tenantName`                | Parameters for tenantName                                                                                                                                                                                    | `""`   |
| `controlPlaneURL`           | Parameters for controlPlaneURL                                                                                                                                                                               | `""`   |
| `clusterName`               | Name of the cluster                                                                                                                                                                                          | `""`   |
| `tags`                      | AWS resource tags applied to Karpenter-launched EC2 nodes and dynamically-provisioned EBS PVC volumes                                                                                                        | `{}`   |
| `registry`                  | registry to override in the chart components                                                                                                                                                                 | `""`   |
| `imagePullSecrets`          | imagePullSecrets to override in the chart components                                                                                                                                                         | `[]`   |
| `tolerations`               | Tolerations for the all chart components                                                                                                                                                                     | `[]`   |
| `affinity`                  | Affinity for the all chart components                                                                                                                                                                        | `{}`   |

### argocd parameters

| Name                    | Description                                  | Value  |
| ----------------------- | -------------------------------------------- | ------ |
| `argocd.enabled`        | Flag to enable ArgoCD                        | `true` |
| `argocd.syncPolicy`     | ArgoCD syncPolicy for the argocd Application | `{}`   |
| `argocd.tolerations`    | Tolerations for ArgoCD                       | `[]`   |
| `argocd.affinity`       | Affinity for ArgoCD                          | `{}`   |
| `argocd.valuesOverride` | Config override from default config values   | `{}`   |

### argoWorkflows parameters

| Name                           | Description                                                                                                                                      | Value  |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------ | ------ |
| `argoWorkflows.enabled`        | Flag to enable Argo Workflows. Image builds (tfyBuild in the truefoundry chart) run on Argo Workflows, so they are turned off when this is false | `true` |
| `argoWorkflows.syncPolicy`     | ArgoCD syncPolicy for the argo-workflows Application                                                                                             | `{}`   |
| `argoWorkflows.tolerations`    | Tolerations for Argo Workflows                                                                                                                   | `[]`   |
| `argoWorkflows.affinity`       | Affinity for Argo Workflows                                                                                                                      | `{}`   |
| `argoWorkflows.valuesOverride` | Config override from default config values                                                                                                       | `{}`   |

### argoRollouts parameters

| Name                          | Description                                         | Value  |
| ----------------------------- | --------------------------------------------------- | ------ |
| `argoRollouts.enabled`        | Flag to enable Argo Rollouts                        | `true` |
| `argoRollouts.syncPolicy`     | ArgoCD syncPolicy for the argo-rollouts Application | `{}`   |
| `argoRollouts.tolerations`    | Tolerations for Argo Rollouts                       | `[]`   |
| `argoRollouts.affinity`       | Affinity for Argo Rollouts                          | `{}`   |
| `argoRollouts.valuesOverride` | Config override from default config values          | `{}`   |

### certManager parameters

| Name                                     | Description                                                                       | Value   |
| ---------------------------------------- | --------------------------------------------------------------------------------- | ------- |
| `certManager.enabled`                    | Flag to enable Cert Manager                                                       | `false` |
| `certManager.syncPolicy`                 | ArgoCD syncPolicy for the cert-manager Application                                | `{}`    |
| `certManager.tolerations`                | Tolerations for Cert Manager                                                      | `[]`    |
| `certManager.podLabels`                  | Pod labels for Cert Manager. For Azure will be applied to serviceaccount as well. | `{}`    |
| `certManager.serviceAccount.annotations` | Service account annotations for Cert Manager.                                     | `{}`    |
| `certManager.affinity`                   | Affinity for Cert Manager                                                         | `{}`    |
| `certManager.valuesOverride`             | Config override from default config values                                        | `{}`    |

### certManager issuers parameters

| Name                                | Description                                                   | Value  |
| ----------------------------------- | ------------------------------------------------------------- | ------ |
| `certManager.config.enabled`        | Flag to enable certManager config                             | `true` |
| `certManager.config.syncPolicy`     | ArgoCD syncPolicy for the tfy-cert-manager-config Application | `{}`   |
| `certManager.config.issuers`        | Map of issuers and their certificate configuration            | `{}`   |
| `certManager.config.valuesOverride` | Config override from default config values                    | `{}`   |

### metricsServer parameters

| Name                           | Description                                          | Value  |
| ------------------------------ | ---------------------------------------------------- | ------ |
| `metricsServer.enabled`        | Flag to enable Metrics Server                        | `true` |
| `metricsServer.enabled`        | Flag to enable Metrics Server                        | `true` |
| `metricsServer.syncPolicy`     | ArgoCD syncPolicy for the metrics-server Application | `{}`   |
| `metricsServer.tolerations`    | Tolerations for Metrics Server                       | `[]`   |
| `metricsServer.affinity`       | Affinity for Metrics Server                          | `{}`   |
| `metricsServer.valuesOverride` | Config override from default config values           | `{}`   |

### AWS parameters

| Name                                           | Description                                                        | Value   |
| ---------------------------------------------- | ------------------------------------------------------------------ | ------- |
| `aws.awsLoadBalancerController.enabled`        | Flag to enable AWS Load Balancer Controller                        | `true`  |
| `aws.awsLoadBalancerController.syncPolicy`     | ArgoCD syncPolicy for the aws-load-balancer-controller Application | `{}`    |
| `aws.awsLoadBalancerController.roleArn`        | Role ARN for AWS Load Balancer Controller                          | `""`    |
| `aws.awsLoadBalancerController.vpcId`          | VPC ID of AWS EKS cluster                                          | `""`    |
| `aws.awsLoadBalancerController.region`         | region of AWS EKS cluster                                          | `""`    |
| `aws.awsLoadBalancerController.affinity`       | Affinity for AWS LoadBalancer                                      | `{}`    |
| `aws.awsLoadBalancerController.tolerations`    | Tolerations for AWS LoadBalancer                                   | `[]`    |
| `aws.awsLoadBalancerController.valuesOverride` | Config override from default config values                         | `{}`    |
| `aws.karpenter.enabled`                        | Flag to enable Karpenter                                           | `true`  |
| `aws.karpenter.syncPolicy`                     | ArgoCD syncPolicy for the karpenter Application                    | `{}`    |
| `aws.karpenter.clusterEndpoint`                | Cluster endpoint for Karpenter                                     | `""`    |
| `aws.karpenter.roleArn`                        | Role ARN for Karpenter                                             | `""`    |
| `aws.karpenter.instanceProfile`                | Instance profile for Karpenter                                     | `""`    |
| `aws.karpenter.defaultZones`                   | Default zones list for Karpenter                                   | `[]`    |
| `aws.karpenter.affinity`                       | Affinity for Karpenter                                             | `{}`    |
| `aws.karpenter.tolerations`                    | Tolerations for Karpenter                                          | `[]`    |
| `aws.karpenter.kmsKeyID`                       | KMS Key ID for Karpenter                                           | `""`    |
| `aws.karpenter.interruptionQueue`              | Interruption queue name for Karpenter                              | `""`    |
| `aws.karpenter.valuesOverride`                 | Config override from default config values                         | `{}`    |
| `aws.karpenter.config.enabled`                 | Flag to enable karpenter config                                    | `true`  |
| `aws.karpenter.config.syncPolicy`              | ArgoCD syncPolicy for the karpenter-config Application             | `{}`    |
| `aws.karpenter.config.valuesOverride`          | Config override for karpenter config                               | `{}`    |
| `aws.awsEbsCsiDriver.enabled`                  | Flag to enable AWS EBS CSI Driver                                  | `true`  |
| `aws.awsEbsCsiDriver.syncPolicy`               | ArgoCD syncPolicy for the aws-ebs-csi-driver Application           | `{}`    |
| `aws.awsEbsCsiDriver.roleArn`                  | Role ARN for AWS EBS CSI Driver                                    | `""`    |
| `aws.awsEbsCsiDriver.affinity`                 | Affinity for AWS EBS CSI Driver                                    | `{}`    |
| `aws.awsEbsCsiDriver.tolerations`              | Tolerations for AWS EBS CSI Driver                                 | `[]`    |
| `aws.awsEbsCsiDriver.kmsKeyID`                 | KMS Key ID for AWS EBS CSI Driver                                  | `""`    |
| `aws.awsEbsCsiDriver.valuesOverride`           | Config override from default config values                         | `{}`    |
| `aws.awsEfsCsiDriver.enabled`                  | Flag to enable AWS EFS CSI Driver                                  | `true`  |
| `aws.awsEfsCsiDriver.syncPolicy`               | ArgoCD syncPolicy for the aws-efs-csi-driver Application           | `{}`    |
| `aws.awsEfsCsiDriver.fileSystemId`             | File system ID for AWS EFS CSI Driver                              | `""`    |
| `aws.awsEfsCsiDriver.roleArn`                  | Role ARN for AWS EFS CSI Driver                                    | `""`    |
| `aws.awsEfsCsiDriver.affinity`                 | Affinity for AWS EFS CSI Driver                                    | `{}`    |
| `aws.awsEfsCsiDriver.tolerations`              | Tolerations for AWS EFS CSI Driver                                 | `[]`    |
| `aws.awsEfsCsiDriver.valuesOverride`           | Config override from default config values                         | `{}`    |
| `aws.inferentia.enabled`                       | Flag to enable Inferentia                                          | `false` |
| `aws.inferentia.syncPolicy`                    | ArgoCD syncPolicy for the tfy-inferentia-operator Application      | `{}`    |
| `aws.inferentia.affinity`                      | Affinity for AWS EFS CSI Driver                                    | `{}`    |
| `aws.inferentia.tolerations`                   | Tolerations for AWS EFS CSI Driver                                 | `[]`    |
| `aws.inferentia.valuesOverride`                | Config override from default config values                         | `{}`    |

### gpu parameters

| Name                 | Description                                            | Value    |
| -------------------- | ------------------------------------------------------ | -------- |
| `gpu.enabled`        | Flag to enable Tfy GPU Operator                        | `true`   |
| `gpu.syncPolicy`     | ArgoCD syncPolicy for the tfy-gpu-operator Application | `{}`     |
| `gpu.clusterType`    | Cluster type for Tfy GPU Operator                      | `awsEks` |
| `gpu.valuesOverride` | Config override from default config values             | `{}`     |

### truefoundry parameters

| Name                          | Description                                                                                                                             | Value    |
| ----------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| `truefoundry.enabled`         | Flag to enable TrueFoundry                                                                                                              | `false`  |
| `truefoundry.syncPolicy`      | ArgoCD syncPolicy for the truefoundry Application                                                                                       | `{}`     |
| `truefoundry.devMode.enabled` | Flag to enable TrueFoundry Dev mode                                                                                                     | `false`  |
| `truefoundry.resourceTier`    | Resource tier for the control plane: small (dev and testing), medium (small production workloads) or large (large production workloads) | `medium` |
| `truefoundry.valuesOverride`  | Config override from default config values                                                                                              | `{}`     |

### truefoundryBootstrap parameters

| Name                                       | Description                                                               | Value  |
| ------------------------------------------ | ------------------------------------------------------------------------- | ------ |
| `truefoundry.truefoundryBootstrap.enabled` | Flag to enable bootstrap job to prep cluster for truefoundry installation | `true` |

### Truefoundry virtual service parameters

| Name                                         | Description                                        | Value   |
| -------------------------------------------- | -------------------------------------------------- | ------- |
| `truefoundry.virtualservice.enabled`         | Flag to enable virtualservice                      | `false` |
| `truefoundry.virtualservice.hosts`           | Hosts for truefoundry virtualservice               | `[]`    |
| `truefoundry.virtualservice.gateways`        | Istio gateways to be configured for virtualservice | `[]`    |
| `truefoundry.virtualservice.annotations`     | Annotations for truefoundry virtualservice         | `{}`    |
| `truefoundry.existingTruefoundryCredsSecret` | Secret name for existing Truefoundry creds         | `""`    |

### database. Can be left empty if using the dev mode parameters

| Name                                                | Description                                                                                                                               | Value   |
| --------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ------- |
| `truefoundry.database.host`                         | Hostname of the database                                                                                                                  | `""`    |
| `truefoundry.database.name`                         | Name of the database                                                                                                                      | `""`    |
| `truefoundry.database.username`                     | Username of the database                                                                                                                  | `""`    |
| `truefoundry.database.password`                     | Password of the database                                                                                                                  | `""`    |
| `truefoundry.tfyApiKey`                             | API Key for TrueFoundry                                                                                                                   | `""`    |
| `truefoundry.licenseJwt`                            | License JWT provided by the TrueFoundry team. Ignored when existingTruefoundryCredsSecret is set (add LICENSE_JWT to that secret instead) | `""`    |
| `truefoundry.imagePullSecrets`                      | Image pull secrets for TrueFoundry                                                                                                        | `[]`    |
| `truefoundry.truefoundryImagePullConfigJSON`        | Json config for authenticating to the TrueFoundry registry                                                                                | `""`    |
| `truefoundry.truefoundry_iam_role_arn_annotations`  | IAM role annotations for service accounts                                                                                                 | `{}`    |
| `truefoundry.defaultCloudProvider`                  | Default cloud provider                                                                                                                    | `aws`   |
| `truefoundry.storageConfiguration.awsS3BucketName`  | AWS S3 bucket name                                                                                                                        | `""`    |
| `truefoundry.storageConfiguration.awsRegion`        | AWS region                                                                                                                                | `""`    |
| `truefoundry.storageConfiguration.awsAssumeRoleArn` | AWS assume role ARN                                                                                                                       | `""`    |
| `truefoundry.s3proxy.enabled`                       | Flag to enable S3 Proxy                                                                                                                   | `false` |
| `truefoundry.sparkHistoryServer.enabled`            | Flag to enable Spark History Server                                                                                                       | `false` |
| `truefoundry.tfyWorkflowAdmin.enabled`              | Flag to enable Tfy Workflow Admin                                                                                                         | `false` |
| `truefoundry.gateway.enabled`                       | Flag to enable Gateway                                                                                                                    | `false` |
| `truefoundry.tolerations`                           | Tolerations for the truefoundry components                                                                                                | `[]`    |
| `truefoundry.affinity`                              | Affinity for the truefoundry components                                                                                                   | `{}`    |

### tfyLogs parameters

| Name                                  | Description                                                    | Value  |
| ------------------------------------- | -------------------------------------------------------------- | ------ |
| `tfyLogs.enabled`                     | Flag to enable Tfy Logs                                        | `true` |
| `tfyLogs.syncPolicy`                  | ArgoCD syncPolicy for the tfy-logs Application                 | `{}`   |
| `tfyLogs.valuesOverride`              | Config override from default config values                     | `{}`   |
| `tfyLogs.redactSensitiveLogs.enabled` | Enable Vector redact_sensitive_logs transform (default true).  | `true` |
| `tfyLogs.customConfig`                | Extra Vector customConfig merged into templates/tfy-logs.yaml. | `{}`   |
| `tfyLogs.affinity`                    | Affinity for tfyLogs statefulset pod                           | `{}`   |
| `tfyLogs.tolerations`                 | Tolerations for tfyLogs statefulset pod                        | `[]`   |

### istio parameters

| Name                                    | Description                                             | Value  |
| --------------------------------------- | ------------------------------------------------------- | ------ |
| `istio.enabled`                         | Flag to enable Istio                                    | `true` |
| `istio.enabled`                         | Flag to enable Istio Base                               | `true` |
| `istio.base.valuesOverride`             | Config override from default config values              | `{}`   |
| `istio.base.syncPolicy`                 | ArgoCD syncPolicy for the istio-base Application        | `{}`   |
| `istio.awsElbControllerChecker.enabled` | Flag to enable AWS ELB Controller Checker               | `true` |
| `istio.gateway.annotations`             | Annotations for Istio Gateway                           | `{}`   |
| `istio.gateway.enabled`                 | Flag to enable Istio Gateway                            | `true` |
| `istio.gateway.affinity`                | Affinity for the gateway pods                           | `{}`   |
| `istio.gateway.tolerations`             | Tolerations for the gateway pods                        | `[]`   |
| `istio.gateway.valuesOverride`          | Config override from default config values              | `{}`   |
| `istio.gateway.syncPolicy`              | ArgoCD syncPolicy for the tfy-istio-ingress Application | `{}`   |

### istio discovery parameters

| Name                             | Description                                           | Value                                   |
| -------------------------------- | ----------------------------------------------------- | --------------------------------------- |
| `istio.discovery.hub`            | Hub for the istio image                               | `tfy.jfrog.io/tfy-images/istio-release` |
| `istio.discovery.tolerations`    | Tolerations for Istio Discovery                       | `[]`                                    |
| `istio.discovery.affinity`       | Affinity for Istio Discovery                          | `{}`                                    |
| `istio.discovery.valuesOverride` | Config override from default config values            | `{}`                                    |
| `istio.discovery.syncPolicy`     | ArgoCD syncPolicy for the istio-discovery Application | `{}`                                    |

### istio tfyGateway parameters

| Name                                  | Description                                     | Value    |
| ------------------------------------- | ----------------------------------------------- | -------- |
| `istio.tfyGateway.httpsRedirect`      | Flag to enable HTTPS redirect for Istio Gateway | `true`   |
| `istio.tfyGateway.tls.enabled`        | Flag to enable TLS for Istio Gateway            | `false`  |
| `istio.tfyGateway.tls.mode`           | TLS mode for the Istio Gateway                  | `SIMPLE` |
| `istio.tfyGateway.tls.credentialName` | Credential name for the TLS certificate         | `""`     |
| `istio.tfyGateway.domains`            | Domains for the gateway pods                    | `[]`     |

### keda parameters

| Name                  | Description                                | Value  |
| --------------------- | ------------------------------------------ | ------ |
| `keda.enabled`        | Flag to enable Keda                        | `true` |
| `keda.syncPolicy`     | ArgoCD syncPolicy for the keda Application | `{}`   |
| `keda.tolerations`    | Tolerations for Keda                       | `[]`   |
| `keda.affinity`       | Affinity for Keda                          | `{}`   |
| `keda.valuesOverride` | Config override from default config values | `{}`   |

### sparkOperator parameters

| Name                           | Description                                          | Value   |
| ------------------------------ | ---------------------------------------------------- | ------- |
| `sparkOperator.enabled`        | Flag to enable Spark Operator                        | `false` |
| `sparkOperator.syncPolicy`     | ArgoCD syncPolicy for the spark-operator Application | `{}`    |
| `sparkOperator.tolerations`    | Tolerations for Spark Operator                       | `[]`    |
| `sparkOperator.affinity`       | Affinity for Spark Operator                          | `{}`    |
| `sparkOperator.valuesOverride` | Config override from default config values           | `{}`    |

### prometheus parameters

| Name                                     | Description                                                               | Value  |
| ---------------------------------------- | ------------------------------------------------------------------------- | ------ |
| `prometheus.enabled`                     | Flag to enable Prometheus                                                 | `true` |
| `prometheus.syncPolicy`                  | ArgoCD syncPolicy for the prometheus Application                          | `{}`   |
| `prometheus.additionalScrapeConfigs`     | Additional scrape configs for Prometheus                                  | `[]`   |
| `prometheus.alertmanager`                | Alertmanager configuration for Prometheus                                 | `{}`   |
| `prometheus.affinity`                    | Affinity for prometheus statefulset pod                                   | `{}`   |
| `prometheus.tolerations`                 | Tolerations for prometheus statefulset pod                                | `[]`   |
| `prometheus.valuesOverride`              | Config override from default config values                                | `{}`   |
| `prometheus.prometheusNodeExporter.port` | Port for prometheus-node-exporter service and container (default 9100)    | `9100` |
| `prometheus.config.enabled`              | Flag to enable prometheus config (requires prometheus.enabled to be true) | `true` |
| `prometheus.config.syncPolicy`           | ArgoCD syncPolicy for the tfy-prometheus-config Application               | `{}`   |
| `prometheus.config.valuesOverride`       | Config override from default config values                                | `{}`   |
| `prometheus.config.extraObjects`         | Extra objects for prometheus config                                       | `[]`   |

### grafana parameters

| Name                     | Description                                   | Value   |
| ------------------------ | --------------------------------------------- | ------- |
| `grafana.enabled`        | Flag to enable Grafana                        | `false` |
| `grafana.syncPolicy`     | ArgoCD syncPolicy for the grafana Application | `{}`    |
| `grafana.tolerations`    | Tolerations for Grafana                       | `[]`    |
| `grafana.affinity`       | Affinity for Grafana                          | `{}`    |
| `grafana.valuesOverride` | Config override from default config values    | `{}`    |

### tfyAgent parameters

| Name                          | Description                                     | Value  |
| ----------------------------- | ----------------------------------------------- | ------ |
| `tfyAgent.enabled`            | Flag to enable Tfy Agent                        | `true` |
| `tfyAgent.syncPolicy`         | ArgoCD syncPolicy for the tfy-agent Application | `{}`   |
| `tfyAgent.valuesOverride`     | Config override from default config values      | `{}`   |
| `tfyAgent.tolerations`        | Tolerations for the agent pods                  | `[]`   |
| `tfyAgent.affinity`           | Affinity for the agent pods                     | `{}`   |
| `tfyAgent.clusterToken`       | cluster token                                   | `""`   |
| `tfyAgent.clusterTokenSecret` | Secret name for cluster token                   | `""`   |

### elasti parameters

| Name                    | Description                                  | Value  |
| ----------------------- | -------------------------------------------- | ------ |
| `elasti.enabled`        | Flag to enable Elasti                        | `true` |
| `elasti.syncPolicy`     | ArgoCD syncPolicy for the elasti Application | `{}`   |
| `elasti.tolerations`    | Tolerations for Elasti                       | `[]`   |
| `elasti.affinity`       | Affinity for Elasti                          | `{}`   |
| `elasti.valuesOverride` | Config override from default config values   | `{}`   |

### jspolicy parameters

| Name                             | Description                                               | Value   |
| -------------------------------- | --------------------------------------------------------- | ------- |
| `jspolicy.enabled`               | Flag to enable jspolicy. No policy is applied by default  | `false` |
| `jspolicy.enabled`               | Flag to enable jspolicy                                   | `false` |
| `jspolicy.syncPolicy`            | ArgoCD syncPolicy for the jspolicy Application            | `{}`    |
| `jspolicy.valuesOverride`        | Config override from default config values                | `{}`    |
| `jspolicy.affinity`              | Affinity for jspolicy                                     | `{}`    |
| `jspolicy.tolerations`           | Tolerations for jspolicy                                  | `[]`    |
| `jspolicy.config.valuesOverride` | Config override from default config values                | `{}`    |
| `jspolicy.config.syncPolicy`     | ArgoCD syncPolicy for the tfy-jspolicy-config Application | `{}`    |

### tfy-workflow-propeller parameters

| Name                                                        | Description                                                  | Value   |
| ----------------------------------------------------------- | ------------------------------------------------------------ | ------- |
| `tfyWorkflowPropeller.enabled`                              | Flag to enable workflow-propeller.                           | `false` |
| `tfyWorkflowPropeller.syncPolicy`                           | ArgoCD syncPolicy for the tfy-workflow-propeller Application | `{}`    |
| `tfyWorkflowPropeller.valuesOverride`                       | Config override from default config values                   | `{}`    |
| `tfyWorkflowPropeller.flyteCore.flyteadmin`                 | Flyteadmin configuration for flyteCore                       | `{}`    |
| `tfyWorkflowPropeller.flyteCore.flytepropeller.affinity`    | Affinity to pin flytepropeller to critical nodes             | `{}`    |
| `tfyWorkflowPropeller.flyteCore.flytepropeller.tolerations` | Tolerations for flytepropeller to run on critical nodes      | `[]`    |
| `helm.resourcePolicy`                                       | Resource policy for the helm chart                           | `keep`  |
