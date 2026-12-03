load "testlib.ring"
using {
	"java.lang"
	"java.util"
	"java.math"
}

# typed values: the matching of an overload is by type
oList = new ArrayList(["a","b","c"])
oList.remove(jInt(1))
jtCheck("remove(int)",oList.toString(),"[a, c]")
jtCheck("long math",(new Math).abs(jLong(-5)),5)
jtCheck("float",(new Float).@toString(jFloat(1.5)),"1.5")
jtCheck("char",(new String).valueOf(jChar("x")),"x")
jtCheck("char by code",(new String).valueOf(jChar(65)),"A")
jtCheck("boolean",(new String).valueOf(jBool(1)),"true")
jtCheck("bigint",(new BigInteger("123456789012345678901234567890")).multiply(jBigInteger("2")).toString(),"246913578024691357802469135780")

# arrays
oInts = jArray("int",[5,3,9,1])
jtCheck("array length",oInts.arrayLength(),4)
(new Arrays).sort(oInts)
jtCheck("sorted",oInts.toList(),[1,3,5,9])
jtCheck("array item",oInts.item(1),1)
oInts.setItem(1,100)
jtCheck("array setItem",oInts.item(1),100)
oZeros = jArray("double",3)
jtCheck("zero array",oZeros.toList(),[0,0,0])
jtCheck("string array",jToList(jArray("java.lang.String",["x","y"])),["x","y"])
oBytes = (new String("Hi!")).getBytes(NULL)
jtCheck("bytes are a text",oBytes,"Hi!")
jtCheck("text to bytes",(new String(oBytes)).length(),3)

# a Ring list as a Java array and collection
jtCheck("String.join",(new String).join(",",["a","b","c"]),"a,b,c")
jtCheck("format varargs",(new String).format(["%s-%s",["x","y"]]),"x-y")
jtCheck("asList",(new Arrays).@toString(jArray("int",[1,2])),"[1, 2]")

# enums by name, and the null reference
using { "java.util.concurrent" "java.time" }
jtCheck("enum from text",(new TimeUnit).SECONDS.toMillis(2),2000)
jtCheck("enum arg by name",(new LocalDate).of(2024,"MARCH",5).toString(),"2024-03-05")
oNull = jNull()
jtCheck("null",jIsNull(oNull),true)
jtCheck("null toString",oNull.toString(),"null")
oMap = new HashMap
jtCheck("null result",jIsNull(oMap.@get("none")),true)
oMap.@put("k",oNull)
jtCheck("null stored",oMap.containsKey("k"),1)

# instance checks
oAL = new ArrayList
jtCheck("instanceOf List",jInstanceOf(oAL,"java.util.List"),true)
jtCheck("instanceOf Map",jInstanceOf(oAL,"java.util.Map"),false)
jtCheck("javaClassName",oAL.javaClassName(),"java.util.ArrayList")
jtCheck("exists",jExists("java.lang.String"),true)
jtCheck("not exists",jExists("no.such.Thing"),false)

jtSummary()
