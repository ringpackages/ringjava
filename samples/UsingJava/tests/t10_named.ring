load "testlib.ring"
using {
	"java.lang"
	"java.util"
	"java.math"
}

# the parameters as a list of key/value pairs: oObject.method([ :name = value, ... ])
oList = new ArrayList
oList.add("a")
oList.add_2(0,"b")
oList.add_1([ :index = 0 , :element = "x" ])
jtCheck("add by names",oList.toString(),"[x, b, a]")
oList.add_1([ :element = "z" , :index = 3 ])
jtCheck("names in any order",oList.toString(),"[x, b, a, z]")
oList.add([ :e = "q" ])
jtCheck("one name",oList.toString(),"[x, b, a, z, q]")
oList.callMethod("set",[[ :index = 0 , :element = "first" ]])
jtCheck("callMethod by names",oList.@get(0),"first")

# a constructor by names
oBig = new ArrayList([ :initialCapacity = 50 ])
jtCheck("constructor by names",oBig.size(),0)
oCopy = new ArrayList([ :c = oList ])
jtCheck("constructor by names (collection)",oCopy.size(),5)

# a static method by names
oM = new Math
jtCheck("static by names",oM.max_1([ :a = 3 , :b = 9 ]),9)
jtCheck("static by names (jStatic)",jStatic("java.lang.Math","min",[[ :a = 3 , :b = 9 ]]),3)
jtCheck("String.substring",(new String("hello world")).substring_1([ :beginIndex = 6 , :endIndex = 11 ]),"world")
jtCheck("jNew by names",jNew("java.lang.StringBuilder",[[ :str = "abc" ]]).toString(),"abc")

# a list that is a usual value is still a value: no method has parameters with these names
jtCheck("a list of texts",(new Arrays).asList(["a","b"]).size(),2)
jtCheck("a list of pairs as a value",(new Arrays).asList([["k","v"]]).size(),1)

# wrong names are an error that names the problem
jtRaises('(new String("hello")).substring_1([ :nope = 1 , :endIndex = 2 ])',"parameters named")

jtCheck("jParamNames",substr(jParamNames("java.util.ArrayList","add"),"index,element") > 0,true)

jtSummary()
