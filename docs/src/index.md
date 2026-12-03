# RingJava

RingJava lets Ring programs use Java classes and methods: the Java class library, your own jars and the packages of the Java ecosystem.
The JVM runs inside the Ring process, so a call costs microseconds and there is no server to start.

```ring
load "java.ring"
using { "java.util" }

oList = new ArrayList
oList.add("Ring")
oList.add("Java")
? oList.toString()          # [Ring, Java]
```

## The manual

| Page | Content |
| --- | --- |
| [Getting started](getting-started.md) | install, the JDK, the first programs |
| [Core concepts](concepts.md) | classes, objects, values, `using`, static members, fields |
| [Rules and limits](rules-and-limits.md) | what Ring cannot do and how RingJava works around it (read this once) |
| [Core API](core-api.md) | the `j...` functions and the `JavaObject` methods |
| [Callbacks and threads](callbacks-threads.md) | Ring code that Java runs, `jPump`, `jJoin`, executors |
| [Windows and events](gui.md) | Swing and AWT: `jGui`, `jMainLoop`, listeners, timers, dialogs |
| [Maven packages](maven.md) | `jMaven`: any package of Maven Central, with its dependencies |
| [Databases](jdbc.md) | JDBC: `jSqlConnect`, `jSqlQuery`, `jSqlExec` |
| [JavaFX](javafx.md) | `jJavaFX`: JavaFX windows from Ring |
| [How it works](how-it-works.md) | the three layers and the wire format |
| [The generator](generator.md) | `GenRing.java`: the Ring classes of the JDK and of your jars |
| [Testing](testing.md) | the automated tests |
| [Roadmap](roadmap.md) | the steps of the project |
