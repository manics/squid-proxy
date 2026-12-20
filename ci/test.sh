#!/usr/bin/env bash
set -euo pipefail

PROXY_URL="${PROXY_URL:-http://localhost:3128}"

# Wait for entrypoint cert generation and Squid startup
ready=0
for _ in $(seq 1 30); do
  if curl --silent --max-time 2 --output /dev/null --proxy "$PROXY_URL" http://example.org; then
    ready=1
    break
  fi
  sleep 1
done
if [ "$ready" != "1" ]; then
  echo "ERROR: Proxy at $PROXY_URL did not become ready in time" >&2
  exit 1
fi

assert_code() {
  local expected="$1"
  shift
  local actual
  actual="$(curl --silent --max-time 10 --output /dev/null --write-out '%{http_code}' --proxy "$PROXY_URL" "$@" || true)"
  echo "curl $* -> HTTP $actual (expected $expected)"
  test "$actual" = "$expected"
}

# Allowed HTTP
assert_code 200 http://example.org
assert_code 200 http://www.example.org

# Allowed HTTPS
assert_code 200 https://example.org
assert_code 200 https://www.example.org

# Blocked HTTP
assert_code 403 http://example.com
assert_code 403 http://127.0.0.1
assert_code 403 http://example.org:8080

# Blocked HTTPS
# Need --insecure since 403 is served by the self-signed cert
# Default is for curl to fail with a certificate error on a blocked domain
assert_code 403 --insecure https://example.com
assert_code 403 --insecure https://example.org:80

# SNI mismatch (CONNECT allowed, TLS handshake terminated)
assert_code 000 --insecure --connect-to example.com:443:example.org:443 https://example.com

echo "PASSED!"
