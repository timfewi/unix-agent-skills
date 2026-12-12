#!/bin/sh
# Read-only snapshot. Exit 1 for an unavailable target, 2 for invalid usage.
set -u
export LC_ALL=C

pid=${1:-}
case $pid in
'' | 0* | *[!0-9]*) pid= ;;
esac
if [ "$#" -ne 1 ] || [ -z "$pid" ]; then
	echo "usage: proc-snapshot.sh PID (one positive decimal PID, no leading zeros)" >&2
	exit 2
fi

section() { printf '\n## %s\n' "$1"; }

if ! row=$(ps -o pid=,ppid=,uid=,stat=,etime=,time=,%cpu=,%mem=,rss=,lstart= -p "$pid" 2>/dev/null) || [ -z "$row" ]; then
	echo "error: cannot inspect PID $pid with ps" >&2
	exit 1
fi
section process
echo "PID PPID UID STAT ELAPSED CPU_TIME %CPU %MEM RSS_KIB STARTED"
printf '%s\n' "$row"

section children
pgrep_status=0
children=$(pgrep -P "$pid" 2>/dev/null) || pgrep_status=$?
case $pgrep_status in
0)
	child_list=$(printf '%s\n' "$children" | head -n 20 | paste -sd, -)
	echo "PID PPID STAT ELAPSED CPU_TIME RSS_KIB (up to 20)"
	ps -o pid=,ppid=,stat=,etime=,time=,rss= -p "$child_list" 2>/dev/null || echo "children no longer visible"
	;;
1) echo none ;;
*) printf 'unavailable (pgrep exited %s)\n' "$pgrep_status" ;;
esac

proc=/proc/$pid
if [ -r "$proc/status" ]; then
	section linux
	grep -E '^(State|Threads|VmRSS|VmSwap|voluntary_ctxt_switches|nonvoluntary_ctxt_switches):' "$proc/status"
	printf 'wchan: %s\n' "$(cat "$proc/wchan" 2>/dev/null || echo unavailable)"
	if [ -r "$proc/fd" ] && [ -x "$proc/fd" ]; then
		printf 'open fds: %s\n' "$(find "$proc/fd" -mindepth 1 -maxdepth 1 2>/dev/null | wc -l | tr -d ' ')"
	else
		echo 'open fds: unavailable (permission)'
	fi
	grep -E '^Max (open files|processes) ' "$proc/limits" 2>/dev/null
fi

section sockets
if command -v lsof >/dev/null 2>&1; then
	lsof -nP -a -p "$pid" -i -FPn 2>/dev/null | awk '
		/^P/ { protocol = substr($0, 2) }
		/^n/ && (protocol == "TCP" || protocol == "UDP") {
			sub(/->.*/, "")
			sub(/^.*:/, "")
			if (/^[0-9]+$/ && ++count <= 20) print protocol, "local port", $0
		}
		END {
			if (!count) print "no ports visible or lookup unavailable"
			if (count > 20) print "showing first 20 ports"
		}'
else
	echo "unavailable (lsof missing)"
fi
