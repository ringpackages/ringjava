load "testlib.ring"

# A second batch of packages of Maven Central, used through the dynamic API (the first batch is t24). They are downloaded into the cache
# of jMaven the first time; when Maven Central cannot be reached and a package is not in the cache, its checks are skipped.

jMavenVerbose(false)

if jtPackage("commons-math3","org.apache.commons:commons-math3:3.6.1")
	oStats = jNew("org.apache.commons.math3.stat.descriptive.DescriptiveStatistics",[])
	for nValue in [2,4,4,4,5,5,7,9]
		oStats.callMethod("addValue",[nValue])
	next
	jtCheck("commons-math3: mean",oStats.callMethod("getMean",[]),5)
	jtCheck("commons-math3: standard deviation",floor(oStats.callMethod("getStandardDeviation",[]) * 100),213)
	jtCheck("commons-math3: gcd",jStatic("org.apache.commons.math3.util.ArithmeticUtils","gcd",[12,18]),6)
	jtCheck("commons-math3: binomial",jStatic("org.apache.commons.math3.util.CombinatoricsUtils","binomialCoefficient",[10,3]),120)
ok

if jtPackage("commons-compress","org.apache.commons:commons-compress:1.26.0")
	oOut = jNew("java.io.ByteArrayOutputStream",[])
	oGzip = jNew("org.apache.commons.compress.compressors.gzip.GzipCompressorOutputStream",[oOut])
	oGzip.callMethod("write",[jArray("byte",[104,105,104,105,104,105,104,105,104,105,104,105])])
	oGzip.callMethod("close",[])
	cBytes = oOut.callMethod("toByteArray",[])
	jtCheck("commons-compress: a gzip stream starts with 1f 8b",ascii(cBytes[1]) * 256 + ascii(cBytes[2]),8075)
	oIn = jNew("org.apache.commons.compress.compressors.gzip.GzipCompressorInputStream",[jNew("java.io.ByteArrayInputStream",[cBytes])])
	jtCheck("commons-compress: and back",jStatic("org.apache.commons.io.IOUtils","toString",[oIn,"UTF-8"]),"hihihihihihi")
ok

if jtPackage("commons-collections4","org.apache.commons:commons-collections4:4.4")
	oBag = jNew("org.apache.commons.collections4.bag.HashBag",[])
	oBag.callMethod("add",["a"])
	oBag.callMethod("add",["a"])
	oBag.callMethod("add",["b"])
	jtCheck("commons-collections4: a bag counts",oBag.callMethod("getCount",["a"]),2)
	oMap = jNew("org.apache.commons.collections4.bidimap.DualHashBidiMap",[])
	oMap.callMethod("put",["k","v"])
	jtCheck("commons-collections4: a map in both directions",oMap.callMethod("getKey",["v"]),"k")
ok

if jtPackage("commons-validator","commons-validator:commons-validator:1.8.0")
	oEmail = jStatic("org.apache.commons.validator.routines.EmailValidator","getInstance",[])
	jtCheck("commons-validator: an email",oEmail.callMethod("isValid",["a@b.com"]),true)
	jtCheck("commons-validator: a wrong email",oEmail.callMethod("isValid",["a@@b"]),false)
	oIban = jStatic("org.apache.commons.validator.routines.IBANValidator","getInstance",[])
	jtCheck("commons-validator: an IBAN",oIban.callMethod("isValid",["DE89370400440532013000"]),true)
ok

if jtPackage("icu4j","com.ibm.icu:icu4j:74.2")
	oTransliterator = jStatic("com.ibm.icu.text.Transliterator","getInstance",["Any-Latin; Latin-ASCII"])
	jtCheck("icu4j: transliterate Cyrillic",oTransliterator.callMethod("transliterate",["Москва"]),"Moskva")
	oFormat = jStatic("com.ibm.icu.text.NumberFormat","getInstance",[jNew("java.util.Locale",["de"])])
	jtCheck("icu4j: a German number",oFormat.callMethod("format",[1234567.891]),"1.234.567,891")
ok

if jtPackage("bouncycastle","org.bouncycastle:bcprov-jdk18on:1.77")
	oDigest = jNew("org.bouncycastle.crypto.digests.SHA3Digest",[256])
	jtCheck("bouncycastle: the digest",oDigest.callMethod("getAlgorithmName",[]),"SHA3-256")
	oDigest.callMethod("update",[jArray("byte",[97,98,99]),0,3])
	oResult = jArray("byte",list(32))
	oDigest.callMethod("doFinal",[oResult,0])         # the result is written into the array that was passed
	jtCheck("bouncycastle: SHA3-256 of abc, in the array",jStatic("org.bouncycastle.util.encoders.Hex","toHexString",[oResult]),"3a985da74fe225b2045c172d6bd390bd855f086e3e9d525b46bfe24511431532")
ok

if jtPackage("jbcrypt","org.mindrot:jbcrypt:0.4")
	cHash = jStatic("org.mindrot.jbcrypt.BCrypt","hashpw",["secret",jStatic("org.mindrot.jbcrypt.BCrypt","gensalt",[4])])
	jtCheck("jbcrypt: a hash",left(cHash,7),"$2a$04$")
	jtCheck("jbcrypt: the right password",jStatic("org.mindrot.jbcrypt.BCrypt","checkpw",["secret",cHash]),true)
	jtCheck("jbcrypt: a wrong password",jStatic("org.mindrot.jbcrypt.BCrypt","checkpw",["nope",cHash]),false)
ok

if jtPackage("okhttp","com.squareup.okhttp3:okhttp:4.12.0")
	oUrl = jStatic("okhttp3.HttpUrl","get",["https://example.com/a?x=1"])
	jtCheck("okhttp: host",oUrl.callMethod("host",[]),"example.com")
	jtCheck("okhttp: a query parameter",oUrl.callMethod("queryParameter",["x"]),"1")
	oBuilder = oUrl.callMethod("newBuilder",[])
	oBuilder.callMethod("addQueryParameter",["q","ring java"])
	jtCheck("okhttp: a built address",oBuilder.callMethod("build",[]).toString(),"https://example.com/a?x=1&q=ring%20java")
ok

if jtPackage("org.json","org.json:json:20240303")
	oObject = jNew("org.json.JSONObject",['{"name":"Ring","n":[1,2]}'])
	jtCheck("org.json: a string",oObject.callMethod("getString",["name"]),"Ring")
	jtCheck("org.json: an array",oObject.callMethod("getJSONArray",["n"]).callMethod("length",[]),2)
	jtCheck("org.json: print",oObject.toString(),'{"name":"Ring","n":[1,2]}')
ok

if jtPackage("mustache","com.github.spullara.mustache.java:compiler:0.9.10")
	oFactory = jNew("com.github.mustachejava.DefaultMustacheFactory",[])
	oTemplate = oFactory.callMethod("compile",[jNew("java.io.StringReader",["Hello {{name}}!"]),"t"])
	oWriter = jNew("java.io.StringWriter",[])
	oScope = jNew("java.util.HashMap",[])
	oScope.callMethod("put",["name","Ring"])
	oTemplate.callMethod("execute",[oWriter,oScope]).callMethod("flush",[])
	jtCheck("mustache: a template",oWriter.toString(),"Hello Ring!")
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
