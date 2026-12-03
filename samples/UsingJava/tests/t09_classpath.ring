load "testlib.ring"

# a jar of your own: data/demo.jar (source: data/src/demo/Greeter.java, built with javac --release 17)
jtCheck("not on the class path",jExists("demo.Greeter"),false)
jClasspath("data/demo.jar")
jtCheck("on the class path",jExists("demo.Greeter"),true)

# the dynamic API
oGreeter = jNew("demo.Greeter",["Ring"])
jtCheck("jNew",oGreeter.callMethod("greet",[]),"Hello, Ring!")
jtCheck("overload by arity",oGreeter.callMethod("greet",["Java"]),"Hello, Java from Ring")
jtCheck("public field",oGreeter.getField("count"),2)
jtCheck("static method",jStatic("demo.Greeter","twice",[21]),42)
jtCheck("static field",jGetStatic("demo.Greeter","VERSION"),"1.0")
jtCheck("interface of the jar",oGreeter.callMethod("fire",[jCallback("onEvent")]),"got Ring 7 via onEvent")

# the Ring classes that GenRing.java made for the jar (data/gen/demo.ring)
jImportFrom("data/gen/","demo")
oG2 = new Greeter("Classes")
jtCheck("generated class",oG2.greet(NULL),"Hello, Classes!")
jtCheck("generated field",oG2.count,1)
jtCheck("generated static",(new Greeter).twice(5),10)
oG2.count = 10
jtCheck("generated field set",oG2.count,10)
jtCheck("the jar of the class",oG2.javaClassName(),"demo.Greeter")

jtSummary()

func onEvent aArgs
	return "got " + aArgs[1] + " " + aArgs[2] + " via " + cJavaMethod
