load "testlib.ring"

# the dynamic API needs no generated classes and no using { }
oSB = jNew("java.lang.StringBuilder",["abc"])
oSB.callMethod("append",["def"])
jtCheck("callMethod",oSB.toString(),"abcdef")
jtCheck("jNew class",oSB.javaClassName(),"java.lang.StringBuilder")
jtCheck("jStatic",jStatic("java.lang.Math","min",[4,2]),2)
jtCheck("jStatic string",jStatic("java.lang.String","valueOf",[42]),"42")
jtCheck("jGetStatic",jGetStatic("java.lang.Integer","MAX_VALUE"),2147483647)
oMath = jClass("java.lang.Math")
jtCheck("jClass call",oMath.callStatic("max",[1,5]),5)
jtCheck("jClass field",oMath.getStatic("PI"),3.14159265358979)
oAL = jClass("java.util.ArrayList").newInstance([])
oAL.callMethod("add",["x"])
jtCheck("jClass newInstance",oAL.callMethod("size",[]),1)
jtCheck("jCall",jCall(oAL,"get",[0]),"x")
oAL.callMethod("add",[jInt(0),"first"])
jtCheck("add at index",oAL.toString(),"[first, x]")

# fields
oPoint = jNew("java.awt.Point",[3,4])
jtCheck("field get",oPoint.getField("x"),3)
oPoint.setField("x",10)
jtCheck("field set",oPoint.getField("x"),10)

# description of a class
aMembers = jDescribe("java.lang.Math")
jtCheck("describe has max",find(aMembers,"static method public static int java.lang.Math.max(int,int)") > 0,true)
jtCheck("supers",find(jSupers("java.util.ArrayList"),"java.util.AbstractList") > 0,true)

# boxing
oLong = jBox("java.lang.Long",5)
jtCheck("box class",oLong.javaClassName(),"java.lang.Long")
jtCheck("box toString",oLong.toString(),"5")

# any object has its Ring class when the package is imported by the answer itself (no using { } was made)
oThread = jNew("java.lang.Thread",["worker"])
jtCheck("auto import",oThread.getName(),"worker")

# generic objects (no Ring class for the class) still work
oAny = jNew("java.util.concurrent.atomic.AtomicInteger",[5])
jtCheck("atomic",oAny.incrementAndGet(),6)

jtSummary()
