# AIRX Model Gate threat model

## Assets

- Upstream LLM credits and credentials.
- Local gateway token.
- Availability of development and research workflows.
- Policy configuration and aggregate usage state.

## Threats and controls

| Threat | Control |
|---|---|
| Credential committed to Git | `.env` ignored; only placeholders in examples; pre-commit secret check |
| Credential leaked in logs | redact authorization headers; never log request bodies or response bodies |
| Public use of LLM credits | bind only to loopback; do not publish gateway port; require local gateway token |
| Client bypasses policy with a raw model ID | aliases only; deny unknown models before upstream request |
| Accidental paid use via free workflow | `free_only` mode and exact free-model allowlist |
| Unbounded paid spend | per-route and aggregate daily/monthly ceilings; deny before upstream call |
| Infinite retry/cost loop | bounded retry policy; no retry after budget denial; no key rotation for quota evasion |
| Upstream outage or model throttling | exact model fallbacks within the same policy class; explicit error classification |
| Secret in diagnostic command output | runbook uses presence checks and redacted values only |

## Non-goals for v0.1

- public endpoint, internet-facing reverse proxy, or multi-tenant service;
- automatic credential creation, rotation, or quota circumvention;
- storage of prompts, responses, source code, or tool output;
- production trading signal execution.
