load "testlib.ring"
# an object that is several interfaces at once: a class that has no Ring class (it is not public) and implements Runnable and Comparable
using {
	"java.lang"
	"java.nio.file"
	"java.util"
}
Files = new Files

cSource = '
package demo;
class Both implements Runnable, Comparable<Both>, java.util.function.Supplier<String> {
	static int runs = 0;
	public void run() { runs++; }
	public int compareTo(Both other) { return 7; }
	public String get() { return "supplied"; }
}'
cMaker = '
package demo;
public class Maker {
	public static Object make() { return new Both(); }
	public static int runs() { return Both.runs; }
}'
oFolder = Files.createTempDirectory(["mixins",[]])
oSourceFolder = oFolder.resolve("demo")
Files.createDirectory(oSourceFolder,[])
oBoth = oSourceFolder.resolve("Both.java")
oMaker = oSourceFolder.resolve("Maker.java")
Files.writeString([oBoth,cSource,[]])
Files.writeString([oMaker,cMaker,[]])
oCompiler = jStatic("javax.tools.ToolProvider","getSystemJavaCompiler",[])
jtCheck("compiled",oCompiler.callMethod("run",[NULL,NULL,NULL,[ oBoth.toString(), oMaker.toString() ]]),0)
jClasspath(oFolder.toString())

oObject = jStatic("demo.Maker","make",[])
jtCheck("the class is combined",substr(lower(classname(oObject)),"javamix") > 0,true)
oObject.run()                                       # Runnable
oObject.run()
jtCheck("a method of the first interface",jStatic("demo.Maker","runs",[]),2)
jtCheck("a method of the second",oObject.compareTo(oObject),7)
jtCheck("a method of the third",oObject.@get(),"supplied")
jtCheck("a method of Object",isstring(oObject.toString()),true)
oSame = jStatic("demo.Maker","make",[])
jtCheck("the class is made once",classname(oSame),classname(oObject))
jtCheck("the object is passed back to Java",jStatic("java.util.Objects","isNull",[oObject]),0)

# List.of gives a class that is not public: its super class (AbstractCollection) and List are combined, so the methods of both work
oList = jStatic("java.util.List","of",[1,2,3])
jtCheck("size of Collection",oList.size(),3)
jtCheck("get of List",oList.@get(1),2)
jtCheck("contains",oList.contains(3),1)
# an ordinary public class is not combined
oArray = new ArrayList
jtCheck("not combined",substr(lower(classname(oArray)),"javamix"),0)
jtSummary()
