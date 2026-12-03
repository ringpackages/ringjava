---
title: Applications
lead: Forty-seven complete programs written in Ring with Swing: games, tools, database and web applications. Each has a screenshot made by the program itself.
---

Every application has its own folder: for example `cd samples/UsingJava/applications/TicTacToe`, then `ring TicTacToe.ring`. Set `RINGJAVA_AUTOCLOSE` to a number of milliseconds to close the window by itself.

| Application | What it shows |
|---|---|
| TicTacToe | buttons in a grid, the state of a game |
| Stopwatch | a timer, formatting time |
| UnitConverter | combo boxes and a text field |
| PasswordGenerator | secure random numbers, the clipboard |
| ColorMixer | sliders, a painted swatch |
| SnakeGame | key events, a timer, drawing on an image |
| GameOfLife | a grid, mouse events, a timer |
| MemoryGame | a grid of buttons and a timer that turns cards back |
| FileExplorer | a tree that loads folders when you expand them, a table |
| AddressBook | an H2 database, a table, search while typing |
| WordCounter | a document listener and word statistics |
| Notepad | a menu, file dialogs and Java file I/O |
| TodoList | `JavaDatabase` and the window builders |
| PaintBoard | `JCanvas`: tools, colours, mouse events, saving a picture |
| SalesExplorer | `jQuery`: filter, sort, group and total, shown in a table |
| WebDashboard | `JavaWebServer` started and stopped from a window |
| ExpenseTracker | `JavaDatabase`, a table and a bar chart on `JCanvas` |
| LogAnalyzer | `jQuery` over the lines of a log file, a table, an open dialog |
| Minesweeper | a grid of buttons, flood fill, flag mode |
| ImageViewer | Java2D operations on a picture: gray, invert, flip, half size |
| Game2048 | arrow keys, sliding and joining tiles drawn on `JCanvas` |
| Tetris | key events, a falling piece on a timer, full rows that clear |
| Pong | keys held down and released, a ball and two paddles on a fast timer |
| Sudoku | a grid of text fields, a key listener for each, a backtracking solver |
| FifteenPuzzle | sliding tiles on a grid of buttons, a shuffle that is always solvable |
| LightsOut | buttons that change a neighbourhood, painted button colours |
| Sokoban | levels as text, pushing boxes, squares drawn on `JCanvas` from picture files (`loadImage`, `drawImage`) |
| Hangman | a gallows drawn on `JCanvas`, a keyboard of buttons |
| Calendar | a month grid and date facts from `java.time` |
| Calculator | buttons and the keyboard (key events), a number display |
| TowersOfHanoi | mouse presses on `JCanvas`, a recursive solver that a timer plays, `JSpinner` |
| EightQueens | a board of buttons, backtracking, counting the 92 solutions |
| TypingQuiz | a document listener, timing and mistakes |
| TemperatureConverter | key listeners that keep three text fields in step |
| BMICalculator | a combo box, units, a history list |
| LoanCalculator | a `JTable` filled from a loan formula |
| NumberGuess | `JSpinner`, hints and a history |
| RockPaperScissors | buttons, a score, a history |
| EpochTime | Unix time and `java.time`, both directions |
| JulianDay | spinners that follow each other, Julian day arithmetic |
| AsciiTable | a `JTable` with a filter that works while you type |
| Countdown | a timer, a progress bar and spinners |
| DiceRoller | dice drawn on `JCanvas`, statistics |
| LoginForm | `JPasswordField`, a SHA-256 hash, validation, a limit of attempts |
| Contacts | a console program with `JavaDatabase` (no window) |
| WebApi | a console web application: a page and a JSON API on `JavaWebServer` (no window) |
| AnalogClock | `JCanvas` lines and circles, the time of `java.time.LocalTime` |

{{gallery:apps}}

## Self test

Every application checks itself: `ring TicTacToe.ring --selftest` builds the window, presses its buttons, compares what it shows with what it should show, prints a line for each check and ends with status 0 (all passed) or 1.

```
ring TicTacToe.ring --selftest
```

```
ok   after five moves
ok   X completes the line
ok   New game
3 passed, 0 failed
```

The checks are in the function `selfTest()` at the end of the program: it returns a list of `[name, actual, expected]`. `jAutoClose()` (called before `jMainLoop()`) runs it when the argument `--selftest` or the variable `RINGJAVA_SELFTEST` is present, so the same works in an application of your own, and in a program made by ring2exe. The test `t25_selftest.ring` runs the forty-seven applications this way.
