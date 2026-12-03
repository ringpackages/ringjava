# Building RingJava from source

## What you need

- A Ring source tree with its headers and library: `ring/language/include`, and `ring.lib` (Windows) or `libring` (Linux/macOS) in `ring/lib`.
- A C compiler: clang or MSVC on Windows, gcc or clang on Linux/macOS.
- A JDK 17 or later (for `jni.h`, `javac`, `jar`, and to run the generator).

## Steps

All commands start from `extensions/ringjava` unless a path says otherwise. Set `JAVA_HOME` (the batch files default to `C:\PL\Java\jdk-25.0.5.1`) and
`RING_HOME` (default `B:\ring`).

### 1. Build the C extension and the Java bridge

- Windows with clang: `buildclang_win.bat` (it runs step 2 too). By hand:

  ```
  clang --target=x86_64-pc-windows-msvc -shared -O2 -D_CRT_SECURE_NO_WARNINGS -I<ring>/language/include -I<jdk>/include -I<jdk>/include/win32 ring_java.c <ring>/lib/ring.lib -o ../../bin/ring_java.dll
  ```

- Linux: `gcc -shared -fPIC -O2 -I<ring>/language/include -I$JAVA_HOME/include -I$JAVA_HOME/include/linux ring_java.c -L<ring>/lib -lring -ldl -lpthread -o <ring>/lib/libring_java.so`
- macOS: the same with `clang`, `-I$JAVA_HOME/include/darwin`, and `-o libring_java.dylib` (not tried yet).

The JVM library is not linked: the extension loads `jvm.dll` / `libjvm.so` from the JDK at run time, so the same `ring_java` works with any JDK 17+.

### 2. Build the Java bridge

`buildjava.bat` compiles `java/ringjava/*.java` with `--release 17` and packs `bin/ringjava.jar`.

### 3. Regenerate the Ring classes (only after a change)

Needed when you change the manifest (`tools/javatools/javamanifest.txt`), the generator (`GenRing.java`) or want other packages:

```
cd tools/javatools
java GenRing.java ../../libraries/javalib/generated @javamanifest.txt
```

It takes about two seconds and writes one `<package>.ring` file for each package. Then check that every file loads:

```
cd tools/javatools
ring checkgenerated.ring
```

The classes of a jar of your own: `java GenRing.java <output folder> --jar my.jar com.mycompany.tools`.

### 4. Verify

```
powershell samples/UsingJava/tests/run.ps1
```

Expected: `177 checks passed, 0 failed`.

## Building the documentation

The manual is written in Markdown in `docs/src/*.md`. The HTML and PDF build (with ringdoc, as for RingDotNet) comes in a later step.
