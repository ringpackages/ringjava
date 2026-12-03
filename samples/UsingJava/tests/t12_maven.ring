load "testlib.ring"
# Maven: the resolver is tested with a repository in a folder (data/mavenrepo), so the test needs no network.
# app 1.0 has a parent POM, properties, dependencyManagement with an imported BOM, a version range, an exclusion, an optional dependency,
# a test dependency, a profile for Windows and one for Unix, and lib-b 2.0 declared by itself (it wins over the lib-b 1.0 of lib-a).

cCache = jStatic("java.nio.file.Files","createTempDirectory",["ringjava-maven",[]]).toString()
jMavenCache(cCache)
jMavenOnlyMyRepositories()
jMavenRepository(currentdir() + "/data/mavenrepo")
jMavenVerbose(false)

aJars = jMaven("com.example:app:1.0")
cJoined = ""
for cJar in aJars
	cJoined += cJar + nl
next
jtCheck("the artifact comes first",right(aJars[1],11),"app-1.0.jar")
jtCheck("lib-a from the managed version",substr(cJoined,"lib-a-1.0.jar") > 0,true)
jtCheck("lib-c (a dependency of lib-a)",substr(cJoined,"lib-c-1.0.jar") > 0,true)
jtCheck("lib-bom (version from an imported BOM)",substr(cJoined,"lib-bom-1.0.jar") > 0,true)
jtCheck("the nearest lib-b wins",substr(cJoined,"lib-b-2.0.jar") > 0 and (substr(cJoined,"lib-b-1.0.jar") = 0),true)
jtCheck("exclusion",(substr(cJoined,"lib-excluded") = 0),true)
jtCheck("optional dependency",(substr(cJoined,"lib-optional") = 0),true)
jtCheck("test dependency",(substr(cJoined,"lib-test") = 0),true)
if iswindows()
	jtCheck("profile for Windows",substr(cJoined,"lib-windows") > 0 and (substr(cJoined,"lib-unix") = 0),true)
else
	jtCheck("profile for Unix",substr(cJoined,"lib-unix") > 0 and (substr(cJoined,"lib-windows") = 0),true)
ok
jtCheck("the jars are in the cache",substr(substr(aJars[1],"\","/"),substr(cCache,"\","/")) > 0,true)

# the classes of the jars are on the class path
jtCheck("class of lib-b",jStatic("com.example.b.B","id",[]),"lib-b 2.0")
jtCheck("class of lib-c",jStatic("com.example.c.C","id",[]),"lib-c 1.0")

# without a version: the latest release from maven-metadata.xml
jtCheck("latest release",right(jMaven("com.example:app")[1],11),"app-1.0.jar")

# the cache is enough the second time
jMavenOffline(true)
jtCheck("from the cache",len(jMaven("com.example:app:1.0")) > 3,true)
jtRaises('jMaven("com.example:lib-b:3.0")',"No POM")
jMavenOffline(false)

# errors
jtRaises('jMaven("com.example:nothing:1.0")',"No POM")
jtRaises('jMaven("com.example:badsum:1.0")',"SHA-1")
jtRaises('jMaven("nothing")',"Maven coordinates")

# the Ring classes of an artifact
aPackages = jMavenClasses("com.example:lib-c:1.0",[])
jtCheck("generated packages",aPackages,["com.example.c"])
using {
	"com.example.c"
}
jtCheck("generated class",(new C).id(),"lib-c 1.0")
jtSummary()
