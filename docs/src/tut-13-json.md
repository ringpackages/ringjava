---
title: "JSON with Jackson"
lead: A package of Maven Central used from Ring: read a tree, find a path, write and pretty print.
---

## What you will learn

- `jMavenClasses` to download a package and make its Ring classes,
- `ObjectMapper`, `readTree` and a JSON path,
- writing JSON from a Map or a list,
- pretty printing.

## The program

{{file:samples/UsingJava/tutorials/ch13_json.ring}}

{{output:samples/UsingJava/tutorials/ch13_json.ring}}

## How it works

`jMavenClasses` downloads the package with what it needs and generates the Ring classes of the packages you name, so `ObjectMapper` works like a class of the JDK. Nodes of the tree have `get`, `path` and `asText`; `at("/a/b")` finds a value deep in the tree.

## Exercises

1. Read a JSON text with a list and sum its numbers.
2. Convert a Ring list of lists to JSON.
3. Print only the keys of an object.

## Next

[HTML with jsoup](tut-14-html.html)
