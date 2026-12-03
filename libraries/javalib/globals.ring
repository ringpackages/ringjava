/*
	JavaLib - Global variables
*/

# The first item of a Java object that comes back from the extension: [ C_JAVA_MARK, handle, class name ]
C_JAVA_MARK = char(1)

# The classes that the generated files registered:
#   aJavaClassMap[Java class name]       -> the Ring class (registered by the generated files)
#   aJavaNameMap[lower case Ring class]  -> its Java class name (used by jNew("ArrayList",...))
aJavaClassMap = []
aJavaNameMap = []

# The packages that were imported, and the answer of jvFindClass for each Java class (the classes of the objects that come back are
# found by their own name, then by the chain of their super classes and interfaces)
aJavaImported = []
aJavaWrapCache = []

# The handle of the Java object that a Ring object is made for (set while an object that came from Java is wrapped)
nJavaWrapHandle = 0
oJavaNew = ""

# The arguments and the name of the method of the callback that runs (see jDispatchCallback)
aJavaArgs = []
cJavaMethod = ""
xJavaResult = ""

# Names that Ring reserves: a Java method or field with one of these names is written with a _ at the end (get -> get_)
aJavaKeywords = ["if","to","or","and","not","for","foreach","new","func","from","next","load","else","see","while","ok","class",
	"return","but","end","give","bye","exit","try","catch","done","switch","on","other","off","in","loop","package","import",
	"private","step","do","again","call","elseif","put","get","case","def","endfunc","endclass","endpackage","endif","endfor",
	"endwhile","endswitch","endtry","function","endfunction","break","continue","this","self","super","main","init","operator",
	"bracestart","braceexpreval","braceerror","bracenewline","braceend","changeringkeyword","changeringoperator","loadsyntax",
	"enablehashcomments","disablehashcomments"]

# The JDK folder and the options of the JVM (see jUseJDK and jOptions)
cJavaHome = ""
aJavaOptions = []
