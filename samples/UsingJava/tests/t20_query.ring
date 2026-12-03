load "testlib.ring"
aCollected = []
# jQuery: the fluent query on a Ring list or on a Java collection (libraries/javalib/query.ring)
using {
	"java.lang"
	"java.util"
	"java.math"
}

aSales = [120,45,300,15,210,99,81]

# filter, sort, limit
jtCheck("filter and sortByDesc and limit",jQuery(aSales).filter("x >= 100").sortByDesc("x").limit(2).toList(),[300,210])
jtCheck("filter with a function",jQuery(aSales).filter("isSmall").toList(),[45,15,99,81])
jtCheck("map",jQuery([1,2,3]).map("x * x").toList(),[1,4,9])
jtCheck("map with return",jQuery([1,2,3]).map("return x + 10").toList(),[11,12,13])
jtCheck("the source is not changed",aSales,[120,45,300,15,210,99,81])
jtCheck("sorted",jQuery([3,1,2]).sorted().toList(),[1,2,3])
jtCheck("sorted texts",jQuery(["pear","Apple","fig"]).sorted().toList(),["Apple","fig","pear"])
jtCheck("sortBy",jQuery(["ccc","a","bb"]).sortBy("len(x)").toList(),["a","bb","ccc"])
jtCheck("sortBy is stable",jQuery(["bb","aa","c","dd","b"]).sortBy("len(x)").toList(),["c","b","bb","aa","dd"])
jtCheck("thenBy",jQuery(["bb","aa","c","dd","b"]).sortBy("len(x)").thenBy("x").toList(),["b","c","aa","bb","dd"])
jtCheck("thenByDesc",jQuery(["bb","aa","c","dd","b"]).sortBy("len(x)").thenByDesc("x").toList(),["c","b","dd","bb","aa"])
jtCheck("reverse",jQuery([1,2,3]).reverse().toList(),[3,2,1])
jtCheck("skip and limit",jQuery(jRange(1,10)).skip(3).limit(4).toList(),[4,5,6,7])
jtCheck("limit more than there is",jQuery([1,2]).limit(9).toList(),[1,2])
jtCheck("takeWhile",jQuery([1,2,3,10,1]).takeWhile("x < 5").toList(),[1,2,3])
jtCheck("dropWhile",jQuery([1,2,3,10,1]).dropWhile("x < 5").toList(),[10,1])
jtCheck("jRange up",jRange(1,4),[1,2,3,4])
jtCheck("jRange down",jRange(3,1),[3,2,1])

# sets
jtCheck("distinct",jQuery([1,2,1,3,2,"a","a"]).distinct().toList(),[1,2,3,"a"])
jtCheck("distinct with an empty text",jQuery(["","a","","b"]).distinct().toList(),["","a","b"])
jtCheck("concat",jQuery([1,2]).concat([3]).toList(),[1,2,3])
jtCheck("union",jQuery([1,2,3]).union([3,4,1]).toList(),[1,2,3,4])
jtCheck("intersect",jQuery([1,2,3,3]).intersect([3,1,9]).toList(),[1,3])
jtCheck("except",jQuery([1,2,3,3,4]).except([3]).toList(),[1,2,4])
jtCheck("a query as a source",jQuery(jQuery([1,2,3]).filter("x > 1")).map("x * 10").toList(),[20,30])

# groups, maps, flat maps
aGroups = jQuery(["apple","avocado","banana","blueberry","cherry"]).groupBy("left(x,1)").toList()
jtCheck("groupBy keys",jQuery(aGroups).map("x[1]").toList(),["a","b","c"])
jtCheck("groupBy items",aGroups[2][2],["banana","blueberry"])
jtCheck("flatMap",jQuery([[1,2],[3],[]]).flatMap("x").toList(),[1,2,3])
aMap = jQuery(["a","bb","cc"]).toMap("len(x)","upper(x)")
jtCheck("toMap",aMap,[[1,"A"],[2,"CC"]])
jtCheck("toMap with the items as values",jQuery(["a","bb"]).toMap("len(x)",""),[[1,"a"],[2,"bb"]])

