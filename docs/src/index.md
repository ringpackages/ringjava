---
title: RingJava
lead: RingJava lets Ring programs use Java classes and methods: the Java class library, your own jars and the packages of the Java ecosystem.
---

RingJava lets Ring programs use Java classes and methods: the Java class library, your own jars and the packages of the Java ecosystem.
The JVM runs inside the Ring process, so a call costs microseconds and there is no server to start.

```ring
load "java.ring"
using {
	"java.util"
}

oList = new ArrayList
oList.add("Ring")
oList.add("Java")
? oList.toString()          # [Ring, Java]
```

## The manual

| Page | Content |
| --- | --- |
| [Getting started](getting-started.html) | install, the JDK, the first programs |
| [Core concepts](concepts.html) | classes, objects, values, `using`, static members, fields |
| [How it works](how-it-works.html) | the three layers and the wire format |
| [Tutorials](tutorials.html) | 28 chapters, from a first look to a web server and a JSON API |
| [Core API](core-api.html) | the `j...` functions and the `JavaObject` methods |
| [Queries](queries.html) | `jQuery`: filter, sort, group and total a list or a Java collection |
| [Callbacks and threads](callbacks-threads.html) | Ring code that Java runs, `jPump`, `jJoin`, executors |
| [Windows and events](gui.html) | Swing and AWT: `jGui`, `jMainLoop`, listeners, timers, dialogs |
| [Window builders](builders.html) | `jWindow`, `jButton`, `jRow`, `jGrid`, `jMenuBar` and `JCanvas`: Swing windows in a few lines |
| [Charts and drawing](charts.html) | `JChart`: bar, line, scatter and pie charts; arcs, polygons and round rectangles on `JCanvas` |
| [Applications](applications.html) | 47 complete programs, each with a self test |
| [Gallery](gallery.html) | every window of the package with its screenshot, source and command |
| [Maven packages](maven.html) | `jMaven`: any package of Maven Central, with its dependencies |
| [Maven packages tried](maven-audit.html) | twenty packages of Maven Central used for real, and what was found |
| [Databases](jdbc.html) | JDBC: `jSqlConnect`, `jSqlQuery`, `jSqlExec`, and `JavaDatabase` (tables and rows without SQL) |
| [Web server](web.html) | `JavaWebServer`, `jHttpGet`, `jWebJson`: a web server and a client in Ring |
| [JavaFX](javafx.html) | `jJavaFX`: JavaFX windows from Ring |
| [Rules and limits](rules-and-limits.html) | what Ring cannot do and how RingJava works around it (read this once) |
| [The generator](generator.html) | `GenRing.java`: the Ring classes of the JDK and of your jars |
| [Testing](testing.html) | the automated tests |
| [Function index](reference.html) | every function and method of the library, from its comment |
| [Class reference](api.html) | every Java class that has a Ring class, and how to call each method |
| [Quick introduction to Ring](ring-intro.html) | the language in five short programs, for people who do not write Ring yet (appendix) |
| [Troubleshooting](troubleshooting.html) | the messages that people meet most often, their causes and fixes (appendix) |
