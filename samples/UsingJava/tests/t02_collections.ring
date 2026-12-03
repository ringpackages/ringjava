load "testlib.ring"
using {
	"java.lang"
	"java.util"
}

oList = new ArrayList
oList.add("one")
oList.add("two")
oList.add([ :index = 0 , :element = "zero" ])
jtCheck("list size",oList.size(),3)
jtCheck("list get",oList.@get(0),"zero")
jtCheck("list toString",oList.toString(),"[zero, one, two]")
jtCheck("list contains",oList.contains("two"),1)
jtCheck("list indexOf",oList.indexOf("one"),1)
oList.set(1,"ONE")
jtCheck("list set",oList.@get(1),"ONE")
oList.remove(jInt(0))
jtCheck("remove by index",oList.size(),2)
oList.remove("two")
jtCheck("remove by value",oList.toString(),"[ONE]")
jtCheck("list toList",oList.toList(),["ONE"])

# a Ring list becomes a Java collection
oCopy = new ArrayList(["c","a","b"])
(new Collections).sort(oCopy)
jtCheck("sort",oCopy.toString(),"[a, b, c]")
jtCheck("sort toList",oCopy.toList(),["a","b","c"])
jtCheck("max",(new Collections).max(oCopy),"c")

oMap = new HashMap
oMap.@put("a",1)
oMap.@put("b",2)
jtCheck("map get",oMap.@get("b"),2)
jtCheck("map size",oMap.size(),2)
jtCheck("map containsKey",oMap.containsKey("a"),1)
jtCheck("map missing key is null",jIsNull(oMap.@get("zz")),true)
jtCheck("map getOrDefault",oMap.getOrDefault("zz",99),99)
aKeys = oMap.keySet().toList()
jtCheck("keys",len(aKeys),2)
oTree = new TreeMap
oTree.@put("b",2)
oTree.@put("a",1)
jtCheck("treemap order",oTree.firstKey(),"a")
jtCheck("map toList pairs",oTree.toList(),[["a",1],["b",2]])

# iteration
oIt = oList.iterator()
n = 0
while oIt.hasNext()
	oIt.@next()
	n++
end
jtCheck("iterator",n,1)

oSet = new TreeSet
for x in [5,1,3,1,5]
	oSet.add(x)
next
jtCheck("set",oSet.toList(),[1,3,5])

oDeque = new ArrayDeque
oDeque.addFirst(1)
oDeque.addLast(2)
jtCheck("deque",oDeque.pollFirst(),1)

jtCheck("Arrays.asList",(new Arrays).asList(["x","y"]).size(),2)
jtCheck("List.of",(new List).@of(["p","q","r"]).size(),3)

jtSummary()
