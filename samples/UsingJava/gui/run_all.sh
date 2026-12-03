#!/bin/sh
# Runs every GUI sample for 2.5 seconds (the windows open and close by themselves): sh run_all.sh [path/to/ring]   (needs a display: DISPLAY or WAYLAND_DISPLAY)
RING=${1:-ring}
cd "$(dirname "$0")"
export RINGJAVA_AUTOCLOSE=${RINGJAVA_AUTOCLOSE:-2500}
bad=0
for f in [0-9]*.ring; do
	out=$($RING "$f" 2>&1)
	if printf '%s
' "$out" | grep -Eq 'Error|Exception'; then
		bad=$((bad+1)); echo "FAIL $f"; printf '%s
' "$out" | head -8
	else
		echo "ok   $f"
	fi
done
echo "$bad failed"
exit $bad
