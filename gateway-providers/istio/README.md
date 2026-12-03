# Istio

**Status: owners needed.**

[Istio](https://istio.io/) is an open source service mesh and gateway implementation that provides a fully compliant implementation of the Kubernetes Gateway API for cluster ingress traffic control.

The deployment guide for using Istio as the llm-d inference gateway is
maintained in the llm-d repository and is intentionally not duplicated here:

* [docs/infrastructure/gateway/istio.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/istio.md)
* Shared Gateway API / Inference Extension CRD installation:
  [docs/infrastructure/gateway/install-crds.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/install-crds.md)

To adopt this gateway provider: add yourself to [OWNERS](OWNERS) and qualify the
setup against the gateway checks of the
[conformance suite](../../conformance/README.md) (see
[CONTRIBUTING.md](../../CONTRIBUTING.md)). Provider-specific tooling belongs in
this folder; the guide itself stays upstream.
