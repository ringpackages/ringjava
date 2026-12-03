load "testlib.ring"
# the caches and the shortcuts that make calls fast must not change what a call does
using {
	"java.util"
	"java.lang"
}

# --- the choice of the method is remembered per kind of values: the same call with other kinds picks another method
for nRound = 1 to 3
	jtCheck("abs of a whole number " + nRound,Math.abs(-5),5)
	jtCheck("abs of a fraction " + nRound,Math.abs(-5.5),5.5)
	jtCheck("max of whole numbers " + nRound,Math.max(3,9),9)
	jtCheck("max of fractions " + nRound,Math.max(2.5,1.5),2.5)
next
jtCheck("valueOf a number",String.valueOf(42),"42")
jtCheck("valueOf a text",String.valueOf("x"),"x")
oList = new ArrayList
for nI = 1 to 5
	oList.add(nI * 10)
next
oList.remove(1)                      # remove by position: the number is an index (the call with an object is another overload)
jtCheck("size after remove",oList.size(),4)
oSB = new StringBuilder
oSB.append("a")
oSB.append(7)
oSB.append("")
oSB.append(2.5)
jtCheck("append of texts and numbers",oSB.toString(),"a72.5")

# --- an enum parameter is chosen by the text
oUnit = jStatic("java.util.concurrent.TimeUnit","valueOf",["SECONDS"])
jtCheck("enum by name",oUnit.toString(),"SECONDS")
jtCheck("enum by name, another value",jStatic("java.util.concurrent.TimeUnit","valueOf",["MINUTES"]).toString(),"MINUTES")

# --- objects that come back are copies of one prototype: each has its own handle, and it is released when the last copy is gone
oOuter = new ArrayList
oOuter.add(new StringBuilder("one"))
oOuter.add(new StringBuilder("two"))
oFirst = oOuter.@get(0)
oSecond = oOuter.@get(1)
jtCheck("first object",oFirst.toString(),"one")
jtCheck("second object",oSecond.toString(),"two")
oFirst.append("!")
jtCheck("the object is the one of the list",oOuter.@get(0).toString(),"one!")
jtCheck("another object is not changed",oSecond.toString(),"two")
jHandles()
nBefore = jHandles()
for nI = 1 to 500
	oTemp = oOuter.@get(0)
next
oTemp = ""
jGC()
jtCheck("the objects that were dropped are released",jHandles() <= nBefore + 2,true)

# --- the default object of new X is made when it is needed (or never)
for nI = 1 to 200
	oNever = new ArrayList
next
oNever = ""
oNew = new ArrayList
oNew.add("x")
jtCheck("a default object that is used",oNew.size(),1)
oSized = new ArrayList(50)
oSized.add("y")
jtCheck("new with a value",oSized.size(),1)
oPair = new HashMap
oPair.@put("k","v")
jtCheck("a default map",oPair.size(),1)
oNew2 = new ArrayList
oNew3 = new ArrayList
oNew3.add(1)
oNew2.add(2)
oNew2.add(3)
jtCheck("two default objects, used in another order",oNew2.size() * 10 + oNew3.size(),21)
jGC()
jtCheck("the deferred objects are released",jHandles() < 40,true)

# --- the constructor is remembered per kind of values too
jtCheck("new StringBuilder with a text",(new StringBuilder("abc")).toString(),"abc")
jtCheck("new StringBuilder with a size",(new StringBuilder(10)).length(),0)
jtCheck("new StringBuilder with a text again",(new StringBuilder("de")).toString(),"de")

# --- a failing constructor still gives its error
lCaught = false
try
	oBad = new ArrayList(-1)
	oBad.size()
catch
	lCaught = true
done
jtCheck("a constructor that fails",lCaught,true)
jtSummary()
