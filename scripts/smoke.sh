#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${AIRX_BASE_URL:-http://127.0.0.1:8787/v1}"
TOKEN="${AIRX_GATEWAY_TOKEN:?Set AIRX_GATEWAY_TOKEN in the local shell; do not echo it}"

curl --fail --silent --show-error \
  -H "Authorization: Bearer ${TOKEN}" \
  "${BASE_URL}/models" \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); ids=[x["id"] for x in d.get("data",[])]; required={"airx/free-code","airx/free-reasoning","airx/coding","airx/reasoning","airx/auto"}; missing=required-set(ids); assert not missing, f"missing aliases: {sorted(missing)}"; print("models: ok")'

curl --fail --silent --show-error \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"model":"airx/free-code","messages":[{"role":"user","content":"Reply with OK."}],"max_tokens":16,"stream":false}' \
  "${BASE_URL}/chat/completions" \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d.get("choices"), "no completion choices"; print("free route: ok")'

STATUS="$(curl --silent --output /dev/null --write-out '%{http_code}' \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen/qwen3.8-27b","messages":[{"role":"user","content":"blocked"}],"stream":false}' \
  "${BASE_URL}/chat/completions")"

if [[ "${STATUS}" != "403" ]]; then
  echo "expected policy denial 403 for raw paid model, got ${STATUS}" >&2
  exit 1
fi

echo "paid raw-model policy gate: ok"
