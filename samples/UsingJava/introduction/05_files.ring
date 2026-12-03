# Files and paths with java.nio.file and java.io
load "java.ring"

using {
	"java.lang"
	"java.io"
	"java.nio.file"
}

oFiles = new Files
oPath = oFiles.createTempFile(["ringjava",".txt",[]])
? "temp file: " + oPath.getFileName().toString()

oFiles.writeString([oPath,"first line" + nl + "second line" + nl + "third line",[]])
? oFiles.size(oPath)
? oFiles.readString(oPath)

aLines = oFiles.readAllLines(oPath).toList()
for cLine in aLines
	? "> " + cLine
next

oWriter = new PrintWriter(new FileWriter(oPath.toString()))
oWriter.@println("written with a PrintWriter")
oWriter.close()
oReader = new BufferedReader(new FileReader(oPath.toString()))
? oReader.readLine()
oReader.close()

oFiles.delete(oPath)
? oFiles.exists(oPath,[])                   # 0
