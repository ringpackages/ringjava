load "testlib.ring"
using {
	"java.lang"
	"java.util"
	"java.math"
}

# the parameters as a list of key/value pairs: oObject.method([ :name = value, ... ])
oList = new ArrayList
oList.add("a")
oList.callMethod("add",[0,"b"])
oList.add([ :index = 0 , :element = "x" ])
jtCheck("add by names",oList.toString(),"[x, b, a]")
oList.add([ :element = "z" , :index = 3 ])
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
jtCheck("static by names (Math has one arity: dynamic API)",jStatic("java.lang.Math","max",[[ :a = 3 , :b = 9 ]]),9)
jtCheck("static by names (jStatic)",jStatic("java.lang.Math","min",[[ :a = 3 , :b = 9 ]]),3)
jtCheck("String.substring",(new String("hello world")).substring([ :beginIndex = 6 , :endIndex = 11 ]),"world")
jtCheck("jNew by names",jNew("java.lang.StringBuilder",[[ :str = "abc" ]]).toString(),"abc")

# a list that is a usual value is still a value: no method has parameters with these names
jtCheck("a list of texts",(new Arrays).asList(["a","b"]).size(),2)
jtCheck("a list of pairs as a value",(new Arrays).asList([["k","v"]]).size(),1)

# wrong names are an error that names the problem
jtRaises('(new String("hello")).substring([ :nope = 1 , :endIndex = 2 ])',"parameters named")

jtCheck("jParamNames",substr(jParamNames("java.util.ArrayList","add"),"index,element") > 0,true)

# a name with a form without parameters is two methods: name() and @name(x); a list = the values in order, @New = any constructor
jtCheck("name() is the version without parameters",(new String("abc")).toUpperCase(),"ABC")
jtCheck("a value is the version with one parameter",(new String("abcdef")).substring(2),"cdef")
jtCheck("a list is the values in order",(new String("abcdef")).substring([1,3]),"bc")
jtCheck("@New by names",(new ArrayList).@New([ :initialCapacity = 5 ]).size(),0)
jtCheck("@New by values",(new StringBuilder).@New(["xyz"]).toString(),"xyz")
jtCheck("@New(NULL)",(new StringBuilder("q")).@New(NULL).length(),0)
jtCheck("@toString",Integer.@toString(255),"255")

# name() and @name(x): the version without parameters, and the versions with parameters as one argument (a value, a list or named values)
oRandom = (new Random).@New([42])
jtCheck("nextInt() has no parameters",oRandom.nextInt() != 0,true)
jtCheck("@nextInt(value)",(new Random).@New([42]).@nextInt(1000) < 1000,true)
jtCheck("@nextInt(list) is the values in order",(new Random).@New([42]).@nextInt([5,8]) >= 5,true)
jtCheck("@nextInt(names)",(new Random).@New([42]).@nextInt([ :origin = 10 , :bound = 11 ]),10)
oMatcher = jStatic("java.util.regex.Pattern","compile",["a."]).matcher("xab ac")
jtCheck("find() without a start",oMatcher.find(),1)
jtCheck("@find(start)",oMatcher.@find(4),1)
jtCheck("group() is the whole match",oMatcher.group(),"ac")
oGroups = jStatic("java.util.regex.Pattern","compile",["(a)(b)"]).matcher("ab")
oGroups.find()
jtCheck("@group(index)",oGroups.@group(2),"b")
oFuture = jStatic("java.util.concurrent.CompletableFuture","completedFuture",["done"])
jtCheck("@get() is Future.get() (get is a Ring word)",oFuture.@get(),"done")
jtCheck("@@get(x) is the version with parameters",oFuture.@@get([1,"SECONDS"]),"done")

jtSummary()
