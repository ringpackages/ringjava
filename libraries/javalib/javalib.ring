/*
	JavaLib - Use Java classes and methods from Ring programs (through the RingJava extension)

	load "java.ring"
	using {
		"java.util"
		"java.lang"			# the generated classes of a package are loaded when the package is named
	}

	oList = new ArrayList
	oList.add("Ring")
	? oList.size()

	The files of this library:
		globals.ring      the global variables (the registers of the classes, the marks of the wire format)
		functions.ring    the j... functions: jNew, jStatic, jClass, jImport, jCallback, jInt ... and the packing of values
		gui.ring          Swing and AWT: jGui, jMainLoop, jInvokeLater, jTimer, jMessage ...
		maven.ring        Maven packages: jMaven, jMavenClasses, jMavenRepository ...
		jdbc.ring         databases: jSqlConnect, jSqlQuery, jSqlExec
		javafx.ring       JavaFX: jJavaFX
		statics.ring      the global objects System, Math, Integer, String ... for static methods and constants
		classes.ring      JavaObject (the reference to a Java object), JavaClass, JavaTyped, JavaCallback
		query.ring        jQuery(source): filter, map, sortBy, groupBy ... on a Ring list or a Java collection
		data.ring         JavaDatabase: tables, rows and queries on any JDBC database (like RingDatabase of RingDotNet)
		web.ring          JavaWebServer (the web server of the JDK), jHttpGet/jHttpPost and jWebJson
		swing.ring        jWindow, jButton, jRow, jGrid, jMenuBar ... builders of Swing windows, and JCanvas, a drawing surface
		using.ring        using { } (imports packages)
		generated/        the Ring classes of the Java packages (made by tools/javatools/GenRing.java: do not edit them)
*/

# Folder of this library (jImport loads the generated classes from its "generated" folder)
cJavaLibFolder = filename()

load "../../extensions/ringjava/java.ring"
load "globals.ring"
load "functions.ring"
load "classes.ring"
load "gui.ring"
load "maven.ring"
load "jdbc.ring"
load "javafx.ring"
load "query.ring"
load "swing.ring"
load "charts.ring"
load "data.ring"
load "web.ring"
load "using.ring"

# Keep only the folder (with a trailing "/") of the path above
cJavaLibFolder = jFolderOf(cJavaLibFolder)

# A program made by ring2exe: the library is inside the program and the generated classes are in the folder javalib/generated next to it
# (tools/javatools/bundle.ring puts them there)
if not direxists(cJavaLibFolder + "generated")
	if direxists(exefolder() + "javalib/generated")
		cJavaLibFolder = exefolder() + "javalib/"
	but direxists(currentdir() + "/javalib/generated")
		cJavaLibFolder = currentdir() + "/javalib/"
	ok
ok

# The global objects of the classes of java.lang: System.currentTimeMillis(), Math.max(3,9), Integer.MAX_VALUE (see statics.ring)
load "statics.ring"

# using {
#	"java.util"
#	"java.io"
# } imports packages (see using.ring)
using = new UsingClass
