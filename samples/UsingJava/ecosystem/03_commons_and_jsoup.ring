# Two libraries from Maven Central: Apache Commons Lang (used through the dynamic API) and jsoup, HTML parsing (with its Ring classes)
load "java.ring"

jMaven("org.apache.commons:commons-lang3:3.14.0")
cStringUtils = "org.apache.commons.lang3.StringUtils"
? jStatic(cStringUtils,"capitalize",["ring and java"])
? jStatic(cStringUtils,"reverse",["RingJava"])
? jStatic(cStringUtils,"leftPad",["7",3,"0"])
? jStatic(cStringUtils,"isNumeric",["12345"])

jMavenClasses("org.jsoup:jsoup:1.17.2",["org.jsoup","org.jsoup.nodes","org.jsoup.select"])
using {
	"org.jsoup"
	"org.jsoup.nodes"
	"org.jsoup.select"
}

oDoc = (new Jsoup).parse("<html><body><h1>Title</h1><a href='/one'>One</a><a href='/two'>Two</a></body></html>")
? oDoc.select("h1").text()
aLinks = oDoc.select("a").toList()
for oLink in aLinks
	? oLink.text(NULL) + " -> " + oLink.attr("href")
next
