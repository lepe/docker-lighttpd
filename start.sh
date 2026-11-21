#!/bin/sh
WEB_UID=${WEB_UID:-555}
WEB_GID=${WEB_GID:-555}

validate_id() {
	case "$2" in
		0*|*[!0-9]*)
			echo "$1 must be a positive decimal ID without leading zeros" >&2
			return 1
			;;
	esac
	if ! [ "$2" -le 4294967294 ] 2>/dev/null; then
		echo "$1 is out of range" >&2
		return 1
	fi
	if ! awk -F: -v value="$2" '$1 != "lighttpd" && $3 == value { taken = 1 } END { exit taken }' "$3"; then
		echo "$1 $2 is already in use or could not be checked" >&2
		return 1
	fi
}

validate_id WEB_UID "$WEB_UID" /etc/passwd || exit 1
validate_id WEB_GID "$WEB_GID" /etc/group || exit 1

# Update the account without recursively changing ownership of its home.
sed -i "s/^\(lighttpd:[^:]*:\)[^:]*:/\1$WEB_GID:/" /etc/group || exit 1
sed -i "s/^\(lighttpd:[^:]*:\)[^:]*:[^:]*:/\1$WEB_UID:$WEB_GID:/" /etc/passwd || exit 1
chown -R lighttpd:lighttpd /var/log/lighttpd/ /var/cache/lighttpd/ || exit 1

if [ ! -d /etc/lighttpd/lighttpd.d ]; then
	mkdir /etc/lighttpd/lighttpd.d/
fi
if [ "$#" -gt 0 ]; then
	"$@" || exit $?
fi

exec lighttpd -D -f /etc/lighttpd/lighttpd.conf
