# Linux: libring_java.so and ringjava.jar in ring/lib. The package is in the Ring folder (ring/extensions/ringjava). Needs JAVA_HOME (jni.h) and gcc
: "${JAVA_HOME:?set JAVA_HOME to a JDK}"
HERE="$(cd "$(dirname "$0")" && pwd)"
gcc -shared -fpic -O2 "$HERE/ring_java.c" -o "$HERE/../../lib/libring_java.so" -I "$HERE/../../language/include" -I "$JAVA_HOME/include" -I "$JAVA_HOME/include/linux" -L "$HERE/../../lib" -lring -ldl -lpthread || exit 1
sh "$HERE/buildjava.sh"
