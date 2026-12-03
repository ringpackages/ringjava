/*
	JavaLib - Functions

	The functions of this file are of two kinds:
	  - the ones that a program calls: jNew, jStatic, jClass, jImport, jCallback, jInt / jLong / jDouble ..., jNull, jIsNull, jArray, jBox,
	    jClasspath, jVersion, jUseJDK, jOptions, jStart, jInstanceOf, jDescribe ...
	  - the ones that the library and the generated classes use: jFinish, jWrap, jvFindFactory, jRegisterClass, jvPackItem ...

	Ring needs every call to have the number of values that the function declares, so the functions that could take an optional value
	come in pairs (jNew(cClass,aArgs) and jNew0(cClass) ...); see "Rules and limits" in the manual.
*/

# ---------------------------------------------------------------- the JVM

# The folder of a JDK to use (before the first Java call). Without it: RINGJAVA_HOME, JAVA_HOME, then the java on the PATH
func jUseJDK  j_cHome
	cJavaHome = j_cHome
	java_configure(cJavaHome,aJavaOptions)

# Options of the JVM (before the first Java call): jOptions(["-Xmx1g","-Djava.awt.headless=true"])
func jOptions  j_aOptions
	aJavaOptions = j_aOptions
	java_configure(cJavaHome,aJavaOptions)

# Start the JVM now (it starts by itself at the first Java call)
func jStart
	return java_start("",[],"")

# true when the JVM is running
func jStarted
	return java_started() = 1

# [the Java home, the JVM library, the bridge jar] that are in use
func jInfo
	return java_info()

# The version of Java: "25.0.5.1"
func jVersion
	return jFinish(java_do("version",[]))

# A system property of Java: jProperty("java.home")
func jProperty  j_cName
	return jFinish(java_do("property",[j_cName]))

# Add a jar, a folder of jars or a folder of classes to the class path of the program
func jClasspath  j_cPath
	java_do("classpath",[j_cPath])
	return true

# Number of Java objects that the bridge holds for the program (it falls when Ring objects are dropped)
func jHandles
	java_flush()
	return java_do("handles",[])

# Run the garbage collector of Java and release the Java objects that Ring dropped
func jGC
	java_flush()
	java_do("gc",[])
	return true

# ---------------------------------------------------------------- requests

# the items of j_aHead followed by the items of j_aArgs (the + of Ring adds a list as one item)
func jvJoin  j_aHead, j_aArgs
	for j_x in j_aArgs
		j_aHead + j_x
	next
	return j_aHead

# The answer of the extension as Ring values: a Java object comes as [C_JAVA_MARK, handle, class] and is wrapped in its Ring class
func jFinish  j_xAnswer
	if not islist(j_xAnswer)
		return j_xAnswer
	ok
	if java_lastobjects() = 0
		return j_xAnswer
	ok
	# the usual answer, one object whose class has a prototype (see jWrap): a copy of the prototype takes the handle (each level of function calls that
	# returns an object copies it, so this is done here and not in jWrap)
	if len(j_xAnswer) = 3 and isstring(j_xAnswer[1]) and j_xAnswer[1] = C_JAVA_MARK and j_xAnswer[2] != 0
		j_oObject = aJavaProtos[j_xAnswer[3]]
		if not isstring(j_oObject)
			j_oObject.jvAttach(j_xAnswer[2])
			return j_oObject
		ok
	ok
	return jvFinishList(j_xAnswer)

func jvFinishList  j_aList
	if len(j_aList) = 3 and isstring(j_aList[1]) and j_aList[1] = C_JAVA_MARK
		return jWrap(j_aList)
	ok
	j_aOut = []
	for j_x in j_aList
		if islist(j_x)
			j_aOut + jvFinishList(j_x)
		else
			j_aOut + j_x
		ok
	next
	return j_aOut

