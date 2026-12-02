# AI skills for GKE provisioning

## create-gke-infra-llm-d

Interactive agent skill that provisions or prepares GKE infrastructure for
llm-d (cluster, GPU node pools, RDMA networking on either the DRA/DRANET or the
multi-networking/gIB path, Gateway API prerequisites), with IAM preflight,
announce-before-create guardrails, and a validation checklist.

Source of truth:
[llm-d-skills/skills/create-gke-infra-llm-d](https://github.com/llm-d-incubation/llm-d-skills/tree/main/skills/create-gke-infra-llm-d)
(entry point `SKILL.md`, step-by-step references under `references/`). The
skill is not copied into this repository; its hand-off targets (`deploy-llm-d`,
`llm-d-autoconfig`) live in the same repository.

The skill is anchored in the same sources of truth as the provisioning scripts
in [../scripts/](../scripts/) and is validated with the
[conformance suite](../../../conformance/README.md).
