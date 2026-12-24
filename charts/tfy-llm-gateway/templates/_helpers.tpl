{{/*
Expand the name of the chart.
*/}}
{{/*
  Namespace
*/}}
{{- define "global.namespace" }}
{{- default .Release.Namespace .Values.global.namespaceOverride }}
{{- end }}

{{/*
  mTLS volume/volumeMount, mounting the cert issued by the parent chart's bootstrap job.
  Gated on global.mTLS.enabled (set from the umbrella chart; absent when this subchart is
  installed standalone, in which case these emit nothing). Mounts the external secret when
  global.mTLS.externalMtlsSecret is set, else the bootstrap-created secret.
*/}}
{{- define "tfy-llm-gateway.mtls.volume" -}}
{{- $tls := (.Values.global).mTLS | default dict -}}
{{- if $tls.enabled }}
- name: truefoundry-mtls
  secret:
    secretName: {{ $tls.externalMtlsSecret | default $tls.tlsSecretName | default "truefoundry-internal-tls" }}
    optional: true
{{- end }}
{{- end -}}
{{- define "tfy-llm-gateway.mtls.volumeMount" -}}
{{- $tls := (.Values.global).mTLS | default dict -}}
{{- if $tls.enabled }}
- name: truefoundry-mtls
  mountPath: /etc/tls/truefoundry
  readOnly: true
{{- end }}
{{- end -}}

{{/*
  Projected SA token for control-plane Kubernetes IdP dual-auth.
  Audience defaults to global.controlPlaneURL (must match IdP Allowed Audiences).
  Installation identity is not in this JWT — set global.gatewayInstallationName → GATEWAY_INSTALLATION_NAME.
*/}}
{{- define "tfy-llm-gateway.controlPlaneSaToken.audience" -}}
{{- $cfg := .Values.controlPlaneSaToken | default dict -}}
{{- $aud := $cfg.audience | default "" -}}
{{- if $aud -}}
{{- $aud -}}
{{- else -}}
{{- .Values.global.controlPlaneURL | default "" -}}
{{- end -}}
{{- end -}}

{{- define "tfy-llm-gateway.controlPlaneSaToken.enabled" -}}
{{- $cfg := .Values.controlPlaneSaToken | default dict -}}
{{- if and ($cfg.enabled | default false) (include "tfy-llm-gateway.controlPlaneSaToken.audience" .) -}}
true
{{- end -}}
{{- end -}}

{{- define "tfy-llm-gateway.controlPlaneSaToken.volume" -}}
{{- if eq (include "tfy-llm-gateway.controlPlaneSaToken.enabled" .) "true" }}
- name: tfy-control-plane-sa-token
  projected:
    sources:
      - serviceAccountToken:
          audience: {{ include "tfy-llm-gateway.controlPlaneSaToken.audience" . | quote }}
          expirationSeconds: 3600
          path: token
{{- end }}
{{- end -}}

{{- define "tfy-llm-gateway.controlPlaneSaToken.volumeMount" -}}
{{- if eq (include "tfy-llm-gateway.controlPlaneSaToken.enabled" .) "true" }}
{{- $cfg := .Values.controlPlaneSaToken | default dict -}}
- name: tfy-control-plane-sa-token
  mountPath: {{ $cfg.mountPath | default "/var/run/secrets/tfy" }}
  readOnly: true
{{- end }}
{{- end -}}


