load "testlib.ring"
using {
	"java.lang"
	"java.util"
}

# Ring objects own their Java objects: when the Ring object is dropped, the Java object is released
jGC()
nBefore = jHandles()
for i = 1 to 3000
	oSB = new StringBuilder("x")
	oSB.append("y")
next
oSB = ""
jGC()
nAfter = jHandles()
jtCheck("no leak",nAfter - nBefore < 10,true)

# objects held in lists are released with the list
aObjects = []
for i = 1 to 100
	aObjects + new ArrayList
next
jtCheck("held objects",jHandles() - nBefore >= 100,true)
aObjects = []
jGC()
jtCheck("released after the list",jHandles() - nBefore < 10,true)

# explicit release
oBig = new ArrayList
n1 = jHandles()
oBig.javaRelease()
jGC()
jtCheck("javaRelease",jHandles() < n1,true)

# a long loop of calls
oMap = new HashMap
for i = 1 to 2000
	oMap.@put("k" + i,i)
next
jtCheck("many calls",oMap.size(),2000)
jtCheck("many calls value",oMap.@get("k1999"),1999)

jtSummary()