# A Java object (handle and class) as a Ring object of the generated class of its Java class
func jWrap  j_aInfo
	j_nHandle = j_aInfo[2]
	if j_nHandle = 0
		return new JavaObject(0)
	ok
	j_cClass = j_aInfo[3]
	j_cFactory = aJavaWrapCache[j_cClass]
	if j_cFactory = ""
		j_cFactory = jvFindFactory(j_cClass)
		aJavaWrapCache[j_cClass] = j_cFactory
	ok
	if j_cFactory = "-"
		return new JavaOwned(j_nHandle)
	ok
	# A copy of an object of the class that was made once (a prototype without a handle): Ring finds a class by a search through all the classes
	# of the program for every level of its inheritance, and that search is much more than the rest of the call, a copy is not
	j_oObject = aJavaProtos[j_cClass]
	if isstring(j_oObject)
		lJavaProto = true
		call j_cFactory()
		lJavaProto = false
		aJavaProtos[j_cClass] = oJavaNew
		oJavaNew = ""
		j_oObject = aJavaProtos[j_cClass]
	ok
	j_oObject.jvAttach(j_nHandle)
	return j_oObject

# The factory function (JavaNew_<Ring class>) for a Java class: its own class, then the class of its super classes and interfaces (the
# first super class that is not Object that has a Ring class, then the interfaces, then Object), or "-" when no class is known
func jvFindFactory  j_cClass
	if substr(j_cClass,"+") > 0
		return jvMixFactory(str2list(substr(j_cClass,"+",nl)))
	ok
	j_cRing = jvRingClassOf(j_cClass)
	if j_cRing != ""
		return "JavaNew_" + j_cRing
	ok
	if left(j_cClass,1) = "["
		return "-"
	ok
	j_aSupers = java_do("supers",[j_cClass])
	j_cFound = ""
	for j_cSuper in j_aSupers
		if j_cSuper != "java.lang.Object"
			j_cFound = jvRingClassOf(j_cSuper)
			if j_cFound != ""
				exit
			ok
		ok
	next
	if j_cFound = ""
		j_cFound = jvRingClassOf("java.lang.Object")
	ok
	if j_cFound = ""
		return "-"
	ok
	return "JavaNew_" + j_cFound

# The factory of an object that is several types at once (a lambda or a proxy that implements two interfaces). Ring has one parent for a class, so a
# class is made once for the list of classes: it derives from the first, and the methods of the others are merged into it (a method that two of them
# have is the one of the first). The methods work on any object that has them, so the object can be used as each of its interfaces.
func jvMixFactory  j_aNames
	j_aClasses = []
	for j_cName in j_aNames
		j_cRing = jvRingClassOf(j_cName)
		if j_cRing != "" and find(j_aClasses,j_cRing) = 0
			j_aClasses + j_cRing
		ok
	next
	if len(j_aClasses) = 0
		return "-"
	ok
	if len(j_aClasses) = 1
		return "JavaNew_" + j_aClasses[1]
	ok
	j_cMix = "JavaMix"
	for j_cRing in j_aClasses
		j_cMix += "_" + j_cRing
	next
	if find(aJavaMixes,lower(j_cMix)) = 0
		aJavaMixes + lower(j_cMix)
		jvMakeMix(j_cMix,j_aClasses)
	ok
	return "JavaNew_" + j_cMix

func jvMakeMix  j_cMix, j_aClasses
	# the fields of the other classes are attributes of the object
	j_aHave = jvClassAttributes(j_aClasses[1])
	j_cExtra = ""
	for j_x = 2 to len(j_aClasses)
		j_aLoop195 = jvClassAttributes(j_aClasses[j_x])
		for j_cAttribute in j_aLoop195
			if find(j_aHave,j_cAttribute) = 0
				j_aHave + j_cAttribute
				if j_cExtra != ""
					j_cExtra += ","
				ok
				j_cExtra += '"' + j_cAttribute + '"'
			ok
		next
	next
	j_cCode = "Func JavaNew_" + j_cMix + nl +
	          "	oJavaNew = new " + j_cMix + nl + nl +
	          "Class " + j_cMix + " from " + j_aClasses[1] + nl + nl +
	          "	if classname(self) = " + '"' + lower(j_cMix) + '"' + nl +
	          "		if nJavaWrapHandle != 0" + nl +
	          "			nHandle = nJavaWrapHandle" + nl +
	          "			nJavaWrapHandle = 0" + nl +
	          "			oJavaGuard = java_guard(nHandle)" + nl +
	          "		ok" + nl +
	          "	ok" + nl + nl +
	          "	Func init" + nl
	if j_cExtra != ""
		j_cCode += "		addattribute(self,[" + j_cExtra + "])" + nl
	ok
	j_cCode += "		return self" + nl
	eval(j_cCode)
	for j_cRing in j_aClasses
		jvMergeClass(j_cMix,j_cRing)
	next

