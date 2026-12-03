# RingJava

RingJava is a package for the Ring programming language that enables developers to use Java classes and methods directly from Ring.
The package hosts the Java virtual machine (JVM) inside the Ring process (JNI invocation API) and talks to it through a small Java bridge.
The Java class library (java.base, java.sql, java.xml, java.desktop with AWT and Swing, java.net.http, java.logging ...), and any jar of
your own or from the Java ecosystem, can be used from Ring with the same simple syntax.

## Install

```
ringpm install ringjava from ringpackages
```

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

## Applications

The package comes with 47 complete applications (Swing, drawing, games, databases, a web server), each with a self test. Here are the windows of 45 of them (two are console programs):

![RingJava applications: Address book, Analog clock, ASCII table, BMI calculator, Calculator, Calendar, Color mixer, Countdown, Dice roller, Eight queens, Epoch time, Expense tracker, Fifteen puzzle, File explorer, 2048](images/shot1.png)

![RingJava applications: Game of Life, Hangman, Image viewer, Julian day, Lights Out, Loan calculator, Log analyzer, Login form, Memory, Minesweeper, Notepad, Number guess, Paint board, Password generator, Pong](images/shot2.png)

![RingJava applications: Rock paper scissors, Sales explorer, Snake, Sokoban, Stopwatch, Sudoku, Temperature converter, Tetris, Tic-tac-toe, To-do list, Towers of Hanoi, Typing quiz, Unit converter, Web dashboard, Word counter](images/shot3.png)

## Architecture

<p align="center"><img src="docs/site/img/architecture.svg" alt="RingJava architecture: your Ring program, javalib (Ring code), ring_java (C, JNI), ringjava.jar (Java), the Java class library" width="860"></p>

## What is in the package

| Folder | Content |
| --- | --- |
| `extensions/ringjava` | the C extension `ring_java.c` and the Java bridge (`java/ringjava/*.java`) with the build scripts |
| `libraries/javalib` | the Ring library and `generated/`: the Ring classes of 181 Java packages (4,100+ classes, 233,000 lines) |
| `bin/` | `ring_java.dll`, `ringjava.jar`, `load/java.ring` (what `load "java.ring"` finds) |
| `tools/javatools` | the generator `GenRing.java` and its manifest, and `checkgenerated.ring` |
| `samples/UsingJava` | `introduction` (short programs), `gui` (windows), `ecosystem` (Maven packages, JDBC, JavaFX), `tutorials` (28 lessons), `applications` (47 programs) and `tests` (the automated tests) |
| `docs/src` | the manual in Markdown |
| `docs` | `docproject.ring` and the built manual in `docs/site` (`index.html`, `pdf/RingJava-documentation.pdf`); rebuild with `cd docs; ringdoc build; ringdoc pdf` |


## License

MIT License.
