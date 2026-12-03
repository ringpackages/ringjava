# Tutorial 2: text - String, StringBuilder, String.format and regular expressions
load "java.ring"

using {
	"java.lang"
	"java.util.regex"
}

Pattern = new Pattern

cSentence = "  Ring meets Java, and Java meets Ring  "

# Ring first: the basics are Ring functions
? upper(trim(cSentence))

# a Java String object has all the methods of Java
oText = new String(trim(cSentence))
? oText.length()
? oText.toLowerCase(NULL)
? oText.indexOf("Java")
? oText.contains("meets")
? oText.replace("Java","Kotlin")
? oText.startsWith("Ring")
? oText.substring([5,10])

# static helpers: no object is needed
? String.join("-",["a","b","c"])
? String.format(["%s has %d letters and costs %.2f",["Ring",4,9.5]])
? String.valueOf(2.5)

# StringBuilder grows in place: use it for long texts
oSB = new StringBuilder
for nI = 1 to 5
	oSB.append(nI).append(",")
next
oSB.setLength(oSB.length() - 1)
? oSB.toString()
? oSB.reverse().toString()

# regular expressions: Pattern and Matcher
oPattern = Pattern.compile("[a-z]+@[a-z]+\.com")
oMatcher = oPattern.matcher("mail ann@site.com or bob@work.com today")
while oMatcher.find(NULL)
	? "found: " + oMatcher.group(NULL)
end
? Pattern.matches("^[0-9]+$","12345")
? Pattern.matches("^[0-9]+$","12x45")
? oText.replaceAll("[aeiou]","*")

# Unicode: Ring text is UTF-8, Java text is UTF-16, the conversion is automatic
oArabic = new String("مرحبا")
? oArabic.length()
? oArabic.toUpperCase(NULL)
