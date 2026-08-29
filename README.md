# AIRX Model Gate

AIRX Model Gate is an internal, localhost-only OpenAI-compatible policy gateway for approved LLM clients. It is based on the upstream OpenRouter proxy and is being evolved for controlled use on devlab01 before any wider VM rollout.

## Objective

- keep OpenRouter credentials outside client configuration and source control;
- expose a small set of logical model aliases rather than the upstream provider catalog;
- enforce a deny-by-default model allowlist;
- make `airx/free-*` routes free-only, with no paid upstream call on denial;
- allow paid routes only under explicit local daily/monthly budget policy;
- emit sanitized operational telemetry without prompts, responses, source code, authorization headers, or credentials.

## Pilot topology

```text
OpenCode or approved client
  -> http://127.0.0.1:8787/v1
  -> AIRX Model Gate
  -> https://openrouter.ai/api/v1
```

The process must bind to `127.0.0.1`, never `0.0.0.0`. Remote clients use an SSH tunnel; the gateway port is not published through a VM security group.

## Logical models

| Alias | Mode | Use |
|---|---|---|
| `airx/free-code` | free_only | project mapping, search, documentation, small patches |
| `airx/free-reasoning` | free_only | planning, diagnosis, non-critical review |
| `airx/coding` | paid_capped | implementation, refactoring, tests |
| `airx/reasoning` | paid_capped | architecture, difficult debugging, final high-impact review |
| `airx/auto` | free_only | safe default; never silently escalates to paid |

## Security invariant

No real OpenRouter key, local gateway token, VM address, SSH credential, prompt, response body, source code, or authorization header may be committed. Use `deploy/.env` created locally from `deploy/.env.example`, restrict it to the service account, and keep it out of Git.

## Status

`airx-mg-0.1-devlab01` is a planning and policy baseline only. It does not deploy anything and does not modify `main`.
