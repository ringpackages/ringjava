---
title: "Files and folders"
lead: Read and write text files, append, list a folder, copy, move and delete with java.nio.file.
---

## What you will learn

- `Files.writeString`, `Files.readString` and appending with options,
- creating a folder with files and listing it,
- copying, moving and deleting,
- the older `PrintWriter` and `BufferedReader`.

## The program

{{file:samples/UsingJava/tutorials/ch06_files.ring}}

{{output:samples/UsingJava/tutorials/ch06_files.ring}}

## How it works

A `Path` names a file; `Files` has the methods that work on it. The options of a Java method (`StandardOpenOption.APPEND`) are enum values, and a Java array is made with `jArray("type", items)`. The program deletes everything it made at the end.

## Exercises

1. Count the lines of a text file.
2. Copy a file to a new name and compare their sizes.
3. List the files of a folder, biggest first.

## Next

[When things go wrong](tut-07-errors.html)