# The attributes of a generated class (in lower case)
func jvClassAttributes  j_cClass
	eval("j_oSample = new " + j_cClass)
	return attributes(j_oSample)

# Merge the methods of a class, then of the class it derives from ..., into another class (JavaObject is in every class already)
func jvMergeClass  j_cDestination, j_cClass
	j_cCurrent = j_cClass
	j_nDepth = 0
	while j_cCurrent != "" and lower(j_cCurrent) != "javaobject" and j_nDepth < 20
		mergemethods(j_cDestination,j_cCurrent)
		eval("j_oSample = new " + j_cCurrent)
		j_cCurrent = parentclassname(j_oSample)
		j_nDepth++
	end

# The Ring class of a Java class, or "". When the package of the class was not imported, its generated classes are loaded now (a method can
# return an object of a package that the program did not name in using { })
func jvRingClassOf  j_cClass
	j_cRing = aJavaClassMap[j_cClass]
	if j_cRing != ""
		return j_cRing
	ok
	j_nDot = 0
	for j_x = len(j_cClass) to 1 step -1
		if j_cClass[j_x] = "."
			j_nDot = j_x
			exit
		ok
	next
	if j_nDot = 0
		return ""
	ok
	j_cPackage = left(j_cClass,j_nDot - 1)
	if find(aJavaImported,j_cPackage) = 0 and fexists(cJavaLibFolder + "generated/" + j_cPackage + ".ring")
		jImport(j_cPackage)
		return aJavaClassMap[j_cClass]
	ok
	return ""

# Called by the generated files: the Java class and its Ring class
func jRegisterClass  j_cJava, j_cRing
	if aJavaClassMap[j_cJava] = ""
		aJavaClassMap[j_cJava] = j_cRing
		if aJavaNameMap[lower(j_cRing)] = ""
			aJavaNameMap[lower(j_cRing)] = j_cJava
		ok
		aJavaWrapCache = []
		aJavaProtos = []
	ok

# ---------------------------------------------------------------- packages

# Load the generated Ring classes of a Java package: jImport("java.util")
func jImport  j_cPackage
	if find(aJavaImported,j_cPackage) > 0
		return true
	ok
	j_cFile = cJavaLibFolder + "generated/" + j_cPackage + ".ring"
	if not fexists(j_cFile)
		raise("Java Error: No generated classes for the package " + j_cPackage + " (see tools/javatools/javamanifest.txt)")
	ok
	aJavaImported + j_cPackage
	eval('load "' + j_cFile + '"')
	aJavaWrapCache = []
	aJavaProtos = []
	return true

# Two packages that give the same Ring class name (java.awt.Label and javafx.scene.control.Label) can not be loaded in one program: an error that says so
func jvCheckNames  j_cIndexFile, j_cPackage
	if not fexists(j_cIndexFile)
		return true
	ok
	j_aLoop298 = str2list(read(j_cIndexFile))
	for j_cLine in j_aLoop298
		j_aField = str2list(substr(j_cLine,"|",nl))
		if len(j_aField) > 2 and j_aField[3] = j_cPackage
			j_cOther = aJavaNameMap[lower(j_aField[2])]
			if j_cOther != "" and j_cOther != j_aField[1]
				raise("Java Error: the Ring class name " + j_aField[2] + " of " + j_aField[1] + " is already used by " + j_cOther + ": the two packages can not be used together " +
					"(for example javafx.scene.control and java.awt / javax.swing: use one of them in a program)")
			ok
		ok
	next
	return true

