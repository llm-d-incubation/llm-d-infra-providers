# Envoy AI Gateway

**Status: owners needed.**

[Envoy AI Gateway](https://aigateway.envoyproxy.io/) uses Envoy Gateway to handle request traffic from application clients to GenAI services and also serves as a Gateway API and Inference Gateway implementation.

The deployment guide for using Envoy AI Gateway as the llm-d inference gateway is
maintained in the llm-d repository and is intentionally not duplicated here:

* [docs/infrastructure/gateway/envoy-ai-gateway.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/envoy-ai-gateway.md)
* Shared Gateway API / Inference Extension CRD installation:
  [docs/infrastructure/gateway/install-crds.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/install-crds.md)

To adopt this gateway provider: add yourself to [OWNERS](OWNERS) and qualify the
setup against the gateway checks of the
[conformance suite](../../conformance/README.md) (see
[CONTRIBUTING.md](../../CONTRIBUTING.md)). Provider-specific tooling belongs in
this folder; the guide itself stays upstream.
