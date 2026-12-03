load "testlib.ring"
using {
	"java.lang"
	"java.util"
	"java.util.function"
	"java.util.concurrent"
	"java.util.stream"
}

cDone = ""
oFuture = ""

# a Comparator written in Ring (a function that gets the Java arguments)
oList = new ArrayList(["pear","fig","banana","apple"])
oList.sort(jCallback("byLength"))
jtCheck("comparator",oList.toList(),["fig","pear","apple","banana"])

# Ring code as a callback: aJavaArgs, cJavaMethod, xJavaResult
oList2 = new ArrayList([3,1,2])
oList2.sort(jCallback("xJavaResult = aJavaArgs[2] - aJavaArgs[1]"))
jtCheck("code callback",oList2.toList(),[3,2,1])

# Function / Predicate / lambdas of streams
oStream = (new Arrays).asList([1,2,3,4,5,6]).stream()
oEven = oStream.filter(jCallback("isEven"))
oSquares = oEven.map(jCallback("square"))
jtCheck("stream filter map",oSquares.toList(),[4,16,36])

# a Runnable on another thread: the callback runs in jJoin()
oT = new Thread(jCallback("onRun"))
oT.start()
jJoin(oT)
jtCheck("thread callback",cDone,"done by thread")

# the method name and the other arguments
oSupplier = jCallback("whoAmI")
oOpt = (new Optional).ofNullable("x")
jtCheck("orElseGet",oOpt.orElseGet(oSupplier),"x")
jtCheck("orElseGet empty",(new Optional).empty().orElseGet(oSupplier),"get")

# an error in a callback is a Java exception
try
	oList.sort(jCallback("failing"))
	jtCheck("callback error raised",0,1)
catch
	jtCheck("callback error",substr(cCatchError,"boom") > 0,true)
done

# threads and an executor
oPool = (new Executors).newFixedThreadPool(2)
oFuture = oPool.submit(jCallback("compute"))
nWait = 0
jWaitUntil("futureDone",5000)
jtCheck("future value",oFuture.@get(NULL),42)
oPool.shutdown()

jtSummary()

func byLength aArgs
	return len(aArgs[1]) - len(aArgs[2])

func isEven aArgs
	return aArgs[1] % 2 = 0

func square aArgs
	return aArgs[1] * aArgs[1]

func onRun aArgs
	cDone = "done by thread"

func whoAmI aArgs
	return cJavaMethod

func failing aArgs
	raise("boom")

func compute aArgs
	return 42

func futureDone
	return oFuture.isDone()
