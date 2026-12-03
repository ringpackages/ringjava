# The dynamic API: no generated classes and no using { } needed
load "java.ring"

oList = jNew("java.util.ArrayList",[])
oList.callMethod("add",["Ring"])
oList.callMethod("add",["Java"])
? oList.toString()

? jStatic("java.lang.Math","max",[7,3])
? jGetStatic("java.lang.Integer","MAX_VALUE")

oMath = jClass("java.lang.Math")            # a class: its static methods and fields
? oMath.callStatic("sqrt",[144])
? oMath.getStatic("PI")

# the members of a class
aMembers = jDescribe("java.lang.Math")
for cMember in aMembers
	if substr(cMember,"static method public static double java.lang.Math.s") > 0
		? cMember
	ok
next

# a Java array, a typed value and the null reference
oArray = jArray("java.lang.String",["b","c","a"])
(jClass("java.util.Arrays")).callStatic("sort",[oArray])
? oArray.toList()
? jIsNull(jNull())
