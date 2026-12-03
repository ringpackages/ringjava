---
title: "Controls"
lead: Check boxes, radio buttons, a combo box, a slider, a spinner, a list and a progress bar.
---

## What you will learn

- the common Swing controls,
- one function for several kinds of events,
- reading the state of a control.

## The program

{{file:samples/UsingJava/tutorials/ch17_controls.ring}}

![Controls of Swing](img/shots/tut-ch17_controls.png "ch17_controls.ring")

## How it works

Each control has a `set...` and a `get...`/`is...` method for its state and a listener for its change (`addChangeListener`, `addActionListener`, `addItemListener`). `cJavaMethod` tells which listener method was called when one function serves a listener with several.

## Exercises

1. Show the value of the slider in a label.
2. Disable a button until a check box is checked.
3. Fill the combo box from a Ring list.

## Next

[Layouts](tut-18-layouts.html)
