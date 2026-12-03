# Ring code that Java runs: a Comparator, a Predicate and a Function written as Ring functions
load "java.ring"

using {
	"java.util"
	"java.util.function"
}

oNames = new ArrayList(["Mahmoud","Ali","Fatima","Sam"])
oNames.sort(jCallback("byLength"))
? oNames.toString()                         # [Ali, Sam, Fatima, Mahmoud]

# Ring code in a text: aJavaArgs has the arguments of Java, xJavaResult is the answer
oNames.sort(jCallback("xJavaResult = len(aJavaArgs[2]) - len(aJavaArgs[1])"))
? oNames.toString()                         # the longest first

# a stream with Ring functions
oStream = oNames.stream()
? oStream.filter(jCallback("startsWithA")).count()    # names that start with A

oSquares = (new Arrays).asList([1,2,3,4]).stream().map(jCallback("square"))
? oSquares.toList()                         # [1, 4, 9, 16]

func byLength aArgs
	return len(aArgs[1]) - len(aArgs[2])

func startsWithA aArgs
	return left(aArgs[1],1) = "A"

func square aArgs
	return aArgs[1] * aArgs[1]
