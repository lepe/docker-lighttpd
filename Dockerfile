# Dockerfile for lighttpd

FROM intellisrc/alpine:3.22

RUN apk add --update --no-cache \
	lighttpd \
	lighttpd-mod_auth \
  && rm -rf /var/cache/apk/*

COPY etc/lighttpd/* /etc/lighttpd/
COPY start.sh /usr/local/bin/

RUN mkdir -p /var/log/lighttpd/
RUN mkdir -p /var/cache/lighttpd/
RUN chown -R lighttpd:lighttpd /var/log/lighttpd/
RUN chown -R lighttpd:lighttpd /var/cache/lighttpd/

EXPOSE 80

VOLUME /var/www/
VOLUME /etc/lighttpd

CMD ["start.sh"]
