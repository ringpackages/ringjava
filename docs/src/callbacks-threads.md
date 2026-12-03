---
title: Callbacks and threads
---

## Ring code that Java runs

Where a Java method wants an interface (`Runnable`, `Comparator`, `Function`, `Predicate`, `ActionListener`, your own interface), pass `jCallback(...)`:

```ring
oList.sort(jCallback("byLength"))

func byLength aArgs
	return len(aArgs[1]) - len(aArgs[2])
```

`jCallback("name")` names a Ring function. Java calls it with **one** list: the arguments of the Java method. The value it returns is the Java result
(converted to the return type; for a `void` method it is ignored). The global `cJavaMethod` has the name of the Java method that was called (an interface with several
methods calls the same function, one call for each method).

`jCallback` with Ring code (not a function name) runs the code with `aJavaArgs`, `cJavaMethod` and `xJavaResult`:

```ring
oList.sort(jCallback("xJavaResult = aJavaArgs[2] - aJavaArgs[1]"))
```

Objects that Java passes (an `ActionEvent`...) arrive as Ring objects of their classes. A Ring error in a callback becomes a Java `RuntimeException` (the message has the text of the Ring error), so it reaches the Ring program as a Java exception.
Default methods of the interface (`Comparator.reversed`) run in Java; use `jCallbackAll` to route them to the Ring function too.

## Threads

The Ring program runs on one thread and Ring is not thread safe. When Java calls a Ring callback:

- **from inside a call of the Ring program** (`list.sort(...)`, `stream.map(...)`): it runs at once;
- **from another Java thread**: the request waits until the Ring program runs `jPump(n)` (or `jSleep`, `jJoin`, `jWaitUntil`). The Java thread waits for the
  result. After `jCallbackTimeout` (30 seconds) it gets an error.

```ring
oThread = new Thread(jCallback("work"))
oThread.start()
jJoin(oThread)                       # not oThread.join(NULL): that blocks the Ring program and the callback could never run

oFuture = oPool.submit(jCallback("compute"))
jWaitUntil("futureDone",5000)        # a Ring function that returns true when it is done
? oFuture.@get()
```

Blocking calls of Java (`Thread.join`, `Future.get`, `CountDownLatch.await`, `Thread.sleep`) block the Ring program. When no thread needs a callback they are fine; when one
does, use the helpers above or poll (`isDone()`, `isAlive()`, `getCount()`).

Windows and event handlers of Swing run on the event thread of Java (another thread): the Ring program keeps the application alive with a loop that pumps,
`while oFrame.isVisible() jPump(20) end` (the event loop helpers are part of the next step of the project).
