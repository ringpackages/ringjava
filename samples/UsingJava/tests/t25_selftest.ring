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

# a selfTest() that raises an error is a failure, and the program ends (it does not go on to the main loop)
cBad = currentdir() + "/_badselftest.ring"
write(cBad,'load "' + cLibrary + '"' + nl + 'jAutoClose()' + nl + '? "reached the main loop"' + nl + 'func selfTest' + nl + '	return 1 / 0' + nl)
cOut = currentdir() + "/_selftest.txt"
if isWindows()
	nBad = system('ring _badselftest.ring --selftest > "' + substr(cOut,"/","\") + '" 2>&1')
else
	nBad = system('ring _badselftest.ring --selftest > "' + cOut + '" 2>&1')
ok
cText = read(cOut)
remove(cOut)
remove(cBad)
jtCheck("a selfTest that raises: the error is reported",substr(cText,"FAIL selfTest() raised an error") > 0,1)
jtCheck("a selfTest that raises: the program ends",substr(cText,"reached the main loop"),0)
jtCheck("a selfTest that raises: the status is not 0",nBad != 0,1)
jtSummary()
