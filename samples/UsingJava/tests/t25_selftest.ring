load "testlib.ring"
# every application started with --selftest runs its own checks (it presses its buttons and compares what it shows) and ends with status 0.
# The applications load "java.ring": a temporary java.ring in the folder of the application loads this clone, so the package need not be installed.
cRoot = currentdir() + "/../applications/"
cLibrary = currentdir() + "/../../../libraries/javalib/javalib.ring"
aApps = dir(cRoot)
for aApp in aApps
	if aApp[2]
		cName = aApp[1]
		write(cRoot + cName + "/java.ring",'load "' + cLibrary + '"' + nl)
		cOut = currentdir() + "/_selftest.txt"
		if isWindows()
			cCommand = 'cd /d "' + substr(cRoot + cName,"/","\") + '" && ring ' + cName + '.ring --selftest > "' + substr(cOut,"/","\") + '" 2>&1'
		else
			cCommand = 'cd "' + cRoot + cName + '" && ring ' + cName + '.ring --selftest > "' + cOut + '" 2>&1'
		ok
		nStatus = system(cCommand)
		remove(cRoot + cName + "/java.ring")
		aLines = str2list(substr(read(cOut),char(13),""))
		remove(cOut)
		cLast = ""
		for cLine in aLines
			if right(trim(cLine),6) = "failed"
				cLast = trim(cLine)
			ok
		next
		jtCheck(cName + ": no check failed",substr(cLast,", 0 failed") > 0,1)
		jtCheck(cName + ": status",nStatus,0)
	ok
next
jtSummary()
