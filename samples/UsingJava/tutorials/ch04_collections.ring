# Tutorial 4: collections - List, Map, Set, Collections and streams
load "java.ring"

using {
	"java.lang"
	"java.util"
	"java.util.stream"
}

Collections = new Collections
Collectors = new Collectors

# a list: a Ring list goes where Java wants a collection, toList() gives a Ring list back
oNames = new ArrayList(["pear","apple","fig","banana"])
Collections.sort(oNames)
? oNames.toString()
? oNames.@get(0) + " ... " + oNames.@get(oNames.size() - 1)
oNames.add([ :index = 0 , :element = "cherry" ])
? oNames.indexOf("fig")
? oNames.contains("apple")
aNames = oNames.toList()
for cName in aNames
	see cName + " "
next
? ""

# a map: put and get are words of Ring, so they are @put and @get
oAges = new LinkedHashMap
oAges.@put("Ann",31)
oAges.@put("Bob",27)
oAges.@put("Cy",45)
? oAges.@get("Bob")
? oAges.getOrDefault("Dee",0)
aPairs = oAges.toList()
for aPair in aPairs
	? aPair[1] + " is " + aPair[2]
next
? oAges.keySet().toString()

# a set: no duplicates
oSet = new TreeSet([5,1,3,1,5,3])
? oSet.toString()
? oSet.first()

# sorting with a Ring function that Java calls
oNames.sort("xJavaResult = len(aJavaArgs[1]) - len(aJavaArgs[2])")
? oNames.toString()

# streams: filter, map, collect
oNumbers = new ArrayList([1,2,3,4,5,6,7,8,9,10])
? oNumbers.stream().filter("xJavaResult = aJavaArgs[1] % 2 = 0").count()
oSquares = oNumbers.stream().map("xJavaResult = aJavaArgs[1] * aJavaArgs[1]").collect(Collectors.@toList())
? oSquares.toString()
? oNumbers.stream().mapToInt("xJavaResult = aJavaArgs[1]").sum()
