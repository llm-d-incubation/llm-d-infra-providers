# Cloud providers

One sub-folder per Kubernetes infrastructure provider. Each sub-folder is owned
by its `OWNERS` (see [GOVERNANCE.md](../GOVERNANCE.md)) and contains the
provisioning methods (docs, scripts, AI skills) that prepare a cluster for
llm-d, qualified against the [conformance suite](../conformance/README.md).

| Provider | Status |
|---|---|
| [gke](gke/) | pilot provider: docs, scripts, AI skill, conformance profiles; external Terraform and AI-skill links ([accelerated-platforms](https://github.com/GoogleCloudPlatform/accelerated-platforms)) |
| [aks](aks/) | pointer to the upstream llm-d guide; owners needed |
| [digitalocean](digitalocean/) | pointer to the upstream llm-d guide; owners needed |
| [minikube](minikube/) | pointer to the upstream llm-d guide; owners needed |
| [openshift](openshift/) | pointer to the upstream llm-d guide; owners needed |
| [openshift-aws](openshift-aws/) | pointer to the upstream llm-d guide; owners needed |

Provisioning guides are maintained upstream in
[`llm-d/docs/infrastructure/providers`](https://github.com/llm-d/llm-d/tree/main/docs/infrastructure/providers)
and are not copied here; each provider folder links to its guide.

To add a provider (EKS, OKE, bare-metal, ...), see
[CONTRIBUTING.md](../CONTRIBUTING.md).
