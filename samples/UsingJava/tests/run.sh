#!/bin/sh
# Runs the tests of RingJava: sh run.sh [path/to/ring] ; JAVA_HOME has to name a JDK (or have java on the PATH)
RING=${1:-ring}
cd "$(dirname "$0")"
failed=0
passed=0
for f in t[0-9]*.ring; do
	out=$($RING "$f" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E '^[0-9]+ passed, [0-9]+ failed' | tail -1)
	if [ -z "$line" ]; then
		echo "FAIL $f did not finish"; printf '%s\n' "$out" | head -8; failed=$((failed+1))
	else
		n=$(printf '%s' "$line" | sed -E 's/^[0-9]+ passed, ([0-9]+) failed.*/\1/')
		echo "$f: $line"
		passed=$((passed+$(printf '%s' "$line" | cut -d' ' -f1)))
		[ "$n" != "0" ] && printf '%s\n' "$out" | grep FAIL
		failed=$((failed+n))
	fi
done
echo "$passed checks passed, $failed failed"
exit $failed
