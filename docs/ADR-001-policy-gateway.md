# ADR-001 — AIRX Model Gate policy gateway

**Status:** Accepted for devlab01 pilot

## Context

OpenCode and other LLM clients need one stable OpenAI-compatible endpoint while OpenRouter credentials, cost policy, model allowlists, and failure handling remain centrally controlled. The upstream proxy provides a compact OpenAI-compatible forwarding base, but it does not itself implement the required spend controls or policy aliases.

## Decision

AIRX Model Gate will evolve from the forked upstream proxy with an explicit policy layer.

- Bind only to `127.0.0.1:8787` on devlab01.
- Keep all upstream credentials in a local untracked environment file or injected service environment.
- Accept only a local gateway token from clients.
- Expose only AIRX aliases from `/v1/models`.
- Resolve aliases to exact allowlisted upstream model IDs.
- Deny unknown model IDs before an upstream request.
- Enforce `free_only` routes: a paid model cannot be invoked through a free route.
- Enforce `paid_capped` routes with local daily and monthly policy ceilings.
- Never silently escalate a free request to a paid model.
- Do not automatically rotate through credentials to defeat a provider or platform limit.
- Store only sanitized, aggregate operational telemetry.

## Consequences

Clients are simpler and no longer need direct upstream credentials. The gateway becomes a security and cost-control boundary and therefore needs tests, a rollback runbook, and a controlled deployment process. The initial pilot supports OpenRouter only; multi-provider routing, RBAC, distributed billing, and public ingress are out of scope.

## Rollback

Stop the local service and restore the previous client configuration. No credential deletion or data destruction is part of rollback.
