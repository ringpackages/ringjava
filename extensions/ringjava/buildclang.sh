# macOS: libring_java.dylib and ringjava.jar in ring/lib. The package is in the Ring folder (ring/extensions/ringjava). Needs JAVA_HOME (jni.h) and clang
: "${JAVA_HOME:?set JAVA_HOME to a JDK}"
HERE="$(cd "$(dirname "$0")" && pwd)"
clang -dynamiclib -O2 "$HERE/ring_java.c" -o "$HERE/../../lib/libring_java.dylib" -I "$HERE/../../language/include" -I "$JAVA_HOME/include" -I "$JAVA_HOME/include/darwin" -L "$HERE/../../lib" -lring || exit 1
sh "$HERE/buildjava.sh"
