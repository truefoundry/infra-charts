#!/usr/bin/env bash
# Render-checks for the gateway's tfy-otel-buffer subchart.
# Usage: from charts/truefoundry — ./ci/test-otel-buffer.sh
set -euo pipefail
export PATH="${HOME}/bin:${HOME}/.local/bin:/usr/local/bin:${PATH}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# CI rewrites tfy-llm-gateway to file://../tfy-llm-gateway before running this script
# (truefoundry-chart-checks.yaml) so local gateway/buffer templates are exercised.
if [[ ! -d charts ]] || ! ls charts/*.tgz >/dev/null 2>&1; then
  helm dependency build . >/dev/null
fi


fail=0
check() { # label, python script, files...
  local label=$1 script=$2; shift 2
  if python3 - "$@" <<<"$script"; then :; else echo "FAIL: $label"; fail=1; fi
}

BUF=(--set truefoundryMonitoring.enabled=true --set tags.llmGateway=true
     --set tfy-llm-gateway.enableOtelBuffer=true --set global.controlPlaneURL=https://cp.example.com)

NODUPS='
import sys, yaml, collections
docs = [d for d in yaml.safe_load_all(open(sys.argv[1])) if d]
seen = collections.Counter((d["kind"], d["metadata"].get("namespace"), d["metadata"]["name"]) for d in docs)
dups = [k for k, n in seen.items() if n > 1]
assert not dups, f"duplicate objects: {dups}"
names = {(d["kind"], d["metadata"]["name"]) for d in docs}
for kind, name in [tuple(x.split("/")) for x in sys.argv[2].split()]:
    assert (kind, name) in names, f"{kind}/{name} missing"
print(f"ok: {sys.argv[3]}")
'

# Gateway Deployment name, expected buffer name, release name, then the rendered file.
ENDPOINT='
import sys, yaml
gateway, buffer, release = sys.argv[1], sys.argv[2], sys.argv[3]
docs = [d for d in yaml.safe_load_all(open(sys.argv[4])) if d]
dep = next(d for d in docs if d["kind"] == "Deployment" and d["metadata"]["name"] == gateway)
env = {e["name"]: e.get("value") for c in dep["spec"]["template"]["spec"]["containers"] for e in c.get("env") or []}
url = env.get("TFY_OTEL_EXPORTER_OTLP_TRACES_ENDPOINT", "")
want = f"http://{buffer}.truefoundry.svc.cluster.local:4318/v1/traces"
assert url == want, f"{url!r} != {want!r}"
sts = next(d for d in docs if d["kind"] == "StatefulSet" and d["metadata"]["name"] == buffer)
assert sts["spec"]["serviceName"] == f"{buffer}-headless", sts["spec"]["serviceName"]
assert [c["metadata"]["name"] for c in sts["spec"]["volumeClaimTemplates"]] == ["data"]
cm = next(d for d in docs if d["kind"] == "ConfigMap" and d["metadata"]["name"] == f"{buffer}-config")
cfg = yaml.safe_load(cm["data"]["config.yaml"])
sink_uri = cfg["sinks"]["tfy_otel_traces"]["protocol"]["uri"]
want_sink = f"http://{release}-tfy-proxy:8080/api/otel/v1/traces"
assert sink_uri == want_sink, f"sink uri {sink_uri!r} != {want_sink!r}"
keepalive = cfg["sources"]["otel_in"]["http"]["keepalive"]
assert keepalive["max_connection_age_secs"] == 10
assert keepalive["max_connection_age_jitter_factor"] == 0.1
headers = cfg["sinks"]["tfy_otel_traces"]["protocol"]["request"]["headers"]
assert headers["Connection"] == "close"
print(f"ok: gateway exports to {want}; buffer sinks to {want_sink}")
'

# 1) release "tfy" with the log collector on: the log collector is tfy-vector and the buffer
#    tfy-otel-buffer, so nothing collides (the old gateway Vector was also tfy-vector)
helm template tfy . -n truefoundry "${BUF[@]}" >"$TMP/b1.yaml" 2>"$TMP/b1.err" \
  || { echo "FAIL: render release tfy"; grep -v coalesce "$TMP/b1.err" | head -5; fail=1; }
check "buffer names, release tfy" "$NODUPS" "$TMP/b1.yaml" \
  "DaemonSet/tfy-vector StatefulSet/tfy-otel-buffer ServiceAccount/tfy-otel-buffer Service/tfy-otel-buffer Service/tfy-otel-buffer-headless ConfigMap/tfy-otel-buffer-config" \
  "release tfy: log collector tfy-vector, buffer tfy-otel-buffer, no duplicates"
check "gateway exporter endpoint" "$ENDPOINT" tfy-tfy-llm-gateway tfy-otel-buffer tfy "$TMP/b1.yaml"

# 2) the gateway's exporter follows tfy-otel-buffer.fullnameOverride
helm template tfy . -n truefoundry "${BUF[@]}" --set tfy-llm-gateway.tfy-otel-buffer.fullnameOverride=tfy-llm-gateway-otel-buffer \
  >"$TMP/b2.yaml" 2>"$TMP/b2.err" || { echo "FAIL: render with buffer fullnameOverride"; grep -v coalesce "$TMP/b2.err" | head -5; fail=1; }
check "buffer fullnameOverride" "$NODUPS" "$TMP/b2.yaml" \
  "StatefulSet/tfy-llm-gateway-otel-buffer Service/tfy-llm-gateway-otel-buffer Service/tfy-llm-gateway-otel-buffer-headless" \
  "release tfy + tfy-otel-buffer.fullnameOverride: no duplicates"
check "gateway exporter endpoint (override)" "$ENDPOINT" tfy-tfy-llm-gateway tfy-llm-gateway-otel-buffer tfy "$TMP/b2.yaml"

# 3) buffer off: no buffer objects, and the gateway keeps its default exporter
helm template tfy . -n truefoundry --set truefoundryMonitoring.enabled=true --set tags.llmGateway=true \
  --set tfy-llm-gateway.enableOtelBuffer=false --set global.controlPlaneURL=https://cp.example.com \
  >"$TMP/b3.yaml" 2>"$TMP/b3.err" \
  || { echo "FAIL: render with the buffer off"; grep -v coalesce "$TMP/b3.err" | head -5; fail=1; }
check "buffer off" '
import sys, yaml
docs = [d for d in yaml.safe_load_all(open(sys.argv[1])) if d]
left = [f"{d['kind']}/{d['metadata']['name']}" for d in docs if "tfy-otel-buffer" in d["metadata"]["name"]]
assert not left, f"buffer objects rendered with enableOtelBuffer off: {left}"
dep = next(d for d in docs if d["kind"] == "Deployment" and d["metadata"]["name"] == "tfy-tfy-llm-gateway")
env = {e["name"]: e.get("value") for c in dep["spec"]["template"]["spec"]["containers"] for e in c.get("env") or []}
assert "tfy-otel-buffer" not in (env.get("TFY_OTEL_EXPORTER_OTLP_TRACES_ENDPOINT") or ""), env["TFY_OTEL_EXPORTER_OTLP_TRACES_ENDPOINT"]
print("ok: buffer off renders no buffer objects")
' "$TMP/b3.yaml"

# 4) a restarting replica keeps serving until kube-proxy drops it
#    (preStop sleep needs Kubernetes 1.30+, so older clusters render without the hook)
STS_SPEC='
import sys, yaml
want_hook = sys.argv[1] == "hook"
docs = [d for d in yaml.safe_load_all(open(sys.argv[2])) if d]
sts = next(d for d in docs if d["kind"] == "StatefulSet" and d["metadata"]["name"] == "tfy-otel-buffer")
pod = sts["spec"]["template"]["spec"]
spread = pod["topologySpreadConstraints"]
assert [(t["topologyKey"], t["whenUnsatisfiable"]) for t in spread] == [("kubernetes.io/hostname", "ScheduleAnyway")], spread
lifecycle = pod["containers"][0].get("lifecycle")
if want_hook:
    assert lifecycle == {"preStop": {"sleep": {"seconds": 15}}}, lifecycle
    assert pod["terminationGracePeriodSeconds"] > 15, pod["terminationGracePeriodSeconds"]
else:
    assert lifecycle is None, lifecycle
print("ok: soft spread, preStop hook " + ("on" if want_hook else "off"))
'
helm template tfy . -n truefoundry --kube-version v1.31.0 "${BUF[@]}" >"$TMP/b4.yaml" 2>"$TMP/b4.err" \
  || { echo "FAIL: render on kube 1.31"; grep -v coalesce "$TMP/b4.err" | head -5; fail=1; }
check "buffer preStop (kube 1.31)" "$STS_SPEC" hook "$TMP/b4.yaml"
helm template tfy . -n truefoundry --kube-version v1.29.0 "${BUF[@]}" >"$TMP/b5.yaml" 2>"$TMP/b5.err" \
  || { echo "FAIL: render on kube 1.29"; grep -v coalesce "$TMP/b5.err" | head -5; fail=1; }
check "buffer no preStop (kube 1.29)" "$STS_SPEC" nohook "$TMP/b5.yaml"

exit "$fail"