# results
jtCheck("count",jQuery(aSales).count(),7)
jtCheck("countWhere",jQuery(aSales).countWhere("x > 100"),3)
jtCheck("isEmpty",jQuery([]).isEmpty(),true)
jtCheck("anyMatch",jQuery(aSales).anyMatch("x = 300"),true)
jtCheck("anyMatch no",jQuery(aSales).anyMatch("x = 1"),false)
jtCheck("allMatch",jQuery(aSales).allMatch("x > 10"),true)
jtCheck("allMatch of nothing",jQuery([]).allMatch("x > 10"),true)
jtCheck("noneMatch",jQuery(aSales).noneMatch("x > 1000"),true)
jtCheck("contains",jQuery(aSales).contains(99),true)
jtCheck("contains no",jQuery(aSales).contains(98),false)
jtCheck("first",jQuery(aSales).first(),120)
jtCheck("firstWhere",jQuery(aSales).firstWhere("x < 50"),45)
jtCheck("firstOr",jQuery([]).firstOr("none"),"none")
jtCheck("last",jQuery(aSales).last(),81)
jtCheck("elementAt",jQuery(aSales).elementAt(3),300)
jtCheck("sum",jQuery(aSales).sum(""),870)
jtCheck("sum of a selection",jQuery(["a","bb","ccc"]).sum("len(x)"),6)
jtCheck("average",jQuery([1,2,3,4]).average(""),2.5)
jtCheck("min",jQuery(aSales).min(""),15)
jtCheck("max",jQuery(aSales).max(""),300)
jtCheck("min of texts",jQuery(["pear","apple"]).min(""),"apple")
jtCheck("max of a selection",jQuery(["a","bbb","cc"]).max("len(x)"),3)
jtCheck("reduce",jQuery([1,2,3,4]).reduce(0,"x + y"),10)
jtCheck("reduce with a text",jQuery(["a","b","c"]).reduce("","x + y"),"abc")
jtCheck("join",jQuery([1,2,3]).join(", "),"1, 2, 3")
jtCheck("each",forEachTest(),[2,4,6])

# errors
jtRaises('jQuery([]).first()',"no items")
jtRaises('jQuery([]).average("")',"no items")
jtRaises('jQuery([1]).elementAt(5)',"not in the query")
jtRaises('jQuery([1]).thenBy("x")',"after sortBy")
jtRaises('jQuery(5)',"Ring list")
jtRaises('jQuery([1]).filter(5)',"Ring code as text")

# Java collections, arrays, maps, streams as sources
oList = new ArrayList
oList.add("pear")
oList.add("fig")
oList.add("apple")
jtCheck("a Java list as a source",jQuery(oList).sortBy("len(x)").toList(),["fig","pear","apple"])
jtCheck("a Java list, Java strings are Ring text",jQuery(oList).map("len(x)").toList(),[4,3,5])
oSet = new TreeSet
oSet.add("b")
oSet.add("a")
jtCheck("a TreeSet",jQuery(oSet).toList(),["a","b"])
oMap = new TreeMap
oMap.@put("x",1)
oMap.@put("y",2)
jtCheck("a map has [key, value] pairs",jQuery(oMap).map("x[1] + x[2]").toList(),["x1","y2"])
oText = new String("hello")
oChars = oText.toCharArray()
jtCheck("a Java array",jQuery(oChars).count(),5)
jtCheck("a stream",jQuery(oList.stream()).filter("len(x) = 4").toList(),["pear"])
oJava = jQuery([3,1,2]).sorted().toJava()
jtCheck("toJava gives a Java list",oJava.toString(),"[1, 2, 3]")

# Java objects: equals, hashCode and compareTo
oA = new StringBuilder("same")
oB = new ArrayList
oB.add(1)
oC = new ArrayList
oC.add(1)
jtCheck("distinct of objects uses equals",jQuery([oB,oC,oA]).distinct().count(),2)
jtCheck("contains an equal object",jQuery([oB]).contains(oC),true)
oD1 = new BigInteger("30")
oD2 = new BigInteger("10")
jtCheck("sorted objects use compareTo",jQuery([oD1,oD2]).sorted().map("x.intValue()").toList(),[10,30])

# the code is made once for each text
jQuery([1,2]).filter("x > 5").toList()
nBefore = len(aJavaLambdaKeys)
jQuery([1,2]).filter("x > 5").toList()
jQuery([1,2]).filter("x > 5").toList()
jtCheck("one function for the same code",len(aJavaLambdaKeys),nBefore)

# a bigger list is sorted correctly and in a reasonable time
aBig = []
for n = 1 to 2000
	aBig + ((n * 7919) % 2003)
next
aSortedBig = jQuery(aBig).sorted().toList()
lOrdered = true
for n = 2 to len(aSortedBig)
	if aSortedBig[n - 1] > aSortedBig[n]
		lOrdered = false
	ok
next
jtCheck("2000 numbers sorted",lOrdered,true)
jtCheck("the same count",len(aSortedBig),2000)

jtSummary()

func isSmall x
	return x < 100

func forEachTest
	aCollected = []
	jQuery([1,2,3]).each("collect(x)")
	return aCollected

func collect x
	aCollected + (x * 2)
