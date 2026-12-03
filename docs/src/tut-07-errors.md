---
title: "When things go wrong"
lead: A Java exception becomes a Ring error. Catch it with try, ask for the exception object, and validate before the call.
---

## What you will learn

- `try ... catch` around a Java call,
- `jLastException()` and the class of the exception,
- null values and `jIsNull()`,
- a Ring error inside a callback.

## The program

{{file:samples/UsingJava/tutorials/ch07_errors.ring}}

{{output:samples/UsingJava/tutorials/ch07_errors.ring}}

## How it works

When a Java method throws, the Ring program stops with the text of the exception, unless the call is inside `try`. `jLastException()` returns the exception as an object: ask for `getClass().getName()` or `getMessage()`. A method that returns `null` gives a value that `jIsNull()` recognises.

## Exercises

1. Parse `"12x"` with `Integer.parseInt` and print a friendly message.
2. Open a file that does not exist and print the exception class.
3. Write a function that returns a default when the exception happens.

## Next

[Ring code that Java runs](tut-08-callbacks.html)
