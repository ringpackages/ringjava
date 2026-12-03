# Roadmap

RingJava is built in steps. Each step ends with tests and a manual that match.

## Step 1 (done): the core

- The C extension that hosts the JVM, and the Java bridge (reflection, overload matching, conversion of values, callbacks with `Proxy`, handles, exceptions).
- The Ring library `javalib`: classes, the dynamic API, `using`, typed values, arrays, callbacks, `jPump` / `jJoin` / `jWaitUntil` for other threads.
- The generator and the generated Ring classes of 181 packages (18 JDK modules: `java.base`, `java.sql`, `java.xml`, `java.desktop` ...).
- 177 automated checks, eight introduction samples, the Markdown manual.

## Step 2: GUI and events

- A Swing / AWT event loop for Ring (`jRun`, `jInvokeLater`, `jInvokeAndWait`), the listeners of Swing as Ring callbacks.
- Samples: a calculator, an editor, a table and a tree, dialogs, graphics with `Graphics2D`.
- JavaFX through Maven packages (after step 3).

## Step 3: the Java ecosystem

- Maven: `jMaven("group:artifact:version")` resolves and downloads from Maven Central (and local repositories) with the dependencies, adds the jars to the class path, and generates the Ring classes on demand.
- `wrapjar.ring` / the generator for your own jars and packages, with documentation comments.
- JDBC drivers (SQLite, H2, PostgreSQL), Jackson, Apache Commons, Lucene, JavaFX, JSoup as tested packages.

## Step 4: distribution

- `setup.ring` / `makepackage.ring` (the zip of the package, `ringpm`), Linux and macOS builds, ring2exe support (bundling the JDK runtime made by `jlink`).
- `ringdoc` HTML and PDF manual, the class reference pages made from the generated index.

## Step 5: tutorials and applications

- The chapters of the tutorial (`chNN_name.ring`), complete applications (a web service with `com.sun.net.httpserver`, a database tool, a Swing editor, games), more tests against real packages.
