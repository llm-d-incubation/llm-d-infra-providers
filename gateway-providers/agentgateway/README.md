# Agentgateway

**Status: owners needed.**

[Agentgateway](https://agentgateway.dev/) is a Rust-based AI gateway for LLM, MCP, and A2A workloads that also serves as a Gateway API and Inference Gateway implementation.

The deployment guide for using Agentgateway as the llm-d inference gateway is
maintained in the llm-d repository and is intentionally not duplicated here:

* [docs/infrastructure/gateway/agentgateway.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/agentgateway.md)
* Shared Gateway API / Inference Extension CRD installation:
  [docs/infrastructure/gateway/install-crds.md](https://github.com/llm-d/llm-d/blob/main/docs/infrastructure/gateway/install-crds.md)

To adopt this gateway provider: add yourself to [OWNERS](OWNERS) and qualify the
setup against the gateway checks of the
[conformance suite](../../conformance/README.md) (see
[CONTRIBUTING.md](../../CONTRIBUTING.md)). Provider-specific tooling belongs in
this folder; the guide itself stays upstream.
