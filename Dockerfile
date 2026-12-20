FROM docker.io/library/alpine:3.25

RUN apk add --no-cache squid openssl ca-certificates && \
    install -o squid -g squid -d /etc/squid/ssl /var/spool/squid && \
    /usr/lib/squid/security_file_certgen -c -s /var/lib/ssl_db -M 4MB

COPY squid.conf /etc/squid/squid.conf
COPY entrypoint.sh /usr/local/bin/

USER squid

EXPOSE 3128

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
