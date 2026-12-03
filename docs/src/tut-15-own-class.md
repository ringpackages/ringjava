---
title: "Your own Java class"
lead: Write a Java class, compile it from Ring with the compiler in the JDK, and use it like any other class.
---

## What you will learn

- the `javax.tools` compiler,
- adding a folder to the class path with `jClasspath`,
- using the new class, and a nested interface with a Ring function as the callback.

## The program

{{file:samples/UsingJava/tutorials/ch15_own_class.ring}}

{{output:samples/UsingJava/tutorials/ch15_own_class.ring}}

## How it works

The program writes the source of a class to a file and compiles it with `ToolProvider.getSystemJavaCompiler()`: a JDK is needed, not only a JRE. `jClasspath` adds the folder of the classes, and `jNew("demo.Greeter", ["Ring"])` creates an object of the new class like one of any other Java class.

## Exercises

1. Add a method that takes a list.
2. Add a second interface and implement it with a Ring function.
3. Put the compiled class in a jar and load the jar.

## Next

[A first window](tut-16-window.html)
