# Squid Proxy container image

[![Build](https://github.com/manics/squid-proxy/actions/workflows/build.yml/badge.svg)](https://github.com/manics/squid-proxy/actions/workflows/build.yml)

A Squid proxy container image that provides a forward proxy with an allow list.

## Run

Create [`allowlist.txt`](allowlist.txt) with a list of domains to allow.

```sh
podman run -v$PWD/allowlist.txt:/etc/squid/allowlist.txt:ro,z -p3128:3128 squid-proxy
```

Configure your clients to use `127.0.0.1:3128` as a proxy, e.g.

```sh
export HTTP_PROXY=127.0.0.1:3128
export HTTPS_PROXY=127.0.0.1:3128
export http_proxy=127.0.0.1:3128
export https_proxy=127.0.0.1:3128
```

Alternatively provide your own configuration directory:

```sh
podman run -v/etc/squid:/etc/squid:ro,z -p3128:3128 squid-proxy
```

The image will automatically generate a self-signed certificate and key (`/etc/squid/ssl/self-signed.key`, `/etc/squid/ssl/$CERTIFICATES_DIR/self-signed.pem`).
Set `SELFSIGNED_CERT_GEN=0` to disable this.
