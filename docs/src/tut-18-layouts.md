---
title: "Layouts"
lead: Tabs, a split pane, a grid of buttons and a table.
---

## What you will learn

- `JTabbedPane`, `JSplitPane`, `GridLayout`,
- `JTable` with a model,
- selecting in a list to change another control.

## The program

{{file:samples/UsingJava/tutorials/ch18_layouts.ring}}

![Three tabs](img/shots/tut-ch18_layouts.png "ch18_layouts.ring")

## How it works

A *layout* decides where the controls go. `BorderLayout` has five areas, `GridLayout` is rows and columns, and a split pane divides the space between two components. A table gets its rows from a `DefaultTableModel`; add a row with `addRow`.

## Exercises

1. Add a fourth tab.
2. Sort the table by a column (`setAutoCreateRowSorter(true)`).
3. Put the list and the table in a split pane.

## Next

[Menus and dialogs](tut-19-menus-dialogs.html)
