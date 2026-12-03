---
title: "A JSON API"
lead: A server that answers with JSON and a client that reads it with Jackson, in one program.
---

## What you will learn

- routes that answer with `jWebJson`,
- a `404` answer that is JSON too,
- `jHttpGet` and Jackson's `readTree` to read what the server said.

## The program

{{file:samples/UsingJava/tutorials/ch28_json_api.ring}}

{{output:samples/UsingJava/tutorials/ch28_json_api.ring}}

## How it works

`jWebJson` turns a list of `[name, value]` pairs into a JSON object and any other list into an array, so the same Ring lists describe the data on both sides. Jackson is used only by the client, to read the answer; the server needs no package. The first run downloads the Jackson jars from Maven Central.

## Exercises

1. Add a route that creates a book with a POST.
2. Print the books sorted by year with `jQuery`.
3. Read the answer with Jackson's `at("/books/0/title")`.

## Next

[Applications](applications.html)
