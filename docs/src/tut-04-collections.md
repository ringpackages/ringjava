---
title: "Collections and streams"
lead: Lists, maps and sets of Java, sorting with a Ring function, and streams that filter, map and collect.
---

## What you will learn

- `ArrayList`, `HashMap`, `TreeSet` and `Collections`,
- a Ring list where Java wants a collection, and `toList()` for the way back,
- `@put` and `@get`: `put` and `get` are words of Ring,
- streams: filter, map, collect.

## The program

{{file:samples/UsingJava/tutorials/ch04_collections.ring}}

{{output:samples/UsingJava/tutorials/ch04_collections.ring}}

## How it works

A Ring list goes where a Java `Collection` is expected, and `toList()` turns a Java collection into a Ring list. `put` and `get` are keywords of Ring, so the methods of a Java `Map` are written `@put` and `@get`; the same `@` prefix is used for every Java name that is a word of Ring.

A text can be code: `oNames.sort("xJavaResult = len(aJavaArgs[1]) - len(aJavaArgs[2])")` runs that Ring code for each comparison (a text that is the name of a Ring function works too). A stream pipeline (`filter`, `map`, `collect`) takes Ring code or function names in the same way.

## Exercises

1. Count how often each word occurs in a list, using a `HashMap`.
2. Sort the words by their last letter.
3. Keep only the numbers above 10 with a stream.

## Next

[Dates and times](tut-05-dates.html)
