#!/bin/sh
if [[ ! -d /etc/lighttpd/lighttpd.d ]]; then
	mkdir /etc/lighttpd/lighttpd.d/
fi
exec lighttpd -D -f /etc/lighttpd/lighttpd.conf
