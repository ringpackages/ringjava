load "testlib.ring"
# every tutorial and every application runs without an error (the windows close by themselves)
cRoot = currentdir() + "/../"
aFolders = [ "tutorials", "applications" ]

for cFolder in aFolders
	aRuns = []
	if cFolder = "tutorials"
		for aFile in dir(cRoot + cFolder)
			if not aFile[2] and left(aFile[1],2) = "ch" and right(aFile[1],5) = ".ring"
				aRuns + [cRoot + cFolder, aFile[1]]
			ok
		next
	else
		for aDir in dir(cRoot + cFolder)
			if aDir[2] and find(["Contacts","WebApi"],aDir[1]) = 0         # the console programs have no window to close: t25 runs them with --selftest
				aRuns + [cRoot + cFolder + "/" + aDir[1], aDir[1] + ".ring"]
			ok
		next
	ok
	for aRun in aRuns
		cOutFile = currentdir() + "/_run.txt"
		cCommand = 'cd "' + aRun[1] + '" && ring ' + aRun[2] + ' > "' + cOutFile + '" 2>&1'
		if isWindows()
			cCommand = 'set RINGJAVA_AUTOCLOSE=1500&& ' + substr(cCommand,"/","\")
			cCommand = substr(cCommand,"\\","\")
		else
			cCommand = 'export RINGJAVA_AUTOCLOSE=1500 && ' + cCommand        # (the variable before cd would not reach ring)
		ok
		system(cCommand)
		cText = read(cOutFile)
		lBad = substr(cText,"Error") or substr(cText,"Exception")
		if aRun[2] = "ch07_errors.ring"            # this tutorial shows errors on purpose
			jtCheck("ch07 shows a caught exception",substr(cText,"caught: Java Exception") > 0,true)
			lBad = 0
		ok
		jtCheck(cFolder + "/" + aRun[2] + " runs without an error",lBad,0)
		if lBad
			? left(cText,300)
		ok
	next
next
if fexists(currentdir() + "/_run.txt")
	remove(currentdir() + "/_run.txt")
ok
jtCheck("no picture is left behind",fexists(cRoot + "tutorials/painting.png"),false)
jtSummary()
