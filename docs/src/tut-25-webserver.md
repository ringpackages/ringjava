---
title: "A web server"
lead: JavaWebServer answers requests with Ring functions; jHttpGet and jHttpPost call it from the same program.
---

## What you will learn

- routes with `onGet`, `onPost` and a part `:name`,
- the request: `param`, `query`, `body`,
- the answer: a text, `[status, type, text]` or `jWebJson`,
- a client that waits while the handlers run.

## The program

{{file:samples/UsingJava/tutorials/ch25_webserver.ring}}

{{output:samples/UsingJava/tutorials/ch25_webserver.ring}}

## How it works

The server of the JDK runs on its own threads, but the handlers are Ring functions that run on the Ring thread, when the program waits. `jHttpGet` waits in the way that lets them run, so a server and its client can live in one program. A program that only serves calls `oServer.run()`. See [Web server](web.html).

## Exercises

1. Add a route that returns the time as JSON.
2. Keep a counter in a global variable and show it on `/`.
3. Add a `notFound` handler with a nicer page.

## Next

[A CSV report](tut-26-csv-report.html)
