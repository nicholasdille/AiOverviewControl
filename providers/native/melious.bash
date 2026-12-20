# Sourced adapter; shared transport/normalization helpers live in get-provider-usage.
fetch_melious_native() {
  local key="${MELIOUS_API_KEY:-}"
  [ -n "$key" ] || key="$(vault_key melious)"
  if [ -z "$key" ]; then
    json_error melious melious-api 2 provider "MELIOUS_API_KEY is not set and AIOC_VAULT_MELIOUS found no unlocked keyring entry."
    return 0
  fi
  local tmp_body http_status
  tmp_body="$(mktemp)"
  http_status="$(curl -sS --max-time 8 -o "$tmp_body" -w '%{http_code}' \
    --config <(curl_header_config "Authorization: Bearer ${key}") \
    -H "Accept: application/json" \
    "https://api.melious.ai/v1/models" 2>/dev/null || true)"
  if [ "$http_status" != "200" ]; then
    local message
    message="$(jq -r '.error.message // .message // empty' "$tmp_body" 2>/dev/null || true)"
    [ -n "$message" ] || message="Melious models API returned HTTP ${http_status:-0}."
    rm -f "$tmp_body"
    json_error melious melious-api "${http_status:-1}" provider "$message"
    return 0
  fi
  rm -f "$tmp_body"
  json_note_usage melious melious-api "Melious account" "api-key" "Authenticated — Melious does not document a read-only balance endpoint; energy, credits, and billing are available in the console" "melious.ai/account"
}
