#!/usr/bin/env bash
# conformance-check
# id: gke.gib-installer
# description: gIB / NCCL RDMA installer DaemonSet is running on all GPU nodes
# dimensions: infra_provider=gke rdma=roce dra=none
set -euo pipefail
. "$LLMD_CONFORMANCE_ROOT/lib/common.sh"

require_cmd kubectl

# The installer DaemonSet from GoogleCloudPlatform/container-engine-accelerators
# (gpudirect-rdma/nccl-rdma-installer.yaml) places the gIB tree in
# /home/kubernetes/bin/gib and the gIB NCCL plugin libraries in the host NVIDIA
# lib64 directory on each node. Scoped to dra=none (Path B, multi-networking):
# the wide-ep GKE overlay mounts that directory, so the node-level install is a
# workload requirement there. Path A (dra=gpu-nic) does not install it: the
# pd-disaggregation overlay does not use gIB, and the Path A NCCL micro-test
# uses the gIB tree inside the diagnostic image.
row="$(k get daemonsets -A --no-headers 2>/dev/null | grep -i 'rdma' | head -n 1 || true)"
[ -n "$row" ] || fail "no RDMA installer DaemonSet found (apply gpudirect-rdma/nccl-rdma-installer.yaml)"

ns="$(echo "$row" | awk '{print $1}')"
name="$(echo "$row" | awk '{print $2}')"
desired="$(echo "$row" | awk '{print $3}')"
ready="$(echo "$row" | awk '{print $5}')"
# desired=0 means the DaemonSet's node selector matched no node (wrong
# accelerator label, or GPU pool not yet up): nothing was installed anywhere.
[ "${desired:-0}" -gt 0 ] 2>/dev/null \
  || fail "DaemonSet $ns/$name schedules onto 0 nodes (node selector matches no GPU node; nothing installed)"
[ "$desired" = "$ready" ] || fail "DaemonSet $ns/$name: $ready of $desired pods ready"

# Floors from requirements.yaml (gke.gib-installer, per the llm-d GKE guide).
# The nccl-plugin-gib installer image tag is the observable proxy for the gIB
# version on the node (gIB 1.10 shipped as image tag v1.1.0, see installer_ref).
min_gib="$(req gke.gib-installer min_gib)"
min_tag="$(req gke.gib-installer min_installer_image_tag)"
min_nccl="$(req gke.gib-installer min_nccl)"
vllm_from="$(req gke.gib-installer vllm_from)"
installer_ref="$(req gke.gib-installer installer_ref)"
img="$(k get daemonset -n "$ns" "$name" \
  -o jsonpath='{range .spec.template.spec.initContainers[*]}{.image}{" "}{end}{range .spec.template.spec.containers[*]}{.image}{" "}{end}' 2>/dev/null || true)"
echo "installer images: $img"

# Take the version from the nccl-plugin-gib image only (not the pause image),
# ignoring any @sha256 digest suffix. A tag without a dotted version (e.g. a
# digest-only reference) cannot be compared and is reported, not failed.
tag="$(echo "$img" | tr ' ' '\n' | grep 'nccl-plugin-gib' | head -n 1 \
  | sed -e 's/@.*//' -e 's/^.*://' -e 's/^v//' | grep -E '^[0-9]+(\.[0-9]+)+' || true)"
if [ -z "$tag" ]; then
  echo "warn: could not parse a version tag from the nccl-plugin-gib image; cannot verify gIB >= ${min_gib} (image tag >= v${min_tag})"
elif ! semver_ge "$tag" "$min_tag"; then
  fail "installer image tag v${tag} < v${min_tag}: gIB ${min_gib}+ (NCCL ${min_nccl}) is required by vLLM ${vllm_from}+; use at least the installer from ${installer_ref}"
fi
pass "DaemonSet $ns/$name ready on $desired node(s), installer image tag v${tag:-unknown} (floor v${min_tag} = gIB ${min_gib}, NCCL ${min_nccl})"
