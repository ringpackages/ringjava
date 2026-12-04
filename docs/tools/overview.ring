# The numbers of the Overview page: {{stats}} (the cells) and the placeholders @APPS@, @CLASSES@, @PACKAGES@, @TUTORIALS@, @MAVEN@.
# They are counted from the files of the package when the site is built, so they never go out of date.

# [placeholder, text] pairs for ringdoc
func javaPlaceholders

	aStats = javaStats()
	return [["@APPS@","" + aStats[:apps]],["@CLASSES@",aStats[:classes]],["@PACKAGES@","" + aStats[:packages]],["@TUTORIALS@","" + aStats[:tutorials]],["@MAVEN@","" + aStats[:maven]]]

# {{stats}}
func statsHtml cText

	aStats = javaStats()
	aCells = [["Packages",aStats[:packages]],["Ring classes",aStats[:classes]],["Tutorials",aStats[:tutorials]],["Swing samples",aStats[:gui]],["Applications",aStats[:apps]],["Maven packages tried",aStats[:maven]],["Test files",aStats[:tests]]]
	cCells = ""
	for aCell in aCells
		cCells += '<div class="stat"><b>' + aCell[2] + "</b><span>" + aCell[1] + "</span></div>"
	next
	return '<div class="stats">' + cCells + "</div>"

func javaStats

	cRoot = hereFolder() + "/.."
	nPackages = 0
	for aFile in dir(cRoot + "/libraries/javalib/generated")
		if not aFile[2] and right(aFile[1],5) = ".ring"
			nPackages++
		ok
	next
	nClasses = len(str2list(substr(read(cRoot + "/libraries/javalib/generated/classindex.txt"),char(13),"")))
	nTutorials = javaCountFiles(cRoot + "/samples/UsingJava/tutorials","ch","")
	nGui = javaCountFiles(cRoot + "/samples/UsingJava/gui","","")
	nTests = javaCountFiles(cRoot + "/samples/UsingJava/tests","t",".ring") - javaCountFiles(cRoot + "/samples/UsingJava/tests","testlib",".ring")
	nApps = 0
	for aDir in dir(cRoot + "/samples/UsingJava/applications")
		if aDir[2]
			nApps++
		ok
	next
	nMaven = javaCountMaven(cRoot + "/samples/UsingJava/tests/t24_maven_central.ring") + javaCountMaven(cRoot + "/samples/UsingJava/tests/t27_maven_central2.ring")
	return [:packages = nPackages, :classes = javaThousands(nClasses), :tutorials = nTutorials, :gui = nGui, :apps = nApps, :maven = nMaven, :tests = nTests]

# the files of a folder whose name starts with cPrefix and ends with cSuffix (and is a .ring file)
func javaCountFiles cFolder, cPrefix, cSuffix

	nCount = 0
	for aFile in dir(cFolder)
		cName = aFile[1]
		if aFile[2] or right(cName,5) != ".ring"
			loop
		ok
		if cPrefix != "" and left(cName,len(cPrefix)) != cPrefix
			loop
		ok
		if cSuffix != "" and right(cName,len(cSuffix)) != cSuffix
			loop
		ok
		nCount++
	next
	return nCount

# the packages of a Maven test: its if jtPackage("...") lines
func javaCountMaven cFile

	cText = read(cFile)
	cMark = 'if jtPackage("'
	return (len(cText) - len(substr(cText,cMark,""))) / len(cMark)

func javaThousands nNumber

	cText = "" + floor(nNumber)
	if len(cText) > 3
		cText = left(cText,len(cText) - 3) + "," + right(cText,3)
	ok
	return cText
