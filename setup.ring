# Installing the package = extracting one zip file into the Ring folder (faster than copying thousands of files)
load "ziplib.ring"

func main
	? "Extracting File : ringjava.zip"
	cDir = CurrentDir()
	chdir(exefolder()+"../extensions")
	zip_extract_allfiles("ringjava.zip","..")
	remove("ringjava.zip")
	if not isWindows()
		? "RingJava: the extension (ring_java) must be built for this system - see Building.md (sh extensions/ringjava/buildgcc.sh, or buildclang.sh on macOS; both need JAVA_HOME)"
		# the extension looks for the Java bridge next to the library, in ring/lib
		chdir(exefolder()+"../")
		systemSilent("mkdir -p lib")
		systemSilent("cp bin/ringjava.jar bin/paramnames.txt lib/")
	ok
	chdir(cDir)
