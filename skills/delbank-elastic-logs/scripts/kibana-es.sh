#!/usr/bin/env bash
# Read-only access to Delbank Elasticsearch logs through Kibana.
# Credentials come from a curl config file (-K), so the secret never appears
# in process arguments, shell history, or output.
#
# Usage:
#   kibana-es.sh probe                       # diagnose network, detect scheme, save base URL
#   kibana-es.sh status                      # Kibana version and overall status
#   kibana-es.sh kbn <kibana-api-path>       # GET a Kibana API path, e.g. /api/data_views
#   kibana-es.sh es <GET|POST> <es-path> [body-file|-]
#                                            # Elasticsearch read request via Kibana Console proxy
#
# Environment overrides:
#   KIBANA_URL        base URL, e.g. https://elasticsearch.internal.delbank.com.br:5601
#   KIBANA_CRED_FILE  curl config file with `user = "name:password"`
#   KIBANA_TIMEOUT    max seconds per request (default 60)
#   KIBANA_INSECURE=1 skip TLS verification (only with explicit user approval)
#   KIBANA_MAX_BYTES  truncate printed response body after N bytes (default 200000)
set -euo pipefail

HOST="elasticsearch.internal.delbank.com.br"
PORT="5601"
SECRETS_DIR="$HOME/.kiro/secrets/delbank"
CRED_FILE="${KIBANA_CRED_FILE:-$SECRETS_DIR/elastic-kibana.curl}"
URL_FILE="$SECRETS_DIR/kibana-url"
TIMEOUT="${KIBANA_TIMEOUT:-60}"
MAX_BYTES="${KIBANA_MAX_BYTES:-200000}"

die() { echo "kibana-es: $*" >&2; exit 2; }

usage() { sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }

[ -r "$CRED_FILE" ] || die "credentials file not readable: $CRED_FILE"

base_url() {
  if [ -n "${KIBANA_URL:-}" ]; then
    printf '%s' "${KIBANA_URL%/}"
  elif [ -s "$URL_FILE" ]; then
    head -n1 "$URL_FILE" | tr -d '[:space:]'
  else
    printf 'https://%s:%s' "$HOST" "$PORT"
  fi
}

urlencode() { jq -rn --arg v "$1" '$v|@uri'; }

CURL_OPTS=(-sS --connect-timeout 10 --max-time "$TIMEOUT" -K "$CRED_FILE" -H 'kbn-xsrf: true')
[ "${KIBANA_INSECURE:-0}" = "1" ] && CURL_OPTS+=(-k)

TMP_BODY="$(mktemp)"
trap 'rm -f "$TMP_BODY"' EXIT

# request <curl args...>; prints body (truncated) to stdout, HTTP code to stderr.
request() {
  local code rc=0
  code="$(curl "${CURL_OPTS[@]}" -o "$TMP_BODY" -w '%{http_code}' "$@")" || rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "kibana-es: curl exit $rc (6=DNS not resolved, 7=connection refused, 28=timeout, 35=TLS handshake, 60=untrusted certificate)" >&2
    return "$rc"
  fi
  head -c "$MAX_BYTES" "$TMP_BODY"
  local size; size="$(wc -c < "$TMP_BODY")"
  [ "$size" -gt "$MAX_BYTES" ] && echo -e "\n[kibana-es: output truncated at $MAX_BYTES of $size bytes; narrow the query]" >&2
  printf '\nkibana-es: HTTP %s\n' "$code" >&2
  case "$code" in 2??) return 0 ;; *) return 1 ;; esac
}

