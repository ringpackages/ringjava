---
title: Roadmap
lead: RingJava is built in steps.
---

RingJava is built in steps. Each step ends with tests and a manual that match.

## Step 1 (done): the core

- The C extension that hosts the JVM, and the Java bridge (reflection, overload matching, conversion of values, callbacks with `Proxy`, handles, exceptions).
- The Ring library `javalib`: classes, the dynamic API, `using`, typed values, arrays, callbacks, `jPump` / `jJoin` / `jWaitUntil` for other threads.
- The generator and the generated Ring classes of 181 packages (18 JDK modules: `java.base`, `java.sql`, `java.xml`, `java.desktop` ...).
- 251 automated checks (after step 3), eight introduction samples, the Markdown manual.

## Step 2 (done): GUI and events

- GUI mode: the calls of Ring run on the event thread of Swing, the events (listeners that are Ring functions) run on the Ring thread, also while a modal dialog is open (`jGui`, `jMainLoop`, `jInvokeLater`, `jTimer`, dialogs).
- Ten samples (`samples/UsingJava/gui`): hello, form, to-do list, table, clock, drawing, dialogs, calculator, editor, tree; `t11_gui.ring` tests the event mechanism without a display.
- `NULL` is the null reference for object parameters.
- JavaFX comes with step 3 (`jJavaFX`, see `javafx.md`).

## Step 3 (done): the Java ecosystem

- Maven: `jMaven("group:artifact:version")` resolves and downloads from Maven Central (and local repositories) with the dependencies, adds the jars to the class path, and generates the Ring classes on demand.
- `wrapjar.ring` / the generator for your own jars and packages, with documentation comments.
- JDBC helpers (`jSqlConnect`, `jSqlQuery` ...), JavaFX (`jJavaFX`), and six samples in `samples/UsingJava/ecosystem` with real packages: H2, Jackson, commons-lang3, jsoup, JavaFX, SQLite.

## Step 4: distribution

- `setup.ring` / `makepackage.ring` (the zip of the package, `ringpm`), Linux and macOS builds, ring2exe support (bundling the JDK runtime made by `jlink`).
- `ringdoc` HTML and PDF manual, the class reference pages made from the generated index.

## Step 5: tutorials and applications

- The chapters of the tutorial (`chNN_name.ring`), complete applications (a web service with `com.sun.net.httpserver`, a database tool, a Swing editor, games), more tests against real packages.
