---
title: "Threads"
lead: Java threads, executors and futures, with Ring functions that run while the program waits.
---

## What you will learn

- `new Thread` with a Ring function, and `jJoin`,
- an `ExecutorService`, `Callable` and `Future`,
- atomic values,
- `jWaitUntil` to wait while callbacks are served.

## The program

{{file:samples/UsingJava/tutorials/ch09_threads.ring}}

{{output:samples/UsingJava/tutorials/ch09_threads.ring}}

## How it works

The Ring program is single-threaded: Ring functions called by other Java threads are queued and run on the Ring thread when the program waits (`jJoin`, `jWaitUntil` or `jMainLoop`). A `get()` on a future would block the program that has to run the callback, so the lesson waits with `jWaitUntil`. That means no data of the program is shared between two threads at once. Values shared with pure Java threads (counters) use atomic classes.

## Exercises

1. Run five tasks in a pool of two threads and print which finishes first.
2. Add 1000 to an `AtomicInteger` from four threads.
3. Wait until a flag is set with `jWaitUntil`.

## Next

[HTTP](tut-10-http.html)
