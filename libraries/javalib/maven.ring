/*
	JavaLib - Maven packages

	jMaven("com.h2database:h2:2.2.224")        downloads the jar and its dependencies (Maven Central, checked with the SHA-1 of the repository), adds them to the class path
	jMavenClasses("com.h2database:h2:2.2.224") the same, and makes the Ring classes of the packages of the jar (once: they are kept in the cache) and loads them
	jMavenRepository("https://my.company/maven/")   another repository (a folder also works); they are tried before Maven Central
	jMavenCache("C:/mycache")                  where the jars are kept (default: ~/.ringjava/maven)
	jMavenOffline(true)                        use only the cache

	Coordinates are group:artifact:version (group:artifact gives the latest release; group:artifact:version:classifier for a classifier).
*/

aJavaMavenJars = []       # [ coordinates, [jars] ] pairs: every artifact that was resolved

# Find an artifact and its dependencies, add the jars to the class path and give the list of jars (the artifact first)
func jMaven  j_cCoords
	j_aJars = jFinish(java_do("mavenresolve",[j_cCoords]))
	for j_cJar in j_aJars
		java_do("classpath",[j_cJar])
	next
	aJavaMavenJars + [j_cCoords,j_aJars]
	return j_aJars

# jMaven and the Ring classes of the artifact: the classes of the packages in aPackages (every package of the jar when the list is empty)
func jMavenClasses  j_cCoords, j_aPackages
	j_aJars = jMaven(j_cCoords)
	return jGenerateClasses(j_aJars,j_aPackages,jvMavenFolder(j_cCoords))

# jMavenClasses with all the packages of the jar
func jMavenClassesAll  j_cCoords
	return jMavenClasses(j_cCoords,[])

# The Ring classes of the packages of a jar (aJars: the jar first, then the jars it needs): they are made into the folder (once: a folder that has
# classindex.txt is kept) and loaded. Gives the list of the packages.
func jGenerateClasses  j_aJars, j_aPackages, j_cFolder
	return jGenerateClassesAvoiding(j_aJars,j_aPackages,j_cFolder,[cJavaLibFolder + "generated/classindex.txt"])

# The same, with the class indexes (classindex.txt files) whose Ring class names the new classes must not take: a class that has the name of one of them gets
# the name of its package in front (the JDK classes are in the first index; the artifacts that were made before are always avoided)
func jGenerateClassesAvoiding  j_aJars, j_aPackages, j_cFolder, j_aAvoid
	if len(j_aPackages) = 0
		j_aPackages = jFinish(java_do("jarpackages",[j_aJars[1]]))
	ok
	j_lMissing = not fexists(j_cFolder + "classindex.txt")
	if not j_lMissing
		for j_cPackage in j_aPackages
			if not fexists(j_cFolder + j_cPackage + ".ring")
				j_lMissing = true
			ok
		next
	ok
	if j_lMissing
		java_do("generate",[j_cFolder,j_aJars,j_aPackages,j_aAvoid])
	ok
	for j_cPackage in j_aPackages
		if fexists(j_cFolder + j_cPackage + ".ring")
			jImportFrom(j_cFolder,j_cPackage)
		ok
	next
	return j_aPackages

func jvMavenFolder  j_cCoords
	j_cName = substr(j_cCoords,":","/")
	return substr(java_do("mavenconfig",["cache"]),"\","/") + "/generated/" + j_cName + "/"

# Another repository (an https address or a folder): it is tried before the ones that were added earlier
func jMavenRepository  j_cUrl
	return jFinish(java_do("mavenconfig",["repository",j_cUrl]))

# Only the repositories that jMavenRepository adds (not Maven Central)
func jMavenOnlyMyRepositories
	java_do("mavenconfig",["clearrepositories"])
	return true

# The folder where the jars are kept
func jMavenCache  j_cFolder
	return java_do("mavenconfig",["cache",j_cFolder])

# true: no download, only what the cache has
func jMavenOffline  j_lOn
	java_do("mavenconfig",["offline",j_lOn])
	return true

# false: no message when a jar is downloaded
func jMavenVerbose  j_lOn
	java_do("mavenconfig",["verbose",j_lOn])
	return true
