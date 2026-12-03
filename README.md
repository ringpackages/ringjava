# RingJava

RingJava is a package for the Ring programming language that enables developers to use Java classes and methods directly from Ring.
The package hosts the Java virtual machine (JVM) inside the Ring process (JNI invocation API) and talks to it through a small Java bridge.
The Java class library (java.base, java.sql, java.xml, java.desktop with AWT and Swing, java.net.http, java.logging ...), and any jar of
your own or from the Java ecosystem, can be used from Ring with the same simple syntax.

> Status: the core bridge, the generated Ring classes of the JDK, Swing and AWT windows with events, Maven packages, JDBC, JavaFX,
> 21 tutorials, 12 applications, 328 tests and the manual (HTML site and PDF, made with ringdoc).

## Example

```ring
load "java.ring"

using {
	"java.lang"
	"java.util"
}

? Math.max(3,9)                           # 9: a static method

oSB = new StringBuilder("Hello")
oSB.append(", Ring!")
? oSB.toString()                                # Hello, Ring!
? oSB.length()                                  # 12

oList = new ArrayList
oList.add("pear")
oList.add("apple")
Collections = new Collections
Collections.sort(oList)
? oList.toString()                              # [apple, pear]

oList.sort("byLength")                          # Ring code that Java runs

func byLength aArgs
	return len(aArgs[1]) - len(aArgs[2])
```

## Architecture

```
 your Ring program
      |   load "java.ring" / using { "java.util" }
 javalib (Ring code)      libraries/javalib      JavaObject, jNew, jStatic, jCallback ... + generated/ (the Ring classes of the JDK)
      |
 ring_java.dll (C)        extensions/ringjava    starts the JVM (jvm.dll), packs the call, reads the answer, runs Ring callbacks
      |   JNI
 ringjava.jar (Java)      extensions/ringjava/java/ringjava/Bridge.java   finds the method and the overload, converts the values
      |
 the Java class library, your jars
```

## What is in the package

| Folder | Content |
| --- | --- |
| `extensions/ringjava` | the C extension `ring_java.c` and the Java bridge (`java/ringjava/*.java`) with the build scripts |
| `libraries/javalib` | the Ring library and `generated/`: the Ring classes of 181 Java packages (4,100+ classes, 233,000 lines) |
| `bin/` | `ring_java.dll`, `ringjava.jar`, `load/java.ring` (what `load "java.ring"` finds) |
| `tools/javatools` | the generator `GenRing.java` and its manifest, and `checkgenerated.ring` |
| `samples/UsingJava` | `introduction` (short programs), `gui` (windows), `ecosystem` (Maven packages, JDBC, JavaFX), `tutorials` (21 lessons), `applications` (12 programs) and `tests` (the automated tests) |
| `docs/src` | the manual in Markdown |
| `docs` | `docproject.ring` and the built manual in `docs/site` (`index.html`, `pdf/RingJava-documentation.pdf`); rebuild with `cd docs; ringdoc build; ringdoc pdf` |

## Install and run

You need Ring 1.28 or later (tested with 1.29) and a JDK 17 or later (tested with JDK 21 and 25). RingJava finds the JDK in this order:
`jUseJDK(cFolder)` in the program, the `RINGJAVA_HOME` environment variable, the folder `jre` next to the library, the `JAVA_HOME` environment variable, the file `bin/ringjava.cfg` (its first line is the folder of
a JDK), the `java` on the `PATH`.

`ringpm install ringjava from ringpackages` installs the package (see [docs/src/distribution.md](docs/src/distribution.md) for Linux and macOS,
the Java runtime of its own and `ring2exe -java`).

See [Building.md](Building.md) for the steps to build the extension and to regenerate the classes, and
[docs/src/getting-started.md](docs/src/getting-started.md) for a first program.

## Samples

Every sample starts with `load "java.ring"`, so the package must be installed in the Ring folder (`ringpm install ringjava from ringpackages`, or extract
`extensions/ringjava.zip` into it as `setup.ring` does). The tests in `samples/UsingJava/tests` load the library of the clone by a relative path, so they run without installing.

## Tests

```
powershell samples/UsingJava/tests/run.ps1          # Windows
sh samples/UsingJava/tests/run.sh                   # Linux and macOS
```

It prints `328 checks passed, 0 failed` (seventeen test files: basics, collections, conversions, callbacks and threads, errors, time and files,
the dynamic API, memory, jars and the class path, named values, GUI events, Maven, JDBC, the global objects of java.lang, the bundle tool, every tutorial and application, objects that are several interfaces).

## License

The RingJava package is released under the MIT License.
