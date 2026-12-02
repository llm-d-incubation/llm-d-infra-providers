# Gateway providers

One sub-folder per Gateway API implementation that llm-d can use as its
inference gateway. Each sub-folder is owned by its `OWNERS` (see
[GOVERNANCE.md](../GOVERNANCE.md)) and holds provider-specific tooling that is
qualified against the gateway checks of the
[conformance suite](../conformance/README.md).

The deployment guides themselves are maintained in the llm-d repository under
[docs/infrastructure/gateway](https://github.com/llm-d/llm-d/tree/main/docs/infrastructure/gateway) (rationale for a Gateway, supported
providers, shared [CRD installation](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/install-crds.md)). The
sub-folders here carry pointers, not copies, so that the guides have a single
source of truth.

| Provider | Status | Upstream guide |
|---|---|---|
| [gke](gke/) | owners needed | [gateway/gke.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/gke.md) |
| [istio](istio/) | owners needed | [gateway/istio.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/istio.md) |
| [agentgateway](agentgateway/) | owners needed | [gateway/agentgateway.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/agentgateway.md) |
| [envoy-ai-gateway](envoy-ai-gateway/) | owners needed | [gateway/envoy-ai-gateway.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/envoy-ai-gateway.md) |

llm-d requires a
[Gateway implementation that supports the Gateway API Inference Extension](https://gateway-api-inference-extension.sigs.k8s.io/implementations/gateways/).
For implementations not listed above, follow the vendor's installation
instructions and ensure the Gateway API and Inference Extension CRDs are
installed. To add a provider sub-folder, see [CONTRIBUTING.md](../CONTRIBUTING.md).
