load "testlib.ring"
# tools/javatools/bundle.ring: the generated classes next to a program made by ring2exe
cOut = currentdir() + "/_bundle"
removeFolder(cOut)
system('ring "' + currentdir() + '/../../../tools/javatools/bundle.ring" "' + cOut + '" java.util > ' + nullDevice())
cGen = cOut + "/javalib/generated/"
jtCheck("the package",fexists(cGen + "java.util.ring"),true)
jtCheck("java.lang is always there",fexists(cGen + "java.lang.ring"),true)
jtCheck("a package that java.lang needs",fexists(cGen + "java.lang.constant.ring"),true)
jtCheck("the index of the class names",fexists(cGen + "classindex.txt"),true)
jtCheck("only the wanted packages",fexists(cGen + "javax.swing.ring"),false)
# the library finds javalib/generated next to the program when it is not in its own folder (tested in the manual: Distributing programs)
cOwn = read(currentdir() + "/../../../libraries/javalib/generated/java.util.ring")
jtCheck("same file",read(cGen + "java.util.ring"),cOwn)
removeFolder(cOut)
jtCheck("the temporary folder is removed",direxists(cOut),false)
jtSummary()

func removeFolder cFolder
	if direxists(cFolder)
		if isWindows()
			system('rmdir /s /q "' + substr(cFolder,"/","\") + '"')
		else
			system('rm -r "' + cFolder + '"')
		ok
	ok

func nullDevice
	if isWindows()
		return "nul"
	ok
	return "/dev/null"
