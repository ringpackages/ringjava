# Lists, maps and sets of java.util
load "java.ring"

using {
	"java.lang"
	"java.util"
}

oList = new ArrayList
oList.add("pear")
oList.add("apple")
oList.add("fig")
(new Collections).sort(oList)
? oList.toString()                          # [apple, fig, pear]
? oList.@get(0)                             # apple: get is a word of Ring, so the method is @get
? oList.size()
? oList.toList()                            # a Ring list

oMap = new HashMap
oMap.@put("one",1)
oMap.@put("two",2)
? oMap.@get("two")                          # 2
? oMap.containsKey("one")                   # 1
aPairs = oMap.toList()                  # a list of [key, value]
for aPair in aPairs
	? aPair[1] + " = " + aPair[2]
next

oSet = new TreeSet([5,1,3,1,5])             # a Ring list becomes a Java collection
? oSet.toString()                           # [1, 3, 5]

# an object can be used in a for loop with toList()
aLetters = new ArrayList(["x","y"]).toList()
for x in aLetters
	? x
next
