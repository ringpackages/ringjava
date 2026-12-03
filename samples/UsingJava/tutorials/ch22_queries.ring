# Tutorial 22: queries - filter, sort, group and total a list with jQuery
load "java.ring"

using {
	"java.util"
}

# 1. a list of rows: [name, city, age]
aPeople = [
	["Ali","Cairo",31],
	["Sara","Dubai",27],
	["Omar","Cairo",45],
	["Lina","Riyadh",38],
	["Zaid","Dubai",19]
]

# 2. filter and sort: the code of an operator is Ring text, x is the item
aOlder = jQuery(aPeople).filter("x[3] > 25").sortByDesc("x[3]").toList()
for aPerson in aOlder
	? aPerson[1] + " " + aPerson[3]
next

# 3. map, join and the values of a list
? jQuery(aPeople).sortBy("x[1]").map("x[1]").join(", ")
? "average age " + jQuery(aPeople).average("x[3]")
? "oldest " + jQuery(aPeople).sortByDesc("x[3]").first()[1]
? "anyone under 20? " + jQuery(aPeople).anyMatch("x[3] < 20")

# 4. group by a key: a list of [key, items]
for aGroup in jQuery(aPeople).sortBy("x[2]").groupBy("x[2]").toList()
	? aGroup[1] + ": " + jQuery(aGroup[2]).map("x[1]").join(", ")
next

# 5. sorting by two keys; the sort is stable
? jQuery(aPeople).sortBy("x[2]").thenByDesc("x[3]").map("x[1]").join(" ")

# 6. a function can be the operator: its name is given as text
? jQuery(jRange(1,10)).filter("isEven").map("x * x").join(" ")

# 7. a Java collection is a source too
oWords = new ArrayList
oWords.add("pear")
oWords.add("fig")
oWords.add("apple")
? jQuery(oWords).sortBy("len(x)").join(" < ")

# 8. reduce: x is the result so far and y the next item
? jQuery(jRange(1,5)).reduce(1,"x * y")

func isEven x
	return x % 2 = 0
