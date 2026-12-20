#!/bin/sh
set -eu

CERTIFICATES_DIR="${CERTIFICATES_DIR:-/etc/squid/ssl}"

if [ "${SELFSIGNED_CERT_GEN:-1}" != "0" ]; then
  if [ ! -f "$CERTIFICATES_DIR/self-signed.key" -o ! -f "$CERTIFICATES_DIR/self-signed.crt" ]; then
    openssl req -new -newkey rsa:2048 -days 3650 -nodes -x509 \
    -subj "/CN=squid-self-signed" \
    -keyout $CERTIFICATES_DIR/self-signed.key -out $CERTIFICATES_DIR/self-signed.pem
  fi
fi

if [ $# -gt 0 ]; then
  exec "$@"
else
  exec squid -N -d1
fi
