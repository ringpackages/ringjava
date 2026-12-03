# Tutorial 1: a first look - classes, objects, static members and the Java version
load "java.ring"

using {
	"java.lang"
	"java.util"
}

# 1. a class of Java is a class of Ring
oList = new ArrayList
oList.add("Ring")
oList.add("Java")
? "list: " + oList.toString()
? "size: " + oList.size()

# 2. static methods and constants are called on the class name (java.lang has ready objects)
? "max: " + Math.max(3,9)
? "biggest int: " + Integer.MAX_VALUE
? "pi: " + Math.PI

# 3. a method that gives an object lets you call the next one
oSB = new StringBuilder("Ring")
oSB.append(" + ").append("Java").append("!")
? oSB.toString()

# 4. System.out is a Java object
System.out.@println("printed by System.out.println")

# 5. which Java runs the program?
? "Java " + jVersion()
? "the class of oList: " + oList.getClass().getName()
