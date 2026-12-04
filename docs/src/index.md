---
title: RingJava
lead: Use Java classes and methods from Ring programs
---

<div class="hero">
<h1>RingJava</h1>
<p>Call any Java class from Ring with simple syntax: the Java class library, your own jars and the packages of Maven Central. Build Swing and JavaFX windows, databases with JDBC and web servers — all in Ring.</p>
<div class="btns"><a class="btn primary" href="getting-started.html">Get started</a><a class="btn ghost" href="ring-intro.html">New to Ring?</a><a class="btn ghost" href="gallery.html">See the applications</a><a class="btn ghost" href="reference.html">Function index</a></div>
</div>

{{stats}}

## A first taste

```ring
load "java.ring"

using {
	"java.lang"
	"java.util"
}

? Math.max(3,9)                    # 9: a static method

oSB = new StringBuilder("Hello")
oSB.append(", Ring!")
? oSB.toString()                   # Hello, Ring!
? oSB.length()                     # 12

oList = new ArrayList
oList.add("pear")
oList.add("apple")
Collections = new Collections
Collections.sort(oList)
? oList.toString()                 # [apple, pear]
```

The classes are real Ring classes with the same method names as the Java ones, so inheritance and ordinary Ring syntax just work. The JVM runs inside the Ring process, so a call costs microseconds and there is no server to start.

## What is inside

<div class="cards">
<a class="card" href="tutorials.html"><div class="ic">🎓</div><b>Tutorials</b><span>@TUTORIALS@ lessons, from a first look to a web server and a JSON API. Each one has a program with its real output.</span></a>
<a class="card" href="concepts.html"><div class="ic">🔌</div><b>Simple syntax</b><span>oObj.method(), static members, fields, <code>using</code> a package, and a Ring function wherever Java wants a listener.</span></a>
<a class="card" href="core-api.html"><div class="ic">📚</div><b>The class library</b><span>Strings, collections, dates, files, regex, networking, crypto, XML, JSON and more: @CLASSES@ classes of @PACKAGES@ packages.</span></a>
<a class="card" href="queries.html"><div class="ic">🔎</div><b>Queries</b><span>jQuery: filter, sort, group and total a Ring list or a Java collection in one chain.</span></a>
<a class="card" href="callbacks-threads.html"><div class="ic">🔁</div><b>Callbacks and threads</b><span>Pass Ring code wherever Java expects an interface; run executors and wait for them.</span></a>
<a class="card" href="gui.html"><div class="ic">🪟</div><b>Swing and AWT</b><span>Every control and event of Swing, with short builders: jWindow, jButton, jRow, jGrid, JCanvas.</span></a>
<a class="card" href="charts.html"><div class="ic">📊</div><b>Charts and drawing</b><span>JChart: bar, line, scatter and pie charts; arcs, polygons and pictures on a JCanvas.</span></a>
<a class="card" href="javafx.html"><div class="ic">🎨</div><b>JavaFX</b><span>JavaFX windows from Ring: scenes, controls and animation.</span></a>
<a class="card" href="jdbc.html"><div class="ic">🗄️</div><b>Databases</b><span>JDBC with H2 and SQLite, and JavaDatabase: tables, rows and queries without SQL.</span></a>
<a class="card" href="web.html"><div class="ic">🌐</div><b>Web server</b><span>JavaWebServer: routes that are Ring functions, forms, JSON in one call, and jHttpGet for a client.</span></a>
<a class="card" href="maven.html"><div class="ic">📦</div><b>Maven packages</b><span>jMaven downloads any package of Maven Central with its dependencies: @MAVEN@ of them are tried for real.</span></a>
<a class="card" href="api.html"><div class="ic">📖</div><b>Class reference</b><span>Every Java class that has a Ring class: constructors, fields and methods with their Ring calls.</span></a>
<a class="card" href="gallery.html"><div class="ic">🎮</div><b>@APPS@ applications</b><span>Calculator, Notepad, Paint, Tetris, Sudoku, Minesweeper and more — each tests itself.</span></a>
</div>

## See it running

<div class="cards" style="grid-template-columns:repeat(auto-fill,minmax(210px,1fr))">
<a class="card" href="gallery.html#calculator"><img src="img/shots/app-Calculator.png" alt="Calculator" style="max-width:100%;border-radius:8px"></a>
<a class="card" href="gallery.html#sokoban"><img src="img/shots/app-Sokoban.png" alt="Sokoban" style="max-width:100%;border-radius:8px"></a>
<a class="card" href="gallery.html#tetris"><img src="img/shots/app-Tetris.png" alt="Tetris" style="max-width:100%;border-radius:8px"></a>
<a class="card" href="gallery.html#eight-queens"><img src="img/shots/app-EightQueens.png" alt="Eight queens" style="max-width:100%;border-radius:8px"></a>
</div>

## How the documentation is organized

| Part | What it is for |
|---|---|
| **Start** | [Overview](index.html), [Getting started](getting-started.html) (install, the JDK, the first programs), [Installing and distributing](distribution.html), [Core concepts](concepts.html) and [How it works](how-it-works.html) |
| **Tutorials** | learning by building programs: @TUTORIALS@ lessons from [a first look](tut-01-first-look.html) to a web server, each with its program and real output |
| **Using Java** | how each area works and which functions and classes it has: the [core API](core-api.html), [queries](queries.html), [callbacks and threads](callbacks-threads.html), [windows and events](gui.html), [window builders](builders.html) and [charts and drawing](charts.html) |
| **Samples** | the [applications](applications.html), the [samples](samples.html) and the galleries with a screenshot, the source and the command of every window: [applications](gallery.html), [Swing](gallery-gui.html) and [JavaFX](gallery-javafx.html) |
| **The Java ecosystem** | [Maven packages](maven.html) and the [packages tried](maven-audit.html), [databases](jdbc.html), the [web server](web.html) and [JavaFX](javafx.html) |
| **Inside** | the [rules and limits](rules-and-limits.html) to read before a long program, [the generator](generator.html) and [testing](testing.html) |
| **Reference** | the [function index](reference.html) and the [class reference](api.html) with every Java class that has a Ring class |
| **Appendix** | a [quick introduction to Ring](ring-intro.html), for readers who are new to the language, and [troubleshooting](troubleshooting.html) |

## How the package is organized

| Folder | Contents |
|---|---|
| `bin/` | `ring_java.dll`, `ringjava.jar` and `load/java.ring` (what `load "java.ring"` finds) |
| `libraries/javalib/` | The Ring library: functions, the builders, and `generated/`: the Ring classes of @PACKAGES@ Java packages |
| `extensions/ringjava/` | C source of the extension (`ring_java.c`) and the Java source of the bridge, with the build scripts |
| `tools/javatools/` | The generator `GenRing.java` and its manifest, and `checkgenerated.ring` |
| `samples/UsingJava/tutorials/` | The program of each tutorial, named by chapter (`ch01_first_look.ring` ...) |
| `samples/UsingJava/introduction/` | Short samples for each area |
| `samples/UsingJava/gui/` and `ecosystem/` | Swing windows; Maven packages, JDBC and JavaFX |
| `samples/UsingJava/applications/` | @APPS@ complete programs, each in its own folder with a self test |
| `samples/UsingJava/tests/` | The automated tests (`run.ps1`, `run.sh`) |
| `docs/` | `docproject.ring` and the manual: `docs/src` is the Markdown, `docs/site` is the built site |