cmd_probe() {
  echo "== sandbox/network"
  if [ ! -e /etc/resolv.conf ]; then
    echo "no /etc/resolv.conf: this shell has no DNS (likely a network-isolated sandbox)."
  fi
  if ip -brief addr 2>/dev/null | grep -qv '^lo '; then
    echo "network interfaces: $(ip -brief addr | awk '$1!="lo"{print $1}' | tr '\n' ' ')"
  else
    echo "only loopback interface visible: no network from this shell."
  fi
  echo "== DNS"
  if getent hosts "$HOST" >/dev/null; then
    echo "$HOST -> $(getent hosts "$HOST" | awk '{print $1}' | head -n1)"
  else
    echo "$HOST does not resolve."
    if getent hosts example.com >/dev/null; then
      echo "public DNS works, internal does not: corporate VPN/internal DNS is likely off."
    else
      echo "public DNS also fails: no network/DNS from this shell."
    fi
    exit 3
  fi
  echo "== HTTP"
  local scheme url code rc
  for scheme in https http; do
    url="$scheme://$HOST:$PORT"
    rc=0
    code="$(curl "${CURL_OPTS[@]}" -o "$TMP_BODY" -w '%{http_code}' "$url/api/status")" || rc=$?
    echo "$url/api/status -> curl exit $rc, HTTP ${code:-000}"
    if [ "$rc" -eq 60 ]; then
      echo "TLS certificate not trusted. Ask the user before using KIBANA_INSECURE=1."
    fi
    if [ "$rc" -eq 0 ] && [ "$code" != "000" ]; then
      case "$code" in
        2??)
          printf '%s\n' "$url" > "$URL_FILE"; chmod 600 "$URL_FILE"
          echo "saved base URL to $URL_FILE"
          jq -r '"Kibana version: \(.version.number // "?") build \(.version.build_number // "?"); status: \(.status.overall.level // .status.overall.state // "?")"' "$TMP_BODY" 2>/dev/null || true
          exit 0 ;;
        401) echo "authentication failed (401): check $CRED_FILE (do not print it)."; exit 4 ;;
        *)   echo "unexpected HTTP $code"; exit 5 ;;
      esac
    fi
  done
  exit 5
}

cmd_status() {
  request "$(base_url)/api/status" | jq '{name, version: .version.number, build: .version.build_number, status: (.status.overall.level // .status.overall.state)}'
}

cmd_kbn() {
  local path="${1:-}"
  [ -n "$path" ] || usage
  case "$path" in /*) ;; *) path="/$path" ;; esac
  request "$(base_url)$path"
}

# POST is allowed only for read endpoints. The account is read-only server-side too.
READ_POST_RE='(^|/)(_search|_count|_msearch|_field_caps|_query|_query/async|_sql|_eql/search|_async_search|_validate/query|_terms_enum|_mtermvectors|_explain)(/|\?|$)'

cmd_es() {
  local method="${1:-}" path="${2:-}" body="${3:-}"
  [ -n "$method" ] && [ -n "$path" ] || usage
  method="$(printf '%s' "$method" | tr '[:lower:]' '[:upper:]')"
  path="${path#/}"
  case "$path" in *..*) die "path must not contain '..'" ;; esac
  case "$method" in
    GET) ;;
    POST) [[ "$path" =~ $READ_POST_RE ]] || die "POST not allowed for '$path' (read-only helper). Allowed: _search, _count, _msearch, _field_caps, _query, _sql, _eql/search, _async_search, _validate/query, _terms_enum." ;;
    *) die "method $method not allowed (read-only helper: GET or POST to read endpoints)." ;;
  esac
  local url
  url="$(base_url)/api/console/proxy?path=$(urlencode "$path")&method=$method"
  if [ -n "$body" ]; then
    if [ "$body" = "-" ]; then
      request -X POST -H 'Content-Type: application/json' --data-binary @- "$url"
    else
      [ -r "$body" ] || die "body file not readable: $body"
      request -X POST -H 'Content-Type: application/json' --data-binary "@$body" "$url"
    fi
  else
    request -X POST -H 'Content-Type: application/json' "$url"
  fi
}

case "${1:-}" in
  probe)  shift; cmd_probe "$@" ;;
  status) shift; cmd_status "$@" ;;
  kbn)    shift; cmd_kbn "$@" ;;
  es)     shift; cmd_es "$@" ;;
  *) usage ;;
esac
