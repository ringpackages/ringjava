---
title: "A first look"
lead: A Java class is a Ring class. This lesson calls static methods, creates objects, chains calls and asks which Java is running.
---

## What you will learn

- how a Java class becomes a Ring class with the same name,
- static methods and constants, called on the class name,
- calling a method on the object that another method returned,
- `System.out` and the Java version of the program.

## The program

{{file:samples/UsingJava/tutorials/ch01_first_look.ring}}

{{output:samples/UsingJava/tutorials/ch01_first_look.ring}}

## How it works

### Classes and objects

`using { "java.util" }` makes the classes of a package available by their short names. `new ArrayList` creates a Java object; its methods are called like the methods of a Ring object. The classes of `java.lang` (`System`, `Math`, `Integer`...) are ready-made objects: write `Math.max(3,9)`, no `new` needed.

### Static members

A *static* method belongs to the class, not to an object: `Integer.parseInt("42")`. A constant such as `Integer.MAX_VALUE` is read the same way.

### Chaining

A method that returns an object lets you call the next method on it: `System.getProperty("java.version")` gives a text, and `Instant.now().toString()` gives an object and then a text.

## Exercises

1. Print `Math.sqrt(2)`, `Math.PI` and `Math.pow(2,10)`.
2. Print the name of your operating system (`System.getProperty("os.name")`).
3. Create a `StringBuilder`, append two texts and print the result.

## Next

[Working with text](tut-02-text.html)
