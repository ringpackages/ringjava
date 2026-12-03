---
title: "Ring code that Java runs"
lead: Where Java expects a function or a listener, write the name of a Ring function, or a piece of Ring code.
---

## What you will learn

- a text as a function name or as Ring code,
- `aJavaArgs`, `xJavaResult` and `cJavaMethod`,
- `forEach`, streams and a `Comparator`,
- a `Supplier` that returns a value to Java.

## The program

{{file:samples/UsingJava/tutorials/ch08_callbacks.ring}}

{{output:samples/UsingJava/tutorials/ch08_callbacks.ring}}

## How it works

Where Java wants a functional interface (a `Runnable`, a `Comparator`, a `Function`...), write the name of a Ring function as a text: Java calls it. The arguments are in `aJavaArgs` (or the first parameter), the value for Java is returned, and `cJavaMethod` tells which method was called when one function serves an interface with several. A text with Ring code is run, and it sets `xJavaResult`.

## Exercises

1. Sort a list of words by length with a Ring function.
2. Use `forEach` to print the squares of a list.
3. Make a `Supplier` that returns a counter.

## Next

[Threads](tut-09-threads.html)
