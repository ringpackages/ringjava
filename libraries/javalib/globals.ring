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
aJavaProtos = []               # an object of each Ring class without a handle (jWrap copies it)
lJavaProto = false             # true while a prototype is made: the class body makes no Java object
aJavaMixes = []                # the combined classes that were made (see jvMixFactory)

# The handle of the Java object that a Ring object is made for (set while an object that came from Java is wrapped)
nJavaWrapHandle = 0
oJavaNew = ""

# The arguments and the name of the method of the callback that runs (see jDispatchCallback)
aJavaArgs = []
cJavaMethod = ""
xJavaResult = ""

# Names that Ring does not accept after a dot: a Java method or field with one of these names starts with @ (get -> @get)
aJavaKeywords = ["if","or","and","not","for","foreach","new","func","next","load","see","while","class","return","end","give","bye","exit",
	"try","switch","loop","package","import","private","do","call","elseif","put","get","def","endfunc","endclass","endpackage","endif",
	"endfor","endwhile","endswitch","endtry","function","endfunction","break","continue","self","changeringkeyword","changeringoperator",
	"loadsyntax","enablehashcomments","disablehashcomments","init","classname"]

# The JDK folder and the options of the JVM (see jUseJDK and jOptions)
cJavaHome = ""
aJavaOptions = []

# Swing/AWT (gui.ring)
lJavaGuiStarted = false
lJavaLoopStop = false
lJavaGuiOff = false            # true after jGuiMode(false): using { "javax.swing" } does not call jGui()
lJavaStaticsLoading = false   # true while statics.ring makes its objects: they have no Java object (the JVM does not start)
aJavaTimers = []
nJavaGuiKind = 0          # 0 usual, 1 Swing, 2 JavaFX
nJavaAutoCloseAt = 0

# The functions that jQuery makes from the Ring code of its operators (query.ring): the code and the name of the function
aJavaLambdaKeys = []
aJavaLambdaNames = []

# The Swing classes were loaded by the builders (swing.ring)
lJavaSwingReady = false

# The web helpers (web.ring): the classes are loaded, the servers of the program and the answer that jHttpGet waits for
lJavaWebReady = false
aJavaWebServers = []
oJavaHttpClient = ""             # the one HttpClient that jHttpGet and the others share (made at the first request)
