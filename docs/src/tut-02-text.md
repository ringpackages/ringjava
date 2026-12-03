---
title: "Working with text"
lead: Ring has good text functions of its own. This lesson shows what Java adds: String methods, StringBuilder, String.format, regular expressions and Unicode.
---

## What you will learn

- which jobs Ring does by itself and which need Java,
- `String` methods and static helpers,
- `StringBuilder` for long texts,
- regular expressions with `Pattern` and `Matcher`,
- Unicode: Ring text is UTF-8, Java text is UTF-16, and the conversion is automatic.

## The program

{{file:samples/UsingJava/tutorials/ch02_text.ring}}

{{output:samples/UsingJava/tutorials/ch02_text.ring}}

## How it works

A Ring text becomes a Java `String` when it goes to a Java method, and a Java `String` that a method returns is a Ring text. A text is therefore not an object in Ring: use Ring's own `trim()`, `upper()`, `substr()` for the basics. When you need the Java methods of a `String`, create one with `new String("text")`; that object has all of them.

`String.format("%s has %d items", ...)` and `String.join(",", list)` are static helpers: no object is needed. `StringBuilder` grows in place, so use it to build a long text in a loop.

A *regular expression* is a pattern for text. `Pattern.compile("[0-9]+")` makes the pattern, `matcher(text)` searches a text, and `find()` moves from match to match.

## Exercises

1. Find every number in `"3 cats and 12 fish"` with a pattern.
2. Use `String.format` to print `Ann is 31 years old`.
3. Reverse a text with `StringBuilder.reverse()`.

## Next

[Numbers](tut-03-numbers.html)
