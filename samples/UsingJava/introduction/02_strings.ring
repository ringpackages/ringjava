# The String and StringBuilder classes of Java
load "../../../bin/load/java.ring"

using {
	"java.lang"
}

oText = new String("Ring and Java")
? oText.toUpperCase(NULL)                       # RING AND JAVA
? oText.length()                            # 13
? oText.indexOf("and")                      # 5
? oText.substring(5)                        # and Java
? oText.substring([5,8])                    # and: the other version of substring has two values (name_2)
? oText.replace("Java","Ring")              # Ring and Ring
? oText.contains("Java")                    # 1
? oText.split(" ").toList()                 # a Java array as a Ring list

? String.join("-",["a","b","c"])      # a-b-c: a Ring list for a Java array
? String.format(["%s has %d letters",["Ring",4]])
? String.format(["%08.3f",[3.14159]])   # 0003.142

# Unicode text is UTF-8 in Ring and UTF-16 in Java: the conversion is automatic
oArabic = new String("مرحبا")
? oArabic.length()                          # 5 letters (not the bytes)
