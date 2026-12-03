# The Java bridge: ringjava.jar next to the library (ring/lib). Needs a JDK 17 or later: JAVA_HOME
: "${JAVA_HOME:?set JAVA_HOME to a JDK}"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/../../lib"
CLS="$HERE/../../build/classes"
rm -rf "$CLS"; mkdir -p "$CLS" "$OUT"
find "$HERE/java" -name '*.java' > "$CLS/../sources.txt"
echo "$HERE/../../tools/javatools/GenRing.java" >> "$CLS/../sources.txt"
"$JAVA_HOME/bin/javac" --release 17 -encoding UTF-8 -Xlint:-options -d "$CLS" @"$CLS/../sources.txt" || exit 1
"$JAVA_HOME/bin/jar" --create --file "$OUT/ringjava.jar" -C "$CLS" .
[ -f "$HERE/../../bin/paramnames.txt" ] && cp "$HERE/../../bin/paramnames.txt" "$OUT/"
