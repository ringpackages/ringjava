load "testlib.ring"
using {
	"java.lang"
	"java.util"
	"java.io"
	"java.nio.file"
	"java.time"
	"java.time.format"
	"java.nio.charset"
	"java.util.regex"
	"java.math"
}

# java.time
oDate = (new LocalDate).of(2024,2,29)
jtCheck("date",oDate.toString(),"2024-02-29")
jtCheck("plusDays",oDate.plusDays(1).toString(),"2024-03-01")
jtCheck("plusYears leap",oDate.plusYears(1).toString(),"2025-02-28")
jtCheck("dayOfWeek",oDate.getDayOfWeek().toString(),"THURSDAY")
jtCheck("isLeapYear",oDate.isLeapYear(),1)
jtCheck("lengthOfMonth",oDate.lengthOfMonth(),29)
oFmt = (new DateTimeFormatter).ofPattern("dd/MM/yyyy")
jtCheck("format",oDate.format(oFmt),"29/02/2024")
jtCheck("parse",(new LocalDate).parse("2020-01-31").getMonthValue(),1)
jtCheck("duration",(new Duration).ofMinutes(135).toHours(),2)
jtCheck("period",(new Period).between(oDate,(new LocalDate).of(2024,12,25)).getMonths(),9)

# text files
cFile = (new Files).createTempFile(["ringjava",".txt",[]]).toString()
oPath = (new Paths).@get(cFile)
(new Files).writeString([oPath,"line1" + nl + "line2" + nl + "ü",[]])
jtCheck("file size",(new Files).size(oPath),14)
jtCheck("readString",(new Files).readString(oPath),"line1" + nl + "line2" + nl + "ü")
aLines = (new Files).readAllLines(oPath).toList()
jtCheck("readAllLines",len(aLines),3)
jtCheck("line 2",aLines[2],"line2")
jtCheck("exists",(new Files).exists(oPath,[]),1)
(new Files).delete(oPath)
jtCheck("deleted",(new Files).exists(oPath,[]),0)

# readers and writers
oSW = new StringWriter
oPW = new PrintWriter(oSW)
oPW.println("a")
oPW.print("b")
oPW.flush()
cLS = (new System).lineSeparator()
jtCheck("writer",oSW.toString(),"a" + cLS + "b")
oReader = new BufferedReader(new StringReader("x" + nl + "y"))
jtCheck("readLine 1",oReader.readLine(),"x")
jtCheck("readLine 2",oReader.readLine(),"y")
jtCheck("readLine end",jIsNull(oReader.readLine()),true)

# java.io.File
oFile = new File("some" + "/" + "name.txt")
jtCheck("File name",oFile.getName(),"name.txt")
jtCheck("File exists",oFile.exists(),0)

# regex
oPattern = (new Pattern).compile("(\d+)-(\d+)")
oMatcher = oPattern.matcher("tel 12-345 end")
jtCheck("regex find",oMatcher.find(NULL),1)
jtCheck("regex group",oMatcher.group(2),"345")
jtCheck("matches",(new Pattern).matches("a.c","abc"),1)

# math
oBig = (new BigDecimal("1.10")).add(new BigDecimal("2.20"))
jtCheck("BigDecimal",oBig.toString(),"3.30")
jtCheck("BigInteger pow",(new BigInteger("2")).pow(100).toString(),"1267650600228229401496703205376")

# system and properties
jtCheck("property",(new System).getProperty("file.encoding"),"UTF-8")
jtCheck("java version",jVersion() != "",1)
jtCheck("getenv",(new System).getenv("PATH") != "",1)
jtCheck("currentTimeMillis",(new System).currentTimeMillis() > 1700000000000,1)

# the output of Java in the order of the output of Ring
jtSummary()
