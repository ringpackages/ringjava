# The Ring classes of a Maven package: jMavenClasses makes them once (they are kept in the cache) and loads them, so the classes are used with new
load "../../../bin/load/java.ring"

jMavenClasses("org.apache.commons:commons-lang3:3.14.0",["org.apache.commons.lang3"])
using { "org.apache.commons.lang3" }

oUtils = new StringUtils
? oUtils.center(["Ring",11,"*"])
? oUtils.repeat(["ab",3])
? oUtils.abbreviate(["RingJava lets Ring use Java",15])
