# Loads the generated file of every package to find syntax errors: ring tools/javatools/checkgenerated.ring
load "../../libraries/javalib/javalib.ring"

aFiles = dir(cJavaLibFolder + "generated")
nOk = 0
aBad = []
for aFile in aFiles
	cName = aFile[1]
	if right(cName,5) = ".ring" and cName != "classindex.ring"
		cPackage = left(cName,len(cName) - 5)
		try
			jImport(cPackage)
			nOk++
		catch
			aBad + [cPackage,cCatchError]
		done
	ok
next
? "" + nOk + " packages loaded, " + len(aBad) + " failed"
for aItem in aBad
	? aItem[1] + ": " + aItem[2]
next
? "classes registered: " + len(aJavaClassMap)
