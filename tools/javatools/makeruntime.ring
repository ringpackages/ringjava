# Makes a small Java runtime for programs that are given to other people (ring2exe -java): ring tools/javatools/makeruntime.ring [folder] [modules]
#
# jlink of the JDK builds a runtime with only the modules that the program needs. The folder (default: ring/bin/jre; ring/lib/jre on Linux and macOS) is found by ring_java next to the library, before JAVA_HOME,
# so the program runs on a computer that has no Java. The default modules are java.se (all the standard modules, about 60 MB for Windows), the ones that Maven packages
# often need, jdk.httpserver (com.sun.net.httpserver) and jdk.compiler (javax.tools: compile Java from Ring); a program that uses only java.base and java.desktop can use the modules "java.base,java.desktop,java.logging,java.sql" for a smaller folder.
#
#   ring makeruntime.ring                           bin/jre with java.se
#   ring makeruntime.ring ../../bin/jre java.base,java.desktop,java.logging
#
# Needs a JDK (JAVA_HOME, RINGJAVA_HOME or bin/ringjava.cfg) that has the jmods folder.

func main

	cHere = substr(filename(),"\","/")
	cHere = left(cHere,len(cHere) - len(lastPart(cHere)))
	cFolder = cHere + "../../bin/jre"
	if not isWindows()
		cFolder = cHere + "../../lib/jre"          # Linux and macOS: the library is in lib
	ok
	cModules = "java.se,jdk.unsupported,jdk.crypto.ec,jdk.localedata,jdk.httpserver,jdk.compiler"
	if len(sysargv) >= 3
		cFolder = sysargv[3]
	ok
	if len(sysargv) >= 4
		cModules = sysargv[4]
	ok
	cJdk = findJdk(cHere)
	if cJdk = ""
		? "No JDK found: set JAVA_HOME (or RINGJAVA_HOME, or the first line of bin/ringjava.cfg)"
		return
	ok
	if not direxists(cJdk + "/jmods")
		? "The folder " + cJdk + " has no jmods: jlink needs a full JDK"
		return
	ok
	if direxists(cFolder)
		? "Removing the old folder " + cFolder
		if isWindows()
			system('rmdir /s /q "' + substr(cFolder,"/","\") + '"')
		else
			system('rm -rf "' + cFolder + '"')
		ok
	ok
	cJlink = cJdk + "/bin/jlink"
	cCommand = '"' + cJlink + '" --add-modules ' + cModules + ' --strip-debug --no-header-files --no-man-pages --compress zip-6 --output "' + cFolder + '"'
	? cCommand
	if isWindows()
		cCommand = '"' + cCommand + '"'      # cmd.exe removes the first and the last quote of a command that starts with a quote
	ok
	system(cCommand)
	if fexists(cFolder + "/release")
		? "Runtime made: " + cFolder
	else
		? "jlink did not make the runtime"
	ok

func findJdk cHere

	for cName in ["RINGJAVA_HOME","JAVA_HOME"]
		cValue = sysget(cName)
		if cValue != "" and direxists(cValue + "/jmods")
			return substr(cValue,"\","/")
		ok
	next
	cConfig = cHere + "../../bin/ringjava.cfg"
	if fexists(cConfig)
		cLine = trim(str2list(read(cConfig))[1])
		if cLine != "" and direxists(cLine + "/jmods")
			return substr(cLine,"\","/")
		ok
	ok
	return ""

func lastPart cPath

	nPos = len(cPath)
	while nPos > 0 and cPath[nPos] != "/"
		nPos--
	end
	return right(cPath,len(cPath) - nPos)
