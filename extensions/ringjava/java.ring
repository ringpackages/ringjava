# RingJava: the C extension (ring_java) loads the JVM and the Java bridge (ringjava.jar) next to it, in ring/bin
cJavaExtFolder = substr(filename(),"\","/")
for nJavaX = len(cJavaExtFolder) to 1 step -1
	if cJavaExtFolder[nJavaX] = "/"
		cJavaExtFolder = left(cJavaExtFolder,nJavaX)
		exit
	ok
next
if isWindows()
	LoadLib(cJavaExtFolder + "../../bin/ring_java.dll")
but ismacosx()
	LoadLib(cJavaExtFolder + "../../lib/libring_java.dylib")
else
	LoadLib(cJavaExtFolder + "../../lib/libring_java.so")
ok
