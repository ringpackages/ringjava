load "testlib.ring"

# Packages of Maven Central, used through the dynamic API. They are downloaded into the cache of jMaven
# the first time; when Maven Central cannot be reached and a package is not in the cache, its checks are skipped.

jMavenVerbose(false)

if jtPackage("gson","com.google.code.gson:gson:2.10.1")
	oJson = jStatic("com.google.gson.JsonParser","parseString",['{"name":"Ring","n":[1,2]}'])
	jtCheck("gson: parse and print",oJson.toString(),'{"name":"Ring","n":[1,2]}')
	oGson = jNew("com.google.gson.Gson",[])
	jtCheck("gson: toJson of a string",oGson.callMethod("toJson",["a b"]),'"a b"')
ok

if jtPackage("guava","com.google.guava:guava:33.0.0-jre")
	jtCheck("guava: Strings.repeat",jStatic("com.google.common.base.Strings","repeat",["ab",3]),"ababab")
	jtCheck("guava: Strings.padStart",jStatic("com.google.common.base.Strings","padStart",["7",3,"0"]),"007")
	jtCheck("guava: Ints.max",jStatic("com.google.common.primitives.Ints","max",[[3,9,4]]),9)
ok

if jtPackage("commons-io","commons-io:commons-io:2.15.1")
	jtCheck("commons-io: extension",jStatic("org.apache.commons.io.FilenameUtils","getExtension",["a/b/report.txt"]),"txt")
	jtCheck("commons-io: base name",jStatic("org.apache.commons.io.FilenameUtils","getBaseName",["a/b/report.txt"]),"report")
ok

if jtPackage("commons-csv","org.apache.commons:commons-csv:1.10.0")
	oFormat = jGetStatic("org.apache.commons.csv.CSVFormat","DEFAULT")
	oReader = jNew("java.io.StringReader",["a,b" + nl + '1,"x,y"'])
	oParser = oFormat.callMethod("parse",[oReader])
	nRows = 0
	cLast = ""
	oIt = oParser.callMethod("iterator",[])
	while oIt.callMethod("hasNext",[])
		oRec = oIt.callMethod("next",[])
		nRows++
		cLast = oRec.callMethod("get",[1])
	end
	jtCheck("commons-csv: rows",nRows,2)
	jtCheck("commons-csv: quoted field",cLast,"x,y")
ok

if jtPackage("commons-codec","commons-codec:commons-codec:1.16.0")
	jtCheck("commons-codec: md5",jStatic("org.apache.commons.codec.digest.DigestUtils","md5Hex",["abc"]),"900150983cd24fb0d6963f7d28e17f72")
	jtCheck("commons-codec: sha1",jStatic("org.apache.commons.codec.digest.DigestUtils","sha1Hex",["abc"]),"a9993e364706816aba3e25717850c26c9cd0d89d")
ok

if jtPackage("commons-text","org.apache.commons:commons-text:1.11.0")
	jtCheck("commons-text: escapeHtml4",jStatic("org.apache.commons.text.StringEscapeUtils","escapeHtml4",["<b>&</b>"]),"&lt;b&gt;&amp;&lt;/b&gt;")
	jtCheck("commons-text: capitalizeFully",jStatic("org.apache.commons.text.WordUtils","capitalizeFully",["hello wORLD"]),"Hello World")
ok

if jtPackage("snakeyaml","org.yaml:snakeyaml:2.2")
	oYaml = jNew("org.yaml.snakeyaml.Yaml",[])
	oMap = oYaml.callMethod("load",["name: Ring" + nl + "version: 1.28" + nl + "items: [a, b]"])
	jtCheck("snakeyaml: load",oMap.toString(),"{name=Ring, version=1.28, items=[a, b]}")
	jtCheck("snakeyaml: a key",oMap.callMethod("get",["name"]),"Ring")
ok

if jtPackage("joda-time","joda-time:joda-time:2.12.7")
	oDate = jNew("org.joda.time.LocalDate",[2024,2,28])
	jtCheck("joda-time: plusDays",oDate.callMethod("plusDays",[2]).toString(),"2024-03-01")
	jtCheck("joda-time: dayOfWeek",oDate.callMethod("getDayOfWeek",[]),3)
ok

if jtPackage("opencsv","com.opencsv:opencsv:5.9")
	oParser = jNew("com.opencsv.CSVParser",[])
	aFields = oParser.callMethod("parseLine",['a,"b,c",d'])
	jtCheck("opencsv: parseLine",aFields.toList(),["a","b,c","d"])
ok

if jtPackage("httpclient5","org.apache.httpcomponents.client5:httpclient5:5.3")
	oBuilder = jNew("org.apache.hc.core5.net.URIBuilder",["http://localhost/api"])
	oBuilder.callMethod("addParameter",["q","ring java"])
	jtCheck("httpclient5: URIBuilder",oBuilder.callMethod("build",[]).toString(),"http://localhost/api?q=ring%20java")
	oClient = jStatic("org.apache.hc.client5.http.impl.classic.HttpClients","createDefault",[])
	jtCheck("httpclient5: client",oClient.javaClassName() != "",true)
	oClient.callMethod("close",[])
ok

jtSummary()

# true when the package is on the class path (downloaded, or in the cache); false (and a note) when it cannot be had
func jtPackage cName, cCoordinates
	try
		jMaven(cCoordinates)
		return true
	catch
		? "  skipped " + cName + ": " + left(cCatchError,80)
		return false
	done
