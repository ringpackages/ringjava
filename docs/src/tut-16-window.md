---
title: "A first window"
lead: A JFrame with a label, a text field and a button: layout and events.
---

## What you will learn

- `using { "javax.swing" }`, which switches the program to GUI mode,
- `JFrame`, `BorderLayout`, `JPanel`,
- events: the name of a Ring function is a listener,
- `jMainLoop()`.

## The program

{{file:samples/UsingJava/tutorials/ch16_window.ring}}

![The window of the first program](img/shots/tut-ch16_window.png "ch16_window.ring")

![After a name and a click](img/shots/tut-ch16_window-greeted.png "ch16_window.ring: greeted")

## How it works

`using { "javax.swing" }` makes the classes available and prepares the GUI: Swing calls run on the event thread, and the events (Ring functions) run on the Ring thread inside `jMainLoop()`, which ends when the last window closes. A function that is the listener gets the Java event in `aArgs[1]`.

## Exercises

1. Make the Enter key in the field do the same as the button.
2. Show the number of greetings in the title.
3. Add a Clear button.

## Next

[Controls](tut-17-controls.html)
