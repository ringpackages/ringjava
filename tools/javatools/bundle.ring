# Puts the Ring classes of the Java packages next to a program made by ring2exe:
#
#     ring2exe myprogram.ring -dist -java
#     ring tools/javatools/bundle.ring target/windows [package ...]
#
# The folder javalib/generated is made in the folder of the program (target/windows, or target/linux/bin ...); the library finds it there (the library inside the program
# looks first for its own folder, then for javalib/generated next to the program). Without package names all the packages are copied (about 14 MB). With names only
# these packages and the packages that they need are copied: ring tools/javatools/bundle.ring target/windows java.lang java.util java.io
# The packages of a program are the ones named in using { } (java.lang is always needed).
# The classes of Maven packages are made at run time in ~/.ringjava/maven (jMavenClasses) on the computer that runs the program.

func main

	cHere = substr(filename(),"\","/")
	cHere = left(cHere,len(cHere) - len(lastPart(cHere)))
	cSource = cHere + "../../libraries/javalib/generated/"
	if len(sysargv) < 3
		? "Usage: ring bundle.ring <the folder of the program> [package ...]"
		return
	ok
	cTarget = substr(sysargv[3],"\","/")
	if right(cTarget,1) != "/"
		cTarget += "/"
	ok
	cTarget += "javalib/generated/"
	aWanted = []
	for nArg = 4 to len(sysargv)
		aWanted + sysargv[nArg]
	next
	aFiles = []
	if len(aWanted) = 0
		aLoop32 = dir(cSource)
		for aFile in aLoop32
			if right(aFile[1],5) = ".ring" or aFile[1] = "classindex.txt"
				aFiles + aFile[1]
			ok
		next
	else
		aFiles + "classindex.txt"
		aDone = []
		for cPackage in aWanted
			addPackage(cPackage,cSource,aFiles,aDone)
		next
		if find(aDone,"java.lang") = 0
			addPackage("java.lang",cSource,aFiles,aDone)
		ok
	ok
	makeFolder(cTarget)
	for cFile in aFiles
		write(cTarget + cFile,read(cSource + cFile))
	next
	? "" + len(aFiles) + " files -> " + cTarget

# the file of a package and, recursively, the packages that it imports with jImport("...")
func addPackage cPackage,cSource,aFiles,aDone

	if find(aDone,cPackage) > 0
		return
	ok
	aDone + cPackage
	cFile = cPackage + ".ring"
	if not fexists(cSource + cFile)
		? "No generated classes for the package " + cPackage
		return
	ok
	aFiles + cFile
	aLoop66 = str2list(read(cSource + cFile))
	for cLine in aLoop66
		cLine = trim(cLine)
		if left(cLine,9) = 'jImport("'
			addPackage(substr(cLine,10,len(cLine) - 11),cSource,aFiles,aDone)
		ok
	next

func makeFolder cFolder

	if not direxists(cFolder)
		if isWindows()
			system("mkdir " + substr(cFolder,"/","\"))
		else
			system("mkdir -p " + cFolder)
		ok
	ok

func lastPart cPath

	nPos = len(cPath)
	while nPos > 0 and cPath[nPos] != "/"
		nPos--
	end
	return right(cPath,len(cPath) - nPos)
