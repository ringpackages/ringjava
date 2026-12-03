/*
	The classes of java.lang that are used for their static methods and constants are ready as global objects:

		System.currentTimeMillis()      Math.max(3,9)      Integer.MAX_VALUE      String.format([...])

	so a program does not need (new System) or (new Math). The names are Ring variables (Ring is not case sensitive: they are system, math, integer ...);
	a Ring function of the same name still works (system("dir"), string(5)). java.lang is loaded when the library is loaded.
	For the classes of other packages make the same object in your program: Arrays = new Arrays
*/

jImport("java.lang")
lJavaStaticsLoading = true     # the objects below are holders of static members: no Java object, so the JVM does not start when the library is loaded

System     = new System
Math       = new Math
StrictMath = new StrictMath
Integer    = new Integer
Long       = new Long
Double     = new Double
Float      = new Float
Short      = new Short
Byte       = new Byte
Boolean    = new Boolean
Character  = new Character
String     = new String
Thread     = new Thread
Runtime    = new Runtime

lJavaStaticsLoading = false
