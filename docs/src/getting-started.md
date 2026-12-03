---
title: Getting started
---

## 1. What you need

- Ring 1.28 or later, 64 bit (the package is tested with Ring 1.29).
- A 64 bit JDK 17 or later. RingJava is tested with JDK 21 and JDK 25.

RingJava looks for the JDK in this order, and the first folder that has the JVM library (`bin/server/jvm.dll` on Windows,
`lib/server/libjvm.so` on Linux) wins:

1. `jUseJDK("C:/PL/Java/jdk-25.0.5.1")` in the program, before the first Java call;
2. the environment variable `RINGJAVA_HOME`;
3. the folder `jre` next to `ring_java.dll`: a runtime made by `tools/javatools/makeruntime.ring` (see [Installing and distributing](distribution.html));
4. the environment variable `JAVA_HOME`;
5. the file `ringjava.cfg` next to `ring_java.dll`: its first line is the folder of a JDK;
6. the `java` program on the `PATH`.

If none is found the first Java call stops with a message that says so.

## 2. A first program

```ring
load "java.ring"

using {
	"java.lang"
}

? Math.max(3,9)               # 9

oSB = new StringBuilder("Hello")
oSB.append(", Ring!")
? oSB.toString()                    # Hello, Ring!
```

`load "java.ring"` loads the extension and the library. `using { ... }` names the Java packages whose classes the program uses (like `import`
in Java): the Ring classes of the package are loaded. The JVM itself starts at the first call.

## 3. Without `using`: the dynamic API

Every Java class can be used without a generated Ring class:

```ring
load "java.ring"

oList = jNew("java.util.ArrayList",[])
oList.callMethod("add",["Ring"])
? jStatic("java.lang.Math","max",[3,9])
? jGetStatic("java.lang.Integer","MAX_VALUE")
```

## 4. Where to go next

`samples/UsingJava/introduction` has short programs for each area (strings, collections, time, files, callbacks, threads, the dynamic API).
Read [Core concepts](concepts.html) and [Rules and limits](rules-and-limits.html) before the first larger program.
