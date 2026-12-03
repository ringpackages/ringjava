load "testlib.ring"
using {
	"java.lang"
	"java.util"
}

# static methods and fields through "new Class"
oMath = new Math
jtCheck("max",oMath.max(3,9),9)
jtCheck("max double",oMath.max(3.5,2.25),3.5)
jtCheck("abs",oMath.abs(-7),7)
jtCheck("sqrt",oMath.sqrt(16),4)
jtCheck("pow",oMath.pow(2,10),1024)
jtCheck("PI",oMath.PI,3.14159265358979)
jtCheck("floorMod",oMath.floorMod(-7,3),2)
jtCheck("Integer.MAX_VALUE",(new Integer).MAX_VALUE,2147483647)
jtCheck("Long.MAX_VALUE", (new Long).MAX_VALUE, 9223372036854775807)
jtCheck("parseInt",(new Integer).parseInt("123"),123)
jtCheck("toBinaryString",(new Integer).toBinaryString(10),"1010")
jtCheck("valueOf double",(new String).valueOf(2.5),"2.5")
jtCheck("Character.isDigit",(new Character).isDigit(jChar("7")),1)
jtCheck("Boolean.parseBoolean",(new Boolean).parseBoolean("true"),1)

# objects
oSB = new StringBuilder("Hello")
oSB.append(", Ring!")
jtCheck("append chain",oSB.toString(),"Hello, Ring!")
jtCheck("length",oSB.length(),12)
oSB.insert([0,">> "])
jtCheck("insert",oSB.toString(),">> Hello, Ring!")
jtCheck("reverse",oSB.reverse().toString(),"!gniR ,olleH >>")
jtCheck("chain objects",(new StringBuilder("ab")).append("cd").append(5).toString(),"abcd5")

oStr = new String("Ring and Java")
jtCheck("toUpperCase",oStr.toUpperCase(NULL),"RING AND JAVA")
jtCheck("indexOf",oStr.indexOf("and"),5)
jtCheck("substring 1",oStr.substring(5),"and Java")
jtCheck("substring 2",oStr.substring([5,8]),"and")
jtCheck("contains",oStr.contains("Java"),1)
jtCheck("replace",oStr.replace("Java","Ring"),"Ring and Ring")
jtCheck("split",len(oStr.split(" ").toList()),3)
jtCheck("charAt",oStr.charAt(0),"R")
jtCheck("isEmpty",oStr.isEmpty(),0)
jtCheck("equalsIgnoreCase",oStr.equalsIgnoreCase("ring AND java"),1)

# unicode text travels as UTF-8
jtCheck("unicode length",(new String("مرحبا")).length(),5)
jtCheck("unicode roundtrip",(new String("héllo")).toUpperCase(NULL),"HÉLLO")

# Random with a seed is repeatable
oRandom = new Random(42)
n1 = oRandom.nextInt(1000)
oRandom2 = new Random(42)
jtCheck("random seed",oRandom2.nextInt(1000),n1)

jtSummary()
