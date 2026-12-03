load "testlib.ring"
using {
	"java.lang"
	"java.util"
}

# a Java exception is a Ring error
jtRaises('(new Integer).parseInt("abc")',"NumberFormatException")
jtRaises('(new Integer).parseInt("abc")','For input string: "abc"')
oList = new ArrayList
jtRaises('oList.@get(5)',"IndexOutOfBoundsException")
jtRaises('(new Objects).requireNonNull(jNull())',"NullPointerException")

# the message names the class, the method and the candidates
jtRaises('oList.callMethod("noSuchMethod",[])',"Java method not found")
jtRaises('jNew("java.util.ArrayList",["a","b","c"])',"No constructor of java.util.ArrayList")
jtRaises('jNew("no.such.Class",[])',"Java class not found")
jtRaises('jNew("java.util.List",[])',"interface")
jtRaises('jStatic("java.lang.Math","max",["a","b"])',"No overload")

# the exception object
try
	(new Integer).parseInt("x")
catch
	oEx = jLastException()
	jtCheck("last exception class",oEx.javaClassName(),"java.lang.NumberFormatException")
	jtCheck("last exception message",oEx.getMessage(),'For input string: "x"')
done

# try/catch continues the program, the JVM stays healthy
jtCheck("after errors",(new Math).max(1,2),2)

# a null object
oNull = jNull()
jtRaises('oNull.callMethod("size",[])',"null")

# a field that does not exist
jtRaises('jNew("java.awt.Point",[1,2]).getField("NOPE")',"Java field not found")

# the JVM options and the JDK have to come before the first call
jtRaises('jUseJDK("C:/x")',"started already")

jtSummary()
