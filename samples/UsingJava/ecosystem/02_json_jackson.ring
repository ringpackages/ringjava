# JSON with Jackson. jackson-databind and its dependencies (core, annotations) come from Maven Central: jMavenClasses finds them all and makes the Ring classes.
load "../../../bin/load/java.ring"

jMavenClasses("com.fasterxml.jackson.core:jackson-databind:2.17.0",["com.fasterxml.jackson.databind"])
using {
	"com.fasterxml.jackson.databind"
	"java.util"
}

oMapper = new ObjectMapper
cJson = '{ "name": "RingJava", "tags": ["ring", "java"], "version": { "major": 1, "minor": 0 } }'
oTree = oMapper.readTree(cJson)
? oTree.@get("name").asText(NULL)
? oTree.@get("version").@get("minor").asInt(NULL)
for oTag in oTree.@get("tags").toList()
	? "tag: " + oTag.asText(NULL)
next

# a Java Map -> JSON text
oMap = new LinkedHashMap
oMap.@put("language","Ring")
oMap.@put("year",2016)
? oMapper.writeValueAsString(oMap)
