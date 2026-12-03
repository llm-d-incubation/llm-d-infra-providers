#!/usr/bin/env bash
# conformance-check
# id: microtest.nixl.gke-dra
# description: Pod-to-pod NIXL (UCX) VRAM-to-VRAM transfer over RDMA completes with consistency checks
# dimensions: infra_provider=gke accelerator=gpu rdma=roce dra=gpu-nic
# type: microtest
#
# Validates the exact data path llm-d prefill/decode disaggregation uses:
# NIXL over UCX pulling GPU memory between two pods on distinct nodes, with
# DRA-allocated RDMA NICs. Requires a nixlbench container image:
#
#   LLMD_NIXLBENCH_IMAGE       (required) image containing nixlbench; build via
#                              benchmark/nixlbench/contrib/build.sh in
#                              github.com/ai-dynamo/nixl
#   LLMD_NIXL_NAMESPACE        namespace for test pods (default llmd-conformance)
#   LLMD_NIXL_MIN_BW_GBPS      optional bandwidth floor; unset = report only
#   LLMD_NIXL_TIMEOUT_SECONDS  timeout (default 900)
set -euo pipefail
. "$LLMD_CONFORMANCE_ROOT/lib/common.sh"

require_cmd kubectl
IMAGE="${LLMD_NIXLBENCH_IMAGE:-}"
[ -n "$IMAGE" ] || skip "set LLMD_NIXLBENCH_IMAGE to a nixlbench image (no official image is published; build with ai-dynamo/nixl benchmark/nixlbench/contrib/build.sh)"

NS="${LLMD_NIXL_NAMESPACE:-llmd-conformance}"
TIMEOUT="${LLMD_NIXL_TIMEOUT_SECONDS:-900}"
MIN_BW="${LLMD_NIXL_MIN_BW_GBPS:-}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE="$LLMD_CONFORMANCE_ROOT/microtests/common/gke-rdma-template.yaml"

gpu_nodes="$(k get nodes -l cloud.google.com/gke-accelerator --no-headers 2>/dev/null | wc -l | tr -d ' ')"
[ "$gpu_nodes" -ge 2 ] || skip "needs >= 2 accelerator nodes, found $gpu_nodes"

rendered="$(mktemp)"
sed "s|REPLACE_NIXLBENCH_IMAGE|$IMAGE|g" "$DIR/nixlbench-gke-dra.yaml" > "$rendered"

cleanup() {
  k delete -f "$rendered" -n "$NS" --ignore-not-found >/dev/null 2>&1 || true
  k delete -f "$DIR/etcd.yaml" -n "$NS" --ignore-not-found >/dev/null 2>&1 || true
  k delete -f "$TEMPLATE" -n "$NS" --ignore-not-found >/dev/null 2>&1 || true
  rm -f "$rendered"
}
trap cleanup EXIT

k create namespace "$NS" --dry-run=client -o yaml | k apply -f - >/dev/null
k apply -f "$TEMPLATE" -n "$NS" >/dev/null
k apply -f "$DIR/etcd.yaml" -n "$NS" >/dev/null
k wait --for=condition=Ready pod/llmd-nixl-etcd -n "$NS" --timeout=120s >/dev/null \
  || fail "etcd coordination pod did not become Ready"

k apply -f "$rendered" -n "$NS" >/dev/null
echo "created 2 nixlbench pods (image $IMAGE); both ranks coordinate via etcd"

deadline=$(( $(date +%s) + TIMEOUT ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  p1="$(k get pod llmd-nixlbench-1 -n "$NS" -o jsonpath='{.status.phase}' 2>/dev/null || true)"
  p2="$(k get pod llmd-nixlbench-2 -n "$NS" -o jsonpath='{.status.phase}' 2>/dev/null || true)"
  case "$p1/$p2" in
    Succeeded/Succeeded) break ;;
    Failed/*|*/Failed) break ;;
  esac
  sleep 10
done