{{- define "tfy-llm-gateway.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
  Create a default fully qualified app name.
  We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
  If release name contains chart name it will be used as a full name.
  */}}
{{- define "tfy-llm-gateway.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
  Create chart name and version as used by the chart label.
  */}}
{{- define "tfy-llm-gateway.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
 Base labels
  */}}
{{- define "tfy-llm-gateway.labels" -}}
helm.sh/chart: {{ include "tfy-llm-gateway.chart" . }}
{{ include "tfy-llm-gateway.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/version: {{ .Values.image.tag | quote }}
{{- end }}

{{/*
  Common labels - merges global.labels with component-specific labels
  Priority: ResourceLabels > CommonLabels > GlobalLabels
    */}}
{{- define "tfy-llm-gateway.commonLabels" -}}
{{- $baseLabels := include "tfy-llm-gateway.labels" . | fromYaml }}
{{- $mergedLabels := mergeOverwrite $baseLabels (deepCopy .Values.global.labels) .Values.commonLabels }}
{{- toYaml $mergedLabels }}
{{- end }}

{{/*
  Service Labels - merges commonLabels with service-specific labels
  */}}
{{- define "tfy-llm-gateway.serviceLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $serviceLabels := mergeOverwrite (deepCopy .Values.global.serviceLabels) $commonLabels .Values.service.labels }}
{{- toYaml $serviceLabels }}
{{- end }}

{{/*
  Selector labels
  */}}
{{- define "tfy-llm-gateway.selectorLabels" -}}
app.kubernetes.io/name: {{ include "tfy-llm-gateway.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
  Pod labels
  */}}
{{- define "tfy-llm-gateway.podLabels" -}}
{{- $selectorLabels := include "tfy-llm-gateway.selectorLabels" . | fromYaml }}
{{- $podLabels := mergeOverwrite (deepCopy .Values.global.podLabels) .Values.podLabels $selectorLabels }}
{{- toYaml $podLabels }}
{{- end }}


{{/*
  Ingress labels
  */}}
{{- define "tfy-llm-gateway.ingressLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $ingressLabels := mergeOverwrite $commonLabels .Values.ingress.labels }}
{{- toYaml $ingressLabels }}
{{- end }}

{{/*
  Common annotations - merges global.annotations with component-specific annotations
  */}}
{{- define "tfy-llm-gateway.commonAnnotations" -}}
{{- with (mergeOverwrite (deepCopy .Values.global.annotations) .Values.commonAnnotations) }}
{{- toYaml . }}
{{- end }}
{{- end }}

{{/*
  Create the name of the service account to use
  */}}
{{- define "tfy-llm-gateway.serviceAccountName" -}}
{{- if .Values.serviceAccount.name -}}
{{- .Values.serviceAccount.name -}}
{{- else -}}
{{- .Values.global.serviceAccount.name -}}
{{- end }}
{{- end }}

{{/*
  VirtualService Labels
*/}}
{{- define "tfy-llm-gateway.virtualserviceLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $virtualServiceLabels := mergeOverwrite $commonLabels .Values.istio.virtualservice.labels }}
{{- toYaml $virtualServiceLabels }}
{{- end }}

{{/*
  VirtualService annotations
  */}}
{{- define "tfy-llm-gateway.virtualserviceAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $deploymentAnnotations := mergeOverwrite $commonAnnotations .Values.istio.virtualservice.annotations }}
{{- toYaml $deploymentAnnotations }}
{{- end }}

{{/*
  HTTPRoute Labels
*/}}
{{- define "tfy-llm-gateway.httpRouteLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $httpRouteLabels := mergeOverwrite $commonLabels .Values.httpRoute.labels }}
{{- toYaml $httpRouteLabels }}
{{- end }}

{{/*
  HTTPRoute annotations
  */}}
{{- define "tfy-llm-gateway.httpRouteAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $httpRouteAnnotations := mergeOverwrite $commonAnnotations .Values.httpRoute.annotations }}
{{- toYaml $httpRouteAnnotations }}
{{- end }}

{{/*
  Deployment Labels - merges commonLabels with deployment-specific labels
  */}}
{{- define "tfy-llm-gateway.deploymentLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $deploymentLabels := mergeOverwrite (deepCopy .Values.global.deploymentLabels) $commonLabels .Values.deploymentLabels }}
{{- toYaml $deploymentLabels }}
{{- end }}

{{/*
  Deployment annotations
  */}}
{{- define "tfy-llm-gateway.deploymentAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $deploymentAnnotations := mergeOverwrite (deepCopy .Values.global.deploymentAnnotations) $commonAnnotations .Values.deploymentAnnotations }}
{{- toYaml $deploymentAnnotations }}
{{- end }}

{{/*
  Service Account Labels - merges commonLabels with service account-specific labels
  */}}
{{- define "tfy-llm-gateway.serviceAccountLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $serviceAccountLabels := mergeOverwrite (deepCopy .Values.global.serviceAccount.labels) $commonLabels .Values.serviceAccount.labels }}
{{- toYaml $serviceAccountLabels }}
{{- end }}

{{/*
  Service Account Annotations - merges commonAnnotations with service account-specific annotations
  */}}
{{- define "tfy-llm-gateway.serviceAccountAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $serviceAccountAnnotations := mergeOverwrite (deepCopy .Values.global.serviceAccount.annotations) $commonAnnotations .Values.serviceAccount.annotations }}
{{- toYaml $serviceAccountAnnotations }}
{{- end }}

{{/*
  ServiceMonitor Labels - merges commonLabels with servicemonitor-specific labels
  */}}
{{- define "tfy-llm-gateway.serviceMonitorLabels" -}}
{{- $prometheusLabel := dict "release" "prometheus" }}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $serviceMonitorLabels := mergeOverwrite $commonLabels $prometheusLabel .Values.serviceMonitor.additionalLabels }}
{{- toYaml $serviceMonitorLabels }}
{{- end }}

{{/*
  ServiceMonitor Annotations - merges commonAnnotations with servicemonitor specific annotations
  */}}
{{- define "tfy-llm-gateway.serviceMonitorAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $serviceMonitorAnnotations := mergeOverwrite $commonAnnotations .Values.serviceMonitor.additionalAnnotations }}
{{- toYaml $serviceMonitorAnnotations }}
{{- end }}

{{/*
  Whether the TLS proxy (Caddy in tfy-proxy) is enabled
*/}}
{{- define "tfy-llm-gateway.proxy.tls.enabled" -}}
{{- if .Values.proxy.tls.enabled }}true{{- else -}}false{{- end -}}
{{- end -}}

{{/*
  ConfigMap name for the proxy Caddyfile
*/}}
{{- define "tfy-llm-gateway.proxy.configMapName" -}}
{{- if .Values.proxy.configMapName -}}
{{- .Values.proxy.configMapName -}}
{{- else -}}
{{- printf "%s-caddyfile" (include "tfy-llm-gateway.fullname" .) -}}
{{- end -}}
{{- end -}}

{{/*
  Fail fast if TLS proxy is misconfigured
*/}}
{{- define "tfy-llm-gateway.proxy.validate" -}}
{{- if .Values.proxy.tls.enabled }}
{{- if ((.Values.global).mTLS).enabled }}
{{- fail "proxy.tls.enabled and global.mTLS.enabled are mutually exclusive: the Caddy proxy terminates TLS and forwards plain HTTP to the gateway, but mTLS makes the gateway serve HTTPS itself. Enable only one." }}
{{- end }}
{{- if not .Values.proxy.tls.secretName }}
{{- fail "proxy.tls.enabled is true but proxy.tls.secretName is empty. Set proxy.tls.secretName to a Secret containing tls.crt and tls.key." }}
{{- end }}
{{- if eq (int .Values.proxy.containerPort) (int (include "tfy-llm-gateway.port" .)) }}
{{- fail (printf "proxy.containerPort must differ from the gateway port (%v); the gateway already listens on it." (include "tfy-llm-gateway.port" .)) }}
{{- end }}
{{- end }}
{{- end -}}

{{/*
  Container args, appended to the image ENTRYPOINT. The image declares the whole
  command as ENTRYPOINT and sets no CMD, so args extend it instead of replacing it
  and the command never has to be re-declared here. `--port=<n>` comes first so the
  server reads it before anything in `extraArgs` -- it takes the first match -- and the
  rest of `extraArgs` is passed through for any other flag the server grows.
*/}}
{{- define "tfy-llm-gateway.args" -}}
{{- $args := list (printf "--port=%s" (include "tfy-llm-gateway.port" .)) -}}
{{- range .Values.extraArgs -}}
{{- $args = append $args . -}}
{{- end -}}
{{- toYaml $args -}}
{{- end -}}

{{/*
  The port the gateway runs on, and the single source of truth for it. One value
  moves everything that has to agree: the --port argument, containerPort, the
  probes, the Caddy sidecar's loopback upstream, the Service and the route backends.
*/}}
{{- define "tfy-llm-gateway.port" -}}
{{- .Values.service.port | default 8787 -}}
{{- end -}}

{{/*
  Volume mounts for the proxy container:
  - caddyfile  (ConfigMap, read-only) -> /etc/caddy/Caddyfile (subPath)
  - tls-cert   (Secret,    read-only) -> /etc/caddy/tls
  - caddy-data (emptyDir)             -> /data
  - caddy-config (emptyDir)           -> /config
*/}}
{{- define "tfy-llm-gateway.proxy.volumeMounts" -}}
{{- if .Values.proxy.tls.enabled -}}
- name: caddyfile
  mountPath: /etc/caddy/Caddyfile
  subPath: Caddyfile
  readOnly: true
- name: tls-cert
  mountPath: /etc/caddy/tls
  readOnly: true
- name: caddy-data
  mountPath: /data
- name: caddy-config
  mountPath: /config
{{- end }}
{{- end -}}

{{/*
  Pod-level volumes backing the proxy mounts:
  - caddyfile    sourced from the Caddyfile ConfigMap
  - tls-cert     sourced from the user-supplied TLS Secret (tls.crt / tls.key)
  - caddy-data   ephemeral state directory
  - caddy-config ephemeral autosave directory
*/}}
{{- define "tfy-llm-gateway.proxy.volumes" -}}
{{- if .Values.proxy.tls.enabled -}}
- name: caddyfile
  configMap:
    name: {{ include "tfy-llm-gateway.proxy.configMapName" . }}
- name: tls-cert
  secret:
    secretName: {{ .Values.proxy.tls.secretName }}
    items:
      - key: tls.crt
        path: tls.crt
      - key: tls.key
        path: tls.key
- name: caddy-data
  emptyDir: {}
- name: caddy-config
  emptyDir: {}
{{- end }}
{{- end -}}

{{/*
  Validate Redis and OTEL buffer configuration.
*/}}
{{- define "tfy-llm-gateway.validate" -}}
{{- include "tfy-llm-gateway.bootstrap.validate" . -}}
{{- if and .Values.redis.enabled .Values.externalRedis.enabled -}}
{{- fail "redis.enabled and externalRedis.enabled cannot both be true" -}}
{{- end -}}
{{- if and .Values.enableOtelBuffer (eq (include "tfy-llm-gateway.otelBuffer.mtls" .) "true") (not ((.Values.global).mTLS).enabled) -}}
{{- fail "tfy-otel-buffer.mtls.enabled requires global.mTLS.enabled: the gateway presents the global.mTLS client certificate when exporting traces to tfy-otel-buffer" -}}
{{- end -}}
{{- end -}}

{{/*
  Must stay in sync with tfy-otel-buffer.mtls: with global.mTLS.enabled the gateway dials
  in-cluster peers over TLS regardless of the URL scheme, so the buffer always serves TLS then.
*/}}
{{- define "tfy-llm-gateway.otelBuffer.mtls" -}}
{{- if or (((index .Values "tfy-otel-buffer") | default dict).mtls | default dict).enabled ((.Values.global).mTLS).enabled }}true{{ else }}false{{ end -}}
{{- end -}}

{{/*
  Service / StatefulSet name of the tfy-otel-buffer subchart.
  Must stay in sync with tfy-otel-buffer.fullname (fixed default "tfy-otel-buffer", then fullnameOverride).
*/}}
{{- define "tfy-llm-gateway.otelBuffer.fullname" -}}
{{- default "tfy-otel-buffer" ((index .Values "tfy-otel-buffer") | default dict).fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
  Name the bundled Redis subchart gives its objects, mirroring common.names.fullname
  from the Bitnami chart so Secret references stay in sync with it.
*/}}
{{- define "tfy-llm-gateway.redis.fullname" -}}
{{- if .Values.redis.fullnameOverride -}}
{{- .Values.redis.fullnameOverride | toString | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default "redis" .Values.redis.nameOverride -}}
{{- $releaseName := regexReplaceAll "(-?[^a-z\\d\\-])+-?" (lower .Release.Name) "-" -}}
{{- if contains $name $releaseName -}}
{{- $releaseName | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" $releaseName $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
  Password for the bundled Redis, handed to the subchart through redis.auth.password.
  Bitnami's own generator aborts `helm upgrade` when the Secret does not exist yet,
  which it never does for a release that had authentication turned off, so the
  password is resolved here instead: reuse the one already in the Secret, otherwise
  generate one. Called with the Redis subchart context, which is what `tpl` passes
  when it renders auth.password. An operator-supplied global.redis.password takes
  precedence over this and is never reached.
*/}}
{{- define "tfy-llm-gateway.redis.generatedPassword" -}}
{{- $stored := (lookup "v1" "Secret" (include "common.names.namespace" .) (include "common.names.fullname" .)).data -}}
{{- if and $stored (index $stored "redis-password") -}}
{{- index $stored "redis-password" | b64dec -}}
{{- else -}}
{{- randAlphaNum 32 -}}
{{- end -}}
{{- end -}}

{{/*
  Redis environment for the gateway.
*/}}
{{- define "tfy-llm-gateway.redis.env" -}}
{{- $env := dict -}}
{{- if .Values.redis.enabled -}}
  {{- $_ := set $env "REDIS_HOST" (printf "%s-redis-master.%s.svc.cluster.local" .Release.Name (include "global.namespace" .)) -}}
  {{- if .Values.redis.auth.enabled -}}
    {{- $redisSecret := include "tfy-llm-gateway.redis.fullname" . -}}
    {{- $redisKey := "redis-password" -}}
    {{- if .Values.redis.auth.existingSecret -}}
      {{- $redisSecret = .Values.redis.auth.existingSecret -}}
      {{- if .Values.redis.auth.existingSecretPasswordKey -}}
        {{- $redisKey = .Values.redis.auth.existingSecretPasswordKey -}}
      {{- end -}}
    {{- end -}}
    {{- $_ := set $env "REDIS_PASSWORD" (printf "${k8s-secret/%s/%s}" $redisSecret $redisKey) -}}
  {{- end -}}
{{- else if .Values.externalRedis.enabled -}}
  {{- with .Values.externalRedis.host }}
    {{- $_ := set $env "REDIS_HOST" . -}}
  {{- end -}}
  {{- $_ := set $env "REDIS_PORT" .Values.externalRedis.port -}}
  {{- $_ := set $env "REDIS_DB" .Values.externalRedis.db -}}
  {{- with .Values.externalRedis.auth.username }}
    {{- $_ := set $env "REDIS_USERNAME" . -}}
  {{- end -}}
  {{- with .Values.externalRedis.auth.password }}
    {{- $_ := set $env "REDIS_PASSWORD" . -}}
  {{- end -}}
  {{- $_ := set $env "REDIS_TLS_ENABLED" .Values.externalRedis.tls.enabled -}}
  {{- if .Values.externalRedis.tls.enabled -}}
    {{- with .Values.externalRedis.tls.caCert }}
      {{- $_ := set $env "REDIS_TLS_CA_CERT" . -}}
    {{- end -}}
    {{- with .Values.externalRedis.tls.serverName }}
      {{- $_ := set $env "REDIS_TLS_SERVERNAME" . -}}
    {{- end -}}
    {{- with .Values.externalRedis.tls.cert }}
      {{- $_ := set $env "REDIS_TLS_CERT" . -}}
    {{- end -}}
    {{- with .Values.externalRedis.tls.key }}
      {{- $_ := set $env "REDIS_TLS_KEY" . -}}
    {{- end -}}
    {{- with .Values.externalRedis.tls.keyPassphrase }}
      {{- $_ := set $env "REDIS_TLS_KEY_PASSPHRASE" . -}}
    {{- end -}}
  {{- end -}}
  {{- $_ := set $env "REDIS_SENTINEL_ENABLED" .Values.externalRedis.sentinel.enabled -}}
  {{- if .Values.externalRedis.sentinel.enabled -}}
    {{- with .Values.externalRedis.sentinel.nodes }}
      {{- $_ := set $env "REDIS_SENTINEL_NODES" (join "," .) -}}
    {{- end -}}
    {{- with .Values.externalRedis.sentinel.masterName }}
      {{- $_ := set $env "REDIS_SENTINEL_MASTER_NAME" . -}}
    {{- end -}}
    {{- with .Values.externalRedis.sentinel.auth.username }}
      {{- $_ := set $env "REDIS_SENTINEL_USERNAME" . -}}
    {{- end -}}
    {{- with .Values.externalRedis.sentinel.auth.password }}
      {{- $_ := set $env "REDIS_SENTINEL_PASSWORD" . -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- toYaml $env -}}
{{- end -}}

{{/*
  Parse env from template
  */}}
{{- define "tfy-llm-gateway.parseEnv" -}}
{{ tpl (.Values.env | toYaml) . }}
{{- end }}

{{/*
  Create the env file
  */}}
{{- define "tfy-llm-gateway.env" }}
{{- include "tfy-llm-gateway.validate" . }}
{{- $env := include "tfy-llm-gateway.redis.env" . | fromYaml | default dict }}
{{- $explicitEnv := (include "tfy-llm-gateway.parseEnv" .) | fromYaml | default dict }}
{{- $env = mergeOverwrite $env $explicitEnv }}
{{- range $key, $val := $env }}
{{- if and $val (contains "${k8s-secret" ($val | toString)) }}
{{- if eq (regexSplit "/" $val -1 | len) 2 }}
- name: {{ $key }}
  valueFrom:
    secretKeyRef:
      name: {{ $.Values.envSecretName }}
      key: {{ index (regexSplit "/" $val -1) 1 | trimSuffix "}" }}
      optional: true
{{- else if eq (regexSplit "/" $val -1 | len) 3 }}
- name: {{ $key }}
  valueFrom:
    secretKeyRef:
      name: {{ index (regexSplit "/" $val -1) 1 }}
      key: {{ index (regexSplit "/" $val -1) 2 | trimSuffix "}" }}
      optional: true
{{- else }}
{{- fail "Invalid secret supplied" }}
{{- end }}
{{- else }}
- name: {{ $key }}
  value: {{ $val | quote }}
{{- end }}
{{- end }}
{{- if and .Values.enableOtelBuffer (not .Values.env.TFY_OTEL_EXPORTER_OTLP_TRACES_ENDPOINT) }}
- name: TFY_OTEL_EXPORTER_OTLP_TRACES_ENDPOINT
  value: {{ printf "%s://%s.%s.svc.cluster.local:4318/v1/traces" (ternary "https" "http" (include "tfy-llm-gateway.otelBuffer.mtls" . | eq "true")) (include "tfy-llm-gateway.otelBuffer.fullname" .) (include "global.namespace" .) | quote }}
{{- end }}
{{- if and .Values.global.multitenant.enabled (not (hasKey .Values.env "MULTITENANT")) }}
- name: MULTITENANT
  value: "true"
{{- end }}
{{- if not (hasKey .Values.env "GATEWAY_ID") }}
- name: GATEWAY_ID
  value: {{ .Values.gatewayId | quote }}
{{- end }}
{{- end }}

{{/*
Ingress Annotations
*/}}
{{- define "tfy-llm-gateway.ingressAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $ingressAnnotations := mergeOverwrite $commonAnnotations .Values.ingress.annotations }}
{{- toYaml $ingressAnnotations }}
{{- end }}

{{/*
  Service Annotations - merges commonAnnotations with service-specific annotations
  */}}
{{- define "tfy-llm-gateway.serviceAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $serviceAnnotations := mergeOverwrite (deepCopy .Values.global.serviceAnnotations) $commonAnnotations .Values.service.annotations }}
{{- toYaml $serviceAnnotations }}
{{- end }}

{{/*
  Pod Annotations - merges commonAnnotations with pod-specific annotations
  */}}
{{- define "tfy-llm-gateway.podAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $podAnnotations := mergeOverwrite (deepCopy .Values.global.podAnnotations) $commonAnnotations .Values.podAnnotations }}
{{- toYaml $podAnnotations }}
{{- end }}

{{/*
  PDB Annotations - merges commonAnnotations with pdb-specific annotations
*/}}
{{- define "tfy-llm-gateway.pdbAnnotations" -}}
{{- $commonAnnotations := include "tfy-llm-gateway.commonAnnotations" . | fromYaml }}
{{- $pdbAnnotations := mergeOverwrite $commonAnnotations .Values.podDisruptionBudget.annotations }}
{{- toYaml $pdbAnnotations }}
{{- end }}

{{/*
  PDB Labels - merges commonLabels with pdb-specific labels
*/}}
{{- define "tfy-llm-gateway.pdbLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- $pdbLabels := mergeOverwrite $commonLabels .Values.podDisruptionBudget.labels }}
{{- toYaml $pdbLabels }}
{{- end }}

{{- define "tfy-llm-gateway.defaultResources.small" }}
requests:
  cpu: 200m
  memory: 512Mi
  ephemeral-storage: 128Mi
limits:
  cpu: 400m
  memory: 1024Mi
  ephemeral-storage: 256Mi
{{- end }}

{{- define "tfy-llm-gateway.defaultResources.medium" }}
requests:
  cpu: 1000m
  memory: 2048Mi
  ephemeral-storage: 256Mi
limits:
  cpu: 2000m
  memory: 4096Mi
  ephemeral-storage: 512Mi
{{- end }}

{{- define "tfy-llm-gateway.defaultResources.large" }}
requests:
  cpu: 1000m
  memory: 2048Mi
  ephemeral-storage: 256Mi
limits:
  cpu: 2000m
  memory: 4096Mi
  ephemeral-storage: 512Mi
{{- end }}

{{- define "tfy-llm-gateway.ephemeralStorage.limit" }}
{{- $tier := .Values.global.resourceTier | default "medium" }}
{{- $ephemeralLimit := "512Mi" }}
{{- if eq $tier "small" }}
  {{- $ephemeralLimit = "256Mi" }}
{{- end }}
{{- if and .Values.resources .Values.resources.limits (index .Values.resources.limits "ephemeral-storage") }}
  {{- $ephemeralLimit = index .Values.resources.limits "ephemeral-storage" }}
{{- end }}
{{- $ephemeralLimit }}
{{- end }}

{{- define "tfy-llm-gateway.resources" }}
{{- $tier := .Values.global.resourceTier | default "medium" }}

{{- $defaultsYaml := "" }}
{{- if eq $tier "small" }}
  {{- $defaultsYaml = include "tfy-llm-gateway.defaultResources.small" . }}
{{- else if eq $tier "medium" }}
  {{- $defaultsYaml = include "tfy-llm-gateway.defaultResources.medium" . }}
{{- else if eq $tier "large" }}
  {{- $defaultsYaml = include "tfy-llm-gateway.defaultResources.large" . }}
{{- end }}

{{- $defaults := fromYaml $defaultsYaml | default dict }}
{{- $defaultsRequests := $defaults.requests | default dict }}
{{- $defaultsLimits := $defaults.limits | default dict }}
{{- $overrides := .Values.resources | default dict }}
{{- $overridesRequests := $overrides.requests | default dict }}
{{- $overridesLimits := $overrides.limits | default dict }}

{{- $requests := merge $overridesRequests $defaultsRequests }}
{{- $limits := merge $overridesLimits $defaultsLimits }}

{{- $merged := dict "requests" $requests "limits" $limits }}
{{ toYaml $merged }}
{{- end }}

{{- define "tfy-llm-gateway.replicas" }}
{{- $tier := .Values.global.resourceTier | default "medium" }}
{{- if .Values.replicaCount -}}
{{ .Values.replicaCount }}
{{- else if eq $tier "small" -}}
1
{{- else if eq $tier "medium" -}}
3
{{- else if eq $tier "large" -}}
10
{{- end }}
{{- end }}

{{/*
Affinity for tfy-llm-gateway deployment
*/}}
{{- define "tfy-llm-gateway.affinity" -}}
{{- if .Values.affinity -}}
{{- toYaml .Values.affinity }}
{{- else if .Values.global.affinity -}}
{{- toYaml .Values.global.affinity }}
{{- else -}}
{}
{{- end }}
{{- end }}

{{/*
Tolerations for tfy-llm-gateway deployment
*/}}
{{- define "tfy-llm-gateway.tolerations" -}}
{{- if .Values.tolerations -}}
{{- toYaml .Values.tolerations }}
{{- else if .Values.global.tolerations -}}
{{- toYaml .Values.global.tolerations }}
{{- else -}}
[]
{{- end }}
{{- end }}

{{/*
Node Selector for tfy-llm-gateway deployment
*/}}
{{- define "tfy-llm-gateway.nodeSelector" -}}
{{- $nodeSelector := mergeOverwrite (deepCopy .Values.global.nodeSelector) .Values.nodeSelector }}
{{- toYaml $nodeSelector }}
{{- end }}

{{- define "tfy-llm-gateway.imagePullSecrets" -}}
{{- if .Values.imagePullSecrets -}}
{{- toYaml .Values.imagePullSecrets }}
{{- else if .Values.global.imagePullSecrets -}}
{{- toYaml .Values.global.imagePullSecrets }}
{{- else if .Values.global.truefoundryImagePullConfigJSON -}}
- name: truefoundry-image-pull-secret
{{- else -}}
[]
{{- end }}
{{- end }}

{{/*
  Custom CA validation
*/}}
{{- define "tfy-llm-gateway.customCA.validate" -}}
{{- if and .Values.global.customCA.enabled (not .Values.global.customCA.certificate) (not .Values.global.customCA.existingConfigMap.name) -}}
{{- fail "global.customCA.enabled is true but neither global.customCA.certificate nor global.customCA.existingConfigMap.name is set. Provide one of them." -}}
{{- end -}}
{{- end -}}

{{/*
  Whether to use direct mount (true) or initContainer merge (false)
*/}}
{{- define "tfy-llm-gateway.customCA.useDirectMount" -}}
{{- if and .Values.global.customCA.existingConfigMap.name .Values.global.customCA.existingConfigMap.overrideCAList -}}
true
{{- else -}}
false
{{- end -}}
{{- end -}}

{{/*
  Custom CA ConfigMap name
*/}}
{{- define "tfy-llm-gateway.customCA.configMapName" -}}
{{- include "tfy-llm-gateway.customCA.validate" . -}}
{{- if .Values.global.customCA.existingConfigMap.name -}}
{{- .Values.global.customCA.existingConfigMap.name -}}
{{- else -}}
tfy-llm-gateway-custom-ca
{{- end -}}
{{- end -}}

{{/* Merged pod securityContext, local-over-global; "" when disabled. */}}
{{- define "tfy-llm-gateway.podSecurityContext" -}}
{{- $l := .local | default dict -}}{{- $g := .global | default dict -}}
{{- if ternary $l.enabled $g.enabled (hasKey $l "enabled") -}}
{{- toYaml (mergeOverwrite (deepCopy (omit $g "enabled")) (omit $l "enabled")) -}}
{{- end -}}
{{- end -}}

{{/* Merged container securityContext, local-over-global; "" when disabled. */}}
{{- define "tfy-llm-gateway.containerSecurityContext" -}}
{{- $l := .local | default dict -}}{{- $g := .global | default dict -}}
{{- if ternary $l.enabled $g.enabled (hasKey $l "enabled") -}}
{{- toYaml (mergeOverwrite (deepCopy (omit $g "enabled")) (omit $l "enabled")) -}}
{{- end -}}
{{- end -}}

{{/*
  Custom CA initContainer (only when not using direct mount)
*/}}
{{- define "tfy-llm-gateway.customCA.initContainer" -}}
{{- if .Values.global.customCA.enabled }}
{{- if eq (include "tfy-llm-gateway.customCA.useDirectMount" .) "false" }}
- name: configure-custom-ca
  image: "{{ .Values.global.customCA.image.registry | default .Values.global.image.registry }}/{{ .Values.global.customCA.image.repository }}:{{ .Values.global.customCA.image.tag }}"
  {{- with (include "tfy-llm-gateway.containerSecurityContext" (dict "local" .Values.global.customCA.securityContext "global" .Values.global.containerSecurityContext)) }}
  securityContext:
    {{- . | nindent 4 }}
  {{- end }}
  command: ["sh", "-c"]
  args:
    - |
      set -e
      cat /etc/ssl/certs/ca-certificates.crt /custom-ca/ca-certificates.crt > /ssl-certs/ca-certificates.crt
  {{- with .Values.global.customCA.env }}
  env:
    {{- range $key, $val := . }}
    - name: {{ $key }}
      value: {{ $val | quote }}
    {{- end }}
  {{- end }}
  volumeMounts:
    - name: custom-ca
      mountPath: /custom-ca
      readOnly: true
    - name: ssl-certs
      mountPath: /ssl-certs
{{- end }}
{{- end }}
{{- end -}}

{{/*
  Custom CA volumes
  - Direct mount: just the ConfigMap
  - InitContainer merge: ConfigMap + emptyDir
*/}}
{{- define "tfy-llm-gateway.customCA.volumes" -}}
{{- if .Values.global.customCA.enabled }}
{{- if eq (include "tfy-llm-gateway.customCA.useDirectMount" .) "true" }}
- name: custom-ca
  configMap:
    name: {{ include "tfy-llm-gateway.customCA.configMapName" . }}
{{- else }}
- name: custom-ca
  configMap:
    name: {{ include "tfy-llm-gateway.customCA.configMapName" . }}
- name: ssl-certs
  emptyDir:
    sizeLimit: {{ .Values.global.customCA.emptyDir.sslCerts.sizeLimit | default "10Mi" }}
{{- end }}
{{- end }}
{{- end -}}

{{/*
  Custom CA volume mounts for app containers
  - Direct mount: ConfigMap mounted at /etc/ssl/certs
  - InitContainer merge: emptyDir mounted at /etc/ssl/certs
*/}}
{{- define "tfy-llm-gateway.customCA.volumeMounts" -}}
{{- if .Values.global.customCA.enabled }}
{{- if eq (include "tfy-llm-gateway.customCA.useDirectMount" .) "true" }}
- name: custom-ca
  mountPath: /etc/ssl/certs
  readOnly: true
{{- else }}
- name: ssl-certs
  mountPath: /etc/ssl/certs
  readOnly: true
{{- end }}
{{- end }}
{{- end -}}

{{/*
  NetworkPolicy resource name (max 63 chars).
  Usage: include "tfy-llm-gateway.networkPolicyName" (dict "context" . "suffix" "egress")
*/}}
{{- define "tfy-llm-gateway.networkPolicyName" -}}
{{- printf "%s-np-%s" (include "tfy-llm-gateway.fullname" .context) .suffix | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
  NetworkPolicy labels
*/}}
{{- define "tfy-llm-gateway.networkPolicyLabels" -}}
{{- $commonLabels := include "tfy-llm-gateway.commonLabels" . | fromYaml }}
{{- toYaml (mergeOverwrite $commonLabels .Values.networkPolicy.labels) }}
{{- end -}}

{{/*
  NetworkPolicy annotations
*/}}
{{- define "tfy-llm-gateway.networkPolicyAnnotations" -}}
{{- with (mergeOverwrite (deepCopy .Values.global.annotations) .Values.networkPolicy.annotations) }}
{{- toYaml . }}
{{- end }}
{{- end -}}
