# Hello from Java: a static method, an object and a field
load "../../../bin/load/java.ring"

using {
	"java.lang"
}

? Math.max(3,9)                       # 9: a static method

oSB = new StringBuilder("Hello")
oSB.append(", Ring!")
? oSB.toString()                            # Hello, Ring!
? oSB.length()                              # 12

? Integer.MAX_VALUE                         # 2147483647: a constant
? jVersion()                                # the version of the JDK that runs the program

# System.out is a Java object too
System.out.println("printed by Java's System.out")
