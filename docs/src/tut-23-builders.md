---
title: "Window builders"
lead: A form with a menu in a few lines: jWindow, jForm, jBorder, jRow and jMenuBar.
---

## What you will learn

- `jWindow`, `jShow` and `jMainLoop`,
- controls with a handler: `jField`, `jCombo`, `jCheck`, `jButton`,
- layouts: `jForm`, `jColumn`, `jRow`, `jBorder`, `jPad`,
- a menu bar with a shortcut.

## The program

{{file:samples/UsingJava/tutorials/ch23_builders.ring}}

![The greeting form](img/shots/tut-ch23_builders.png "ch23_builders.ring")

## How it works

The builders return the objects of Swing, so `oName.getText(NULL)` and every other method still work. A handler is the name of a Ring function; here one function serves the field, the combo box, the check box, the button and the menu item. The program needs no `using { }`: the builders load Swing and switch the program to GUI mode. See [Window builders](builders.html) for the list.

## Exercises

1. Add a slider for the size of the greeting.
2. Put the controls in a `jGrid` instead of a `jForm`.
3. Add a menu item that clears the name.

## Next

[A database with JavaDatabase](tut-24-javadatabase.html)
