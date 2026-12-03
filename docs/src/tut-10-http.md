---
title: "HTTP"
lead: A web server and a client of the JDK, in one Ring program: the handler is a Ring function.
---

## What you will learn

- `HttpServer` with a Ring function as the handler,
- `HttpClient` with `sendAsync`,
- GET and POST, and a 404 answer,
- why the client must not block the program that serves the handler.

## The program

{{file:samples/UsingJava/tutorials/ch10_http.ring}}

{{output:samples/UsingJava/tutorials/ch10_http.ring}}

## How it works

The server and the client live in the same Ring program. The handler is a Ring function that Java calls for each request, so it runs on the Ring thread. A blocking `send()` would stop that thread and the handler could never run: use `sendAsync` and `jWaitUntil`, which serves the callbacks while it waits.

## Exercises

1. Add a path `/time` that answers with the current time.
2. Send a header and read it in the handler.
3. Count the requests the server got.

## Next

[Hashing and encryption](tut-11-security.html)
