# jQuery: filter, sort, group and total a list (or any Java collection) with one chain
load "java.ring"
using {
	"java.util"
}

aPeople = [
	["Ali","Cairo",31],
	["Sara","Dubai",27],
	["Omar","Cairo",45],
	["Lina","Riyadh",38],
	["Zaid","Dubai",19]
]

# the code is Ring text: x is the item (a second value is y)
? "Over 25, by age, oldest first:"
for aPerson in jQuery(aPeople).filter("x[3] > 25").sortByDesc("x[3]").toList()
	? "  " + aPerson[1] + " (" + aPerson[3] + ")"
next

? "Names: " + jQuery(aPeople).sortBy("x[1]").map("x[1]").join(", ")
? "Average age: " + jQuery(aPeople).average("x[3]")
? "Oldest: " + jQuery(aPeople).sortByDesc("x[3]").first()[1]

? "By city:"
for aGroup in jQuery(aPeople).sortBy("x[2]").groupBy("x[2]").toList()
	? "  " + aGroup[1] + ": " + jQuery(aGroup[2]).map("x[1]").join(", ")
next

# a Java collection is a source too
oList = new ArrayList
oList.add("pear")
oList.add("fig")
oList.add("apple")
? jQuery(oList).sortBy("len(x)").join(" < ")
? jQuery(jRange(1,10)).filter("x % 2 = 0").map("x * x").join(" ")
