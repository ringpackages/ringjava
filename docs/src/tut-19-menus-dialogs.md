---
title: "Menus and dialogs"
lead: A menu bar, a message box, a question and an input box.
---

## What you will learn

- `JMenuBar`, `JMenu`, `JMenuItem`,
- `JOptionPane` dialogs,
- how a modal dialog and the events work together.

## The program

{{file:samples/UsingJava/tutorials/ch19_menus_dialogs.ring}}

![A window with a menu bar](img/shots/tut-ch19_menus_dialogs.png "ch19_menus_dialogs.ring")

## How it works

A dialog is modal: the Ring program waits inside it, and its timers and events keep running. The program closes its own dialogs after a moment so that it can run without a person; a real program does not need that.

## Exercises

1. Ask for confirmation before the Exit item closes the window.
2. Add a shortcut key to an item.
3. Show the answer of an input box in a label.

## Next

[Drawing and images](tut-20-painting.html)
