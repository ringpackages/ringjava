/*
	JavaLib - Classes

	A Java object stays in Java. Ring holds a number (a handle) in a JavaObject, and the bridge keeps the object in a table.
	The generated classes (generated/) derive from JavaObject and add the methods and fields of the Java class.
*/

# A reference to a Java object (the generated classes extend it)
class JavaObject

	nHandle = 0
	oJavaGuard = ""          # a managed pointer: when the last copy of the object is gone, the handle is released (see java_guard)

	# (the parameter has another name: "this.nHandle = ..." would run Ring's property setter machinery)
	func init  pHandle
		nHandle = pHandle

	# true for the null reference
	func isNull
		return nHandle = 0

	# Call a method by its name: oObject.callMethod("add", ["text"]). It works for every Java object and every overload (also the
	# arities that the class has no Ring method for), also when no class was generated.
	func callMethod  cMethod, aParameters
		if not islist(aParameters)
			aParameters = []
		ok
		return jFinish(java_do("call",jvJoin([nHandle,cMethod],aParameters)))

	# Read a public field
	func getField  cField
		return jFinish(java_do("get",[nHandle,cField]))

	# Write a public field
	func setField  cField, xValue
		java_do("set",[nHandle,cField,xValue])
		return self

	# toString() of the object
	func toString
		if nHandle = 0
			return "null"
		ok
		return java_do("tostring",[nHandle])

	# The name of the Java class of the object: "java.util.ArrayList" (the Ring function classname() is the name of the Ring class)
	func javaClassName
		return java_do("classname",[nHandle])

	# true when the object is an instance of the Java class or interface
	func instanceOf  cClass
		return java_do("instanceof",[nHandle,cClass]) = 1

	# equals() of Java: oObject.equalsTo(oOther)
	func equalsTo  oOther
		return java_do("equals",[nHandle,oOther.nHandle]) = 1

	# hashCode() of Java
	func hashCodeOf
		return java_do("hashcode",[nHandle])

	# Copy the items of an array, a collection, an iterable, an iterator or a map (a list of [key, value]) to a Ring list
	func toList
		return jFinish(java_do("tolist",[nHandle]))

	# Make a new Java object with any constructor of the class (the Ring class has an init() with the values of its main constructor):
	#   oObject.@New([ :initialCapacity = 50 ])   the constructor with these parameter names
	#   oObject.@New([ 10 ])                      the values in order (a text that is not a list is one value)
	#   oObject.@New(NULL)                        the constructor without values
	func @New  xParameters
		if not isattribute(self,"cJavaClass")
			raise("Java Error: @New() needs a class that was generated for a Java class")
		ok
		if islist(xParameters)
			if java_isnamed(xParameters)
				jvConstruct([cJavaClass,xParameters])
				return self
			ok
		but isstring(xParameters) and len(xParameters) = 0
			xParameters = []
		else
			xParameters = [xParameters]
		ok
		jvConstruct(jvJoin([cJavaClass],xParameters))
		return self

	# The same as @New: oObject.construct([ 10 ])
	func construct  xParameters
		return @New(xParameters)

	# A Java array item (for an object that is an array): oArray.item(1) is the first item (Ring counts from 1)
	func item  nIndex
		return jFinish(java_do("arrayget",[nHandle,nIndex - 1]))

	# Set the item nIndex (from 1) of a Java list or array
	func setItem  nIndex, xValue
		java_do("arrayset",[nHandle,nIndex - 1,xValue])
		return self

	# The number of items of a Java array
	func arrayLength
		return java_do("arraylen",[nHandle])

	# Release the reference kept by the bridge now (the object is not used after this). Ring releases it by itself when the last
	# variable that holds the object is gone (see oJavaGuard); this is only needed to let go of a big object at once.
	func javaRelease
		if nHandle != 0
			java_unguard(oJavaGuard)
			java_do("release",[nHandle])
			nHandle = 0
		ok

	# Use the handle of another object (the one that this object had is released)
	func jvReplace  nNewHandle
		if nHandle != 0
			java_unguard(oJavaGuard)
			java_later(nHandle)           # released with the next group of handles (no request now)
		ok
		nHandle = nNewHandle
		oJavaGuard = java_guard(nHandle)

	# Make the object with the constructor of the request ([class, values...]): the default object that the class body asked for is dropped first (when it was
	# not made yet, it never is)
	func jvConstruct  aRequest
		if nHandle != 0
			java_unguard(oJavaGuard)
			java_later(nHandle)
			nHandle = 0
		ok
		nHandle = java_do("new",aRequest)[2]
		oJavaGuard = java_guard(nHandle)

	# Take the handle of a Java object that was just returned: this is what makes a copy of a prototype object (see jWrap) the Ring object of it
	# (the guard is made inside a method of the object: Ring does not free a guard that is assigned from outside)
	func jvAttach  nNewHandle
		nHandle = nNewHandle
		oJavaGuard = java_guard(nNewHandle)

# An object that came from Java and has no generated class: it owns its handle (a plain JavaObject, as in new JavaObject(nHandle),
# is a reference that does not own it). The guard is made inside init: Ring does not free a guard that is assigned from outside the object.
class JavaOwned from JavaObject

	func init  pHandle
		nHandle = pHandle
		if pHandle != 0
			oJavaGuard = java_guard(pHandle)
		ok

# A Java class (for its static methods and fields): oMath = jClass("java.lang.Math")
class JavaClass

	cName = ""

	func init  pName
		cName = pName

	# Call a static method: oMath.callStatic("max",[3,9])
	func callStatic  cMethod, aParameters
		if not islist(aParameters)
			aParameters = []
		ok
		return jFinish(java_do("scall",jvJoin([cName,cMethod],aParameters)))

	# Read a static field: oMath.getStatic("PI")
	func getStatic  cField
		return jFinish(java_do("sget",[cName,cField]))

	# Write a static field
	func setStatic  cField, xValue
		java_do("sset",[cName,cField,xValue])
		return self

	# Make an object: oClass.newInstance([ "text" ])
	func newInstance  aParameters
		if not islist(aParameters)
			aParameters = []
		ok
		return jFinish(java_do("new",jvJoin([cName],aParameters)))

	# The members of the class as texts
	func describe
		return java_do("describe",[cName])

# A value of a Java type that Ring has no word for (see jInt, jLong, jChar ...)
class JavaTyped

	cJavaType = ""
	cJavaValue = ""

	func init  pType, pValue
		cJavaType = pType
		cJavaValue = pValue

# Ring code that Java can run (pass it where a Java interface is expected): see jCallback()
class JavaCallback

	cCode = ""

	func init  pCode
		cCode = pCode
