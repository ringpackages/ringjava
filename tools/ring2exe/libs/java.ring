# ring2exe: the files of RingJava that are copied next to the program that is made (Ring2EXE program.ring -dist -java)
#
# Windows: ring_java.dll and ringjava.jar from ring/bin, and the folder bin/jre when it exists: a small Java runtime made by
#   ring tools/javatools/makeruntime.ring (jlink). With it the program runs on a computer that has no Java: ring_java finds the folder "jre" next to the library.
#   Without it the computer needs a JDK or JRE 17 or later (JAVA_HOME, or java on the PATH).
# Linux and macOS: libring_java.so (libring_java.dylib) and ringjava.jar from ring/lib; the computer needs Java 17 or later (the dependency below), or a runtime made by
#   makeruntime.ring (ring/lib/jre) and copied to the lib folder of the program under the name jre (ring2exe copies it on Windows only).
# The Ring classes of the Java packages (libraries/javalib/generated) are loaded by the program when it runs, so they are not part of the executable: after ring2exe run
#   ring tools/javatools/bundle.ring target/windows        (the folder javalib/generated is made next to the program; see the manual: Distributing programs).
#   The Maven cache (~/.ringjava/maven) is made on the computer that runs the program (the first run downloads the jars) unless the program uses jars that it carries (jClasspath).
aLibrary = [:name = :java ,
	 :title = "RingJava",
	 :windowsfiles = [
			"ring_java.dll",
			"ringjava.jar",
			"paramnames.txt"
	 ],
	 :windowsfolders = [
			"jre"
	 ],
	 :linuxfiles = [
			"libring_java.so",
			"ringjava.jar",
			"paramnames.txt"
	 ],
	 :macosxfiles = [
			"libring_java.dylib",
			"ringjava.jar",
			"paramnames.txt"
	 ],
	 :ubuntudep = "default-jre",
	 :fedoradep = "java-latest-openjdk",
	 :macosxdep = ""
	]
