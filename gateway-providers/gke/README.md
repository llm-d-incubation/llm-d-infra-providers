# GKE Gateway

**Status: owners needed.**

The [GKE Gateway controller](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/gateway-api) is GKE's implementation of the Gateway API; it provisions Google Cloud Load Balancers for Pods in GKE clusters.

The deployment guide for using GKE Gateway as the llm-d inference gateway is
maintained in the llm-d repository and is intentionally not duplicated here:

* [docs/infrastructure/gateway/gke.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/gke.md)
* Shared Gateway API / Inference Extension CRD installation:
  [docs/infrastructure/gateway/install-crds.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/install-crds.md)

To adopt this gateway provider: add yourself to [OWNERS](OWNERS) and qualify the
setup against the gateway checks of the
[conformance suite](../../conformance/README.md) (see
[CONTRIBUTING.md](../../CONTRIBUTING.md)). Provider-specific tooling belongs in
this folder; the guide itself stays upstream.
