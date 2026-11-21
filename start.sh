#!/bin/sh
if [ -n "${WEB_UID:-}" ]; then
	case "$WEB_UID" in
		0*|*[!0-9]*)
			echo "WEB_UID must be a positive decimal UID without leading zeros" >&2
			exit 1
			;;
	esac
	if ! [ "$WEB_UID" -le 4294967294 ] 2>/dev/null; then
		echo "WEB_UID is out of range" >&2
		exit 1
	fi

	current_uid=$(id -u lighttpd) || exit 1
	if [ "$WEB_UID" != "$current_uid" ]; then
		if ! awk -F: -v uid="$WEB_UID" '$3 == uid { taken = 1 } END { exit taken }' /etc/passwd; then
			echo "WEB_UID $WEB_UID is already in use or could not be checked" >&2
			exit 1
		fi
		# Change the account without recursively changing ownership of its home.
		sed -i "s/^\(lighttpd:[^:]*:\)[^:]*:/\1$WEB_UID:/" /etc/passwd || exit 1
	fi
	chown -R lighttpd:lighttpd /var/log/lighttpd/ /var/cache/lighttpd/ || exit 1
fi

if [ ! -d /etc/lighttpd/lighttpd.d ]; then
	mkdir /etc/lighttpd/lighttpd.d/
fi
if [ "$#" -gt 0 ]; then
	"$@" || exit $?
fi

exec lighttpd -D -f /etc/lighttpd/lighttpd.conf
