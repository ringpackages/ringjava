# Threads: Java threads call Ring callbacks while the program waits in jJoin(), jSleep() or jPump()
load "../../../bin/load/java.ring"

using {
	"java.lang"
	"java.util.concurrent"
	"java.util.concurrent.atomic"
}

oCounter = new AtomicInteger(0)

aThreads = []
for i = 1 to 3
	oThread = new Thread(jCallback("work"))
	oThread.start()
	aThreads + oThread
next

for oThread in aThreads
	jJoin(oThread)
next
? "counter = " + oCounter.@get()            # 3

# an executor with a pool of threads
oPool = (new Executors).newFixedThreadPool(2)
oFuture = oPool.submit("compute")
jWaitUntil("futureDone",5000)
? "future = " + oFuture.@get(NULL)
oPool.shutdown()

func work aArgs
	oCounter.incrementAndGet()

func compute aArgs
	return 6 * 7

func futureDone
	return oFuture.isDone()
