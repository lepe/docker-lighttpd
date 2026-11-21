# Dockerfile for lighttpd

FROM intellisrc/alpine:edge

ENV WEB_UID="555" WEB_GID="555"

RUN apk add --update --no-cache \
	lighttpd \
	lighttpd-mod_auth \
  && rm -rf /var/cache/apk/*

COPY etc/lighttpd/* /etc/lighttpd/
COPY start.sh /usr/local/bin/

RUN mkdir -p /var/log/lighttpd/ && \
	mkdir -p /var/cache/lighttpd/uploads && \
	mkdir -p /var/cache/lighttpd/compress && \
	chown -R lighttpd:lighttpd /var/log/lighttpd/ && \
	chown -R lighttpd:lighttpd /var/cache/lighttpd/

EXPOSE 80

VOLUME /var/www/
VOLUME /etc/lighttpd

CMD ["start.sh"]