# Load the Ring classes made by tools/javatools for your own package: jImportFrom("myclasses/","com.mycompany.tools")
func jImportFrom  j_cFolder, j_cPackage
	j_cFile = j_cFolder + j_cPackage + ".ring"
	if find(aJavaImported,j_cFile) > 0
		return true
	but not fexists(j_cFile)
		raise("Java Error: File not found: " + j_cFile)
	ok
	jvCheckNames(j_cFolder + "classindex.txt",j_cPackage)
	aJavaImported + j_cFile
	aJavaImported + j_cPackage        # using { "the.package" } finds it
	eval('load "' + j_cFile + '"')
	aJavaWrapCache = []
	aJavaProtos = []
	return true

# The folder of a path, with the trailing /
func jFolderOf  j_cPath
	j_cPath = substr(j_cPath,"\","/")
	for j_x = len(j_cPath) to 1 step -1
		if j_cPath[j_x] = "/"
			return left(j_cPath,j_x)
		ok
	next
	return ""

# Names that Ring does not accept after a dot: get -> @get
func jvName  j_cName
	if find(aJavaKeywords,lower(j_cName)) > 0
		return "@" + j_cName
	ok
	return j_cName

# ---------------------------------------------------------------- the dynamic API (no generated classes needed)

# Make a Java object: jNew("java.util.ArrayList",[]) or jNew("java.lang.StringBuilder",["text"])
func jNew  j_cClass, j_aArgs
	return jFinish(java_do("new",jvJoin([j_cClass],j_aArgs)))

# Call a static method: jStatic("java.lang.Math","max",[3,9])
func jStatic  j_cClass, j_cMethod, j_aArgs
	return jFinish(java_do("scall",jvJoin([j_cClass,j_cMethod],j_aArgs)))

# Call a method of an object: jCall(oObject,"add",["x"])
func jCall  j_oObject, j_cMethod, j_aArgs
	return jFinish(java_do("call",jvJoin([j_oObject.nHandle,j_cMethod],j_aArgs)))

# The names of the parameters of every version of a method: jParamNames("java.util.ArrayList","add")
func jParamNames  j_cClass, j_cMethod
	return java_do("paramnames",[j_cClass,j_cMethod])

# A static field: jGetStatic("java.lang.Math","PI")
func jGetStatic  j_cClass, j_cField
	return jFinish(java_do("sget",[j_cClass,j_cField]))

# Set a static field of a class: jSetStatic("pkg.Class","field",value)
func jSetStatic  j_cClass, j_cField, j_xValue
	java_do("sset",[j_cClass,j_cField,j_xValue])
	return true

# A class: oMath = jClass("java.lang.Math")   oMath.callStatic("max",[3,9])   oMath.getStatic("PI")
func jClass  j_cClass
	if not jExists(j_cClass)
		raise("Java Error: Java class not found: " + j_cClass)
	ok
	return new JavaClass(j_cClass)

# true when the Java class exists (on the class path)
func jExists  j_cClass
	return java_do("exists",[j_cClass]) = 1

# true when the object is an instance of the Java class (or of a class that extends it or implements it)
func jInstanceOf  j_oObject, j_cClass
	return java_do("instanceof",[j_oObject.nHandle,j_cClass]) = 1

# The members of a Java class as a list of texts
func jDescribe  j_cClass
	return java_do("describe",[j_cClass])

# The super classes and interfaces of a Java class
func jSupers  j_cClass
	return java_do("supers",[j_cClass])

# The null reference
func jNull
	return new JavaObject(0)

# true for the null reference (and for the Java null that a method returned)
func jIsNull  j_xValue
	if isobject(j_xValue) and isattribute(j_xValue,"nHandle")
		return j_xValue.nHandle = 0
	ok
	return false

# A Java array: jArray("int",5) (5 zeros), jArray("java.lang.String",["a","b"]) (with items)
func jArray  j_cType, j_xSizeOrItems
	return jFinish(java_do("newarray",[j_cType,j_xSizeOrItems]))

# The items of a Java array, a collection, an iterable, an iterator or a map (a list of [key, value]) as a Ring list
func jToList  j_oObject
	return jFinish(java_do("tolist",[j_oObject.nHandle]))

# A value as an object of a Java class (the Java object, not a Ring number or text): jBox("java.lang.Long",5)
func jBox  j_cClass, j_xValue
	return jFinish(java_do("box",[j_cClass,j_xValue]))

# Values of a type that Ring has no word for (the matching of the arguments is by type, so a number is an int, a long or a double by its value):
#   oList.remove(jInt(1))   Math.abs(jLong(5))   jChar("a")   jFloat(1.5)
func jInt  j_nValue
	return new JavaTyped("int",j_nValue)
# A typed value for an argument: a Java long (jLong(5)); the same for jShort, jByte, jFloat, jDouble, jChar, jBool
func jLong  j_nValue
	return new JavaTyped("long",j_nValue)
# A Java short
func jShort  j_nValue
	return new JavaTyped("short",j_nValue)
# A Java byte
func jByte  j_nValue
	return new JavaTyped("byte",j_nValue)
# A Java float
func jFloat  j_nValue
	return new JavaTyped("float",j_nValue)
# A Java double
func jDouble  j_nValue
	return new JavaTyped("double",j_nValue)
# A Java char (from a text of one character or a number)
func jChar  j_xValue
	return new JavaTyped("char",j_xValue)
# A Java boolean
func jBool  j_xValue
	return new JavaTyped("boolean",j_xValue)
# A java.math.BigInteger from a text or a number
func jBigInteger  j_xValue
	return new JavaTyped("java.math.BigInteger",j_xValue)
# A java.math.BigDecimal from a text or a number
func jBigDecimal  j_xValue
	return new JavaTyped("java.math.BigDecimal",j_xValue)

# Ring code that Java can run (an interface of Java is made from it):
#   jCallback("myFunction")                    the function gets the list of the Java arguments and returns the result
#   jCallback('xJavaResult = aJavaArgs[1] * 2')  Ring code that reads aJavaArgs and cJavaMethod and sets xJavaResult
# jCallbackAll("name") also runs the default methods of the interface by the function.
func jCallback  j_cCode
	return new JavaCallback(j_cCode)

# Like jCallback, and the default methods of the interface also run the Ring function
func jCallbackAll  j_cCode
	return new JavaCallback("!" + j_cCode)

# The last Java exception (an object), after a try/catch of the error
func jLastException
	return jFinish(java_do("lasterror",[]))

# ---------------------------------------------------------------- default object of a generated class

# The object that a generated class makes for "new X" without parentheses: the default object of the class when it has a public constructor
# without parameters, else nothing (the class is used for its static members)
func jvDefaultHandle  j_cJava, j_nHasDefault
	if j_nHasDefault = 0 or lJavaStaticsLoading or lJavaProto
		return 0
	ok
	return java_defer(j_cJava)

# ---------------------------------------------------------------- callbacks

# Pack a Ring value as a wire item (the result of a callback)
func jvPackItem  j_xValue
	if isstring(j_xValue)
		return "s" + len(j_xValue) + ":" + j_xValue
	but isnumber(j_xValue)
		if j_xValue = floor(j_xValue) and fabs(j_xValue) < 1000000000000000
			j_cNumber = string(j_xValue)
			return "n" + len(j_cNumber) + ":" + j_cNumber
		ok
		return "d8:" + double2bytes(j_xValue)
	but islist(j_xValue)
		j_cData = ""
		for j_xItem in j_xValue
			j_cData += jvPackItem(j_xItem)
		next
		return "l" + len(j_cData) + ":" + j_cData
	but isobject(j_xValue) and isattribute(j_xValue,"nHandle")
		if j_xValue.nHandle = 0
			return "z0:"
		ok
		j_cHandle = string(j_xValue.nHandle)
		return "o" + len(j_cHandle) + ":" + j_cHandle
	but isobject(j_xValue) and isattribute(j_xValue,"cJavaType")
		j_cText = j_xValue.cJavaType + ":" + j_xValue.cJavaValue
		return "x" + len(j_cText) + ":" + j_cText
	ok
	raise("Java Error: A callback can return texts, numbers, lists and Java objects")

# true for a function name (letters, digits, _): the callback is a function, else it is Ring code
func jvIsIdentifier  j_cText
	if j_cText = ""
		return false
	ok
	j_nLength = len(j_cText)
	for j_x = 1 to j_nLength
		j_n = ascii(j_cText[j_x])
		j_lLetter = (j_n >= 65 and j_n <= 90) or (j_n >= 97 and j_n <= 122) or j_n = 95
		j_lDigit = (j_n >= 48 and j_n <= 57)
		if not (j_lLetter or (j_x > 1 and j_lDigit))
			return false
		ok
	next
	return true

# Runs one Ring callback that Java asked for (called by the extension: a program does not call it). The request is
# [code, method name, arguments...]; the answer is what the function returns, or xJavaResult for Ring code.
func jDispatchCallback
	j_aItems = java_unpack(java_callbackrequest())
	if java_lastobjects() = 1
		j_aItems = jvFinishList(j_aItems)
	ok
	# a Java call inside the callback can run other callbacks (events inside calls): the values of this one are put back when it ends
	j_cSavedMethod = cJavaMethod
	j_aSavedArgs = aJavaArgs
	j_xSavedResult = xJavaResult
	j_cCode = j_aItems[1]
	cJavaMethod = j_aItems[2]
	aJavaArgs = []
	j_nItems = len(j_aItems)
	for j_x = 3 to j_nItems
		aJavaArgs + j_aItems[j_x]
	next
	try
		xJavaResult = ""
		if jvIsIdentifier(j_cCode)
			xJavaResult = call j_cCode(aJavaArgs)
		else
			eval(j_cCode)
		ok
		j_cOut = jvPackItem(xJavaResult)
	catch
		j_cOut = "e" + len(cCatchError) + ":" + cCatchError
	done
	cJavaMethod = j_cSavedMethod
	aJavaArgs = j_aSavedArgs
	xJavaResult = j_xSavedResult
	java_callbackresult(j_cOut)

# ---------------------------------------------------------------- other threads of Java

# Java code that runs on its own threads (a Thread, an executor, a timer, a window) can call Ring callbacks only when the Ring program runs them:
# jPump(n) runs the callbacks that other threads asked for, and waits up to n milliseconds for one when none is waiting.
# It gives the number of callbacks that ran.
func jPump  j_nMillis
	return java_pump(j_nMillis)

# Wait n milliseconds and run the callbacks of other Java threads meanwhile (a Ring sleep that does not block callbacks)
func jSleep  j_nMillis
	j_nEnd = java_now() + j_nMillis
	while java_now() < j_nEnd
		java_pump(10)
	end

# Wait for a Java thread to end, and run its callbacks meanwhile (the Thread.join of Java blocks the Ring program, so a thread that calls a
# Ring callback could never finish)
func jJoin  j_oThread
	while j_oThread.isAlive()
		java_pump(10)
	end

# Wait until a Ring function returns true (it is called with no values), running the callbacks of other threads meanwhile. Gives false after
# n milliseconds when the function did not return true.
func jWaitUntil  j_cFunction, j_nMillis
	j_nEnd = java_now() + j_nMillis
	while java_now() < j_nEnd
		if call j_cFunction()
			return true
		ok
		java_pump(10)
	end
	return false

# How long (milliseconds) a Java thread waits for the Ring program to run a callback before it gets an error (30000 at the start)
func jCallbackTimeout  j_nMillis
	return java_calltimeout(j_nMillis)