for pod in llmd-nixlbench-1 llmd-nixlbench-2; do
  phase="$(k get pod "$pod" -n "$NS" -o jsonpath='{.status.phase}' 2>/dev/null || true)"
  if [ "$phase" != "Succeeded" ]; then
    echo "--- logs $pod (phase ${phase:-Pending}) ---"
    k logs "$pod" -n "$NS" --tail=40 2>/dev/null || true
    fail "nixlbench pod $pod ended in phase '${phase:-Pending}' (UCX transport failure or claims not allocating; retry with UCX_PROTO_INFO=y for transport diagnostics)"
  fi
done

# Only the initiator master rank (rank 0; etcd assigns ranks in registration
# order, so either pod may hold it - see ai-dynamo/nixl
# benchmark/nixlbench/src/worker/worker.cpp:158-167 and src/main.cpp:222-226)
# prints the result table, so collect the logs of both pods.
logs=""
for pod in llmd-nixlbench-1 llmd-nixlbench-2; do
  pod_logs="$(k logs "$pod" -n "$NS" 2>/dev/null || true)"
  echo "--- logs $pod (last 25 lines) ---"
  printf '%s\n' "$pod_logs" | tail -n 25
  logs="$(printf '%s\n%s\n' "$logs" "$pod_logs")"
done

# Extract the peak bandwidth from nixlbench's result table. Format defined in
# ai-dynamo/nixl benchmark/nixlbench/src/utils/utils.cpp: printStatsHeader()
# (lines 1782-1817) emits one header row of setw-padded column titles
#   Block Size (B)  Batch Size  B/W (GB/Sec)  [Aggregate B/W (GB/Sec)
#   Network Util (%)]  Avg Lat. (us)  Avg Prep (us) ...
# followed by a '-' separator; printStats() (lines 1875-1906) emits one data
# row per block size with the same column order: integer block size, integer
# batch size, bandwidth as fixed 6-decimal GB/s, then latencies in us.
# Column titles contain spaces, so the header is split on runs of >= 2 spaces
# to locate the first column whose title contains "GB/s" (case-insensitive);
# that index is then applied to whitespace-split data rows. Only rows whose
# first two fields are integers and whose bandwidth field is a decimal number
# are considered, so IP addresses, timestamps and latency figures elsewhere in
# the log cannot satisfy the floor.
peak="$(printf '%s\n' "$logs" | awk '
  bw_col == 0 && tolower($0) ~ /gb\/s/ {
    line = $0
    sub(/^[[:space:]]+/, "", line)
    sub(/[[:space:]]+$/, "", line)
    n = split(line, cols, /  +/)
    for (i = 1; i <= n; i++) {
      if (tolower(cols[i]) ~ /gb\/s/) { bw_col = i; break }
    }
    next
  }
  bw_col > 0 && NF >= bw_col && $1 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/ \
    && $bw_col ~ /^[0-9]+\.[0-9]+$/ {
    if (!found || $bw_col + 0 > peak + 0) { peak = $bw_col; found = 1 }
  }
  END { if (found) print peak }
' || true)"

if [ -n "$MIN_BW" ]; then
  printf '%s\n' "$MIN_BW" | grep -qE '^[0-9]+(\.[0-9]+)?$' \
    || fail "LLMD_NIXL_MIN_BW_GBPS='$MIN_BW' is not a non-negative decimal number"
  [ -n "$peak" ] \
    || fail "LLMD_NIXL_MIN_BW_GBPS=$MIN_BW is set but no 'B/W (GB/Sec)' value was parsed from the nixlbench result table (header 'Block Size (B)  Batch Size  B/W (GB/Sec) ...'); cannot verify the bandwidth floor"
  awk -v p="$peak" -v m="$MIN_BW" 'BEGIN { exit !(p + 0 >= m + 0) }' \
    || fail "peak B/W ${peak} GB/s < floor ${MIN_BW} GB/s"
fi
pass "both nixlbench ranks completed with consistency checks enabled; peak B/W: ${peak:-not parsed} GB/s"
