/*
	JavaLib - Queries: jQuery(source)

	A fluent query on a Ring list or on anything that Java can list (a collection, an array, a stream, an iterator, a map), like LINQ in RingDotNet and the streams of Java:

		aTop = jQuery([120,45,300,15,210]).filter("x >= 100").sortByDesc("x").limit(2).toList()      # [300,210]
		? jQuery(oNames).map("x.length()").sum("")                                                  # oNames: a Java list of texts

	The source is copied into a Ring list once (a Java object with its toList()), and the operators work on that list in Ring: the code that you pass runs in Ring and
	does not cross to Java for each item, so a query is much cheaper than a Java stream with Ring callbacks. Each operator gives a new query; the last
	operators (toList, count, sum, first ...) give the result.

	The code that an operator takes is either
	  - Ring code as text, an expression: x is the item (and y is the second value of the operators that have two: reduce, sorted with a comparison):  "x > 2",  "x.getName()"
	    (a text that has a newline or starts with return is the body of a function: "return x * 2"). It sees the global variables only, like the code of an event.
	  - the name of a Ring function that gets the item (two values for the operators that have two) and returns the result: "isBig"
	The code "x" and "y" always mean the variables (not functions with these names).
	Texts are compared like strcmp does (capital letters first), numbers by value, Java objects with compareTo() (sortBy) and equals() (distinct, union ...).
*/

# A query on xSource: a Ring list, a Java collection, array, stream, iterator or map (as [key, value] pairs), or another query
func jQuery  j_xSource
	return new JavaQuery(j_xSource)

# The numbers from nFrom to nTo, as a Ring list (counts down when nTo is smaller): jQuery(jRange(1,10)).filter("x % 2 = 0").toList()
func jRange  j_nFrom, j_nTo
	j_aOut = []
	if j_nFrom <= j_nTo
		for j_x = j_nFrom to j_nTo
			j_aOut + j_x
		next
	else
		for j_x = j_nFrom to j_nTo step -1
			j_aOut + j_x
		next
	ok
	return j_aOut

# The items of a source as a Ring list
func jvQuerySource  j_xSource
	if islist(j_xSource)
		return j_xSource
	ok
	if isobject(j_xSource)
		if isattribute(j_xSource,"aqItems")
			return j_xSource.items()
		ok
		if isattribute(j_xSource,"nHandle")
			return j_xSource.toList()
		ok
	ok
	raise("Java Error: a query is made on a Ring list or a Java collection, array, stream or map")

# The function that runs the code of an operator: the name of a Ring function (the text is an identifier) or a function made from the text (once for each text)
func jvLambda  j_xCode, j_nArgs
	if not isstring(j_xCode)
		raise("Java Error: the code of a query is the name of a Ring function or Ring code as text")
	ok
	if jvIsIdentifier(j_xCode) and j_xCode != "x" and j_xCode != "y"
		return j_xCode
	ok
	j_cKey = "" + j_nArgs + ":" + j_xCode
	j_nAt = find(aJavaLambdaKeys,j_cKey)
	if j_nAt > 0
		return aJavaLambdaNames[j_nAt]
	ok
	j_cName = "jvLambda" + (len(aJavaLambdaKeys) + 1)
	j_cParams = "x"
	if j_nArgs = 2
		j_cParams = "x, y"
	ok
	j_cBody = trim(j_xCode)
	if not (left(lower(j_cBody),6) = "return" or substr(j_cBody,nl) > 0)
		j_cBody = "return (" + j_cBody + ")"
	ok
	eval("func " + j_cName + " " + j_cParams + nl + j_cBody + nl)
	aJavaLambdaKeys + j_cKey
	aJavaLambdaNames + j_cName
	return j_cName

# Order of two values: -1, 0 or 1 (numbers by value, texts like strcmp, objects with compareTo, numbers before texts before objects)
func jvCompare  j_xA, j_xB
	if isnumber(j_xA) and isnumber(j_xB)
		if j_xA < j_xB
			return -1
		but j_xA > j_xB
			return 1
		ok
		return 0
	ok
	if isstring(j_xA) and isstring(j_xB)
		j_n = strcmp(j_xA,j_xB)
		if j_n < 0
			return -1
		but j_n > 0
			return 1
		ok
		return 0
	ok
	if isobject(j_xA) and isobject(j_xB)
		j_n = j_xA.compareTo(j_xB)
		if j_n < 0
			return -1
		but j_n > 0
			return 1
		ok
		return 0
	ok
	j_nA = jvTypeRank(j_xA)
	j_nB = jvTypeRank(j_xB)
	if j_nA < j_nB
		return -1
	but j_nA > j_nB
		return 1
	ok
	return 0

func jvTypeRank  j_xValue
	if isnumber(j_xValue)
		return 1
	but isstring(j_xValue)
		return 2
	but isobject(j_xValue)
		return 3
	ok
	return 4

# true when two values are the same: numbers and texts by value, Java objects with equals()
func jvSame  j_xA, j_xB
	if isobject(j_xA) or isobject(j_xB)
		if isobject(j_xA) and isobject(j_xB)
			return j_xA.equalsTo(j_xB)
		ok
		return false
	ok
	if islist(j_xA) or islist(j_xB)
		return false
	ok
	if isnumber(j_xA) and isnumber(j_xB)
		return j_xA = j_xB
	ok
	if isstring(j_xA) and isstring(j_xB)
		return j_xA = j_xB
	ok
	return false

# The text of a value: Java objects with toString()
func jvText  j_xValue
	if isobject(j_xValue)
		return j_xValue.toString()
	ok
	if isnumber(j_xValue)
		return "" + j_xValue
	ok
	return j_xValue

# The items sorted by the keys: j_aSpecs = [[function name or "", 1 for descending] ...]. A stable merge sort of the positions of the items.
func jvSortItems  j_aItems, j_aSpecs
	j_nItems = len(j_aItems)
	if j_nItems < 2
		return j_aItems
	ok
	j_nKeys = len(j_aSpecs)
	j_aKeys = []
	for j_k = 1 to j_nKeys
		j_cFunction = j_aSpecs[j_k][1]
		j_aOne = []
		if j_cFunction = ""
			j_aOne = j_aItems
		else
			for j_x in j_aItems
				j_aOne + call j_cFunction(j_x)
			next
		ok
		j_aKeys + j_aOne
	next
	j_aPositions = jvRange(j_nItems)
	j_aPositions = jvMergeSort(j_aPositions,j_aKeys,j_aSpecs)
	j_aOut = []
	for j_nAt in j_aPositions
		j_aOut + j_aItems[j_nAt]
	next
	return j_aOut

func jvRange  j_n
	j_aOut = []
	for j_x = 1 to j_n
		j_aOut + j_x
	next
	return j_aOut

# true when the item at position j_nA is not after the item at position j_nB (all the keys in order; the position decides at the end: the sort is stable)
func jvOrderLE  j_nA, j_nB, j_aKeys, j_aSpecs
	j_nKeys = len(j_aKeys)
	for j_k = 1 to j_nKeys
		j_n = jvCompare(j_aKeys[j_k][j_nA],j_aKeys[j_k][j_nB])
		if j_aSpecs[j_k][2] = 1
			j_n = -j_n
		ok
		if j_n < 0
			return true
		but j_n > 0
			return false
		ok
	next
	return j_nA <= j_nB

func jvMergeSort  j_aPositions, j_aKeys, j_aSpecs
	j_n = len(j_aPositions)
	if j_n < 2
		return j_aPositions
	ok
	j_nMiddle = floor(j_n / 2)
	j_aLeft = []
	j_aRight = []
	for j_x = 1 to j_nMiddle
		j_aLeft + j_aPositions[j_x]
	next
	for j_x = j_nMiddle + 1 to j_n
		j_aRight + j_aPositions[j_x]
	next
	j_aLeft = jvMergeSort(j_aLeft,j_aKeys,j_aSpecs)
	j_aRight = jvMergeSort(j_aRight,j_aKeys,j_aSpecs)
	j_nL = len(j_aLeft)
	j_nR = len(j_aRight)
	j_aOut = []
	j_a = 1
	j_b = 1
	while j_a <= j_nL and j_b <= j_nR
		if jvOrderLE(j_aLeft[j_a],j_aRight[j_b],j_aKeys,j_aSpecs)
			j_aOut + j_aLeft[j_a]
			j_a++
		else
			j_aOut + j_aRight[j_b]
			j_b++
		ok
	end
	while j_a <= j_nL
		j_aOut + j_aLeft[j_a]
		j_a++
	end
	while j_b <= j_nR
		j_aOut + j_aRight[j_b]
		j_b++
	end
	return j_aOut

# A set of values (numbers, texts and Java objects): where(x) gives the position of the value, add(x) puts it in when it is not there
class JavaValueSet

	aqValues = []
	aqHashes = []        # the hashCode() of the values that are Java objects (0 for the others)
	lqEmpty = 0          # the position of the empty text (find() of Ring does not look for it)

	# the position of the value in the set, or 0
	func where  q_xValue
		if isobject(q_xValue)
			q_nHash = q_xValue.hashCodeOf()
			q_nSize = len(aqValues)
			for q_x = 1 to q_nSize
				if aqHashes[q_x] = q_nHash and isobject(aqValues[q_x])
					if q_xValue.equalsTo(aqValues[q_x])
						return q_x
					ok
				ok
			next
			return 0
		ok
		if islist(q_xValue)
			return 0
		ok
		if isstring(q_xValue) and q_xValue = ""
			return lqEmpty
		ok
		q_nSize = len(aqValues)
		for q_x = 1 to q_nSize
			if jvSame(aqValues[q_x],q_xValue)
				return q_x
			ok
		next
		return 0

	# put the value in the set when it is not there; the position of the value
	func add  q_xValue
		q_nAt = where(q_xValue)
		if q_nAt > 0
			return q_nAt
		ok
		aqValues + q_xValue
		if isobject(q_xValue)
			aqHashes + q_xValue.hashCodeOf()
		else
			aqHashes + 0
		ok
		q_nAt = len(aqValues)
		if isstring(q_xValue) and q_xValue = ""
			lqEmpty = q_nAt
		ok
		return q_nAt

	func has  q_xValue
		return where(q_xValue) > 0

	func isNew  q_xValue
		return where(q_xValue) = 0

# The query: a list of items and, after sortBy, the keys that order it (the items are sorted when a next operator needs them)
class JavaQuery

	aqItems = []
	aqSort = []

	func init  q_xSource
		aqItems = jvQuerySource(q_xSource)
		return self

	# the items, in the order of sortBy / thenBy
	func items
		if len(aqSort) > 0
			aqItems = jvSortItems(aqItems,aqSort)
			aqSort = []
		ok
		return aqItems

	func jvNew  q_aItems
		q_oQuery = new JavaQuery([])
		q_oQuery.aqItems = q_aItems
		return q_oQuery

	# ---- operators that give a query

	# the items for which the code gives true
	func filter  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		q_aOut = []
		for q_xItem in items()
			if call q_cFunction(q_xItem)
				q_aOut + q_xItem
			ok
		next
		return jvNew(q_aOut)

	# the code applied to each item: the results are the new items
	func map  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		q_aOut = []
		for q_xItem in items()
			q_aOut + call q_cFunction(q_xItem)
		next
		return jvNew(q_aOut)

	# the code gives a list (or a Java collection) for each item: the lists are joined into one
	func flatMap  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		q_aOut = []
		for q_xItem in items()
			q_xResult = call q_cFunction(q_xItem)
			for q_xOne in jvQuerySource(q_xResult)
				q_aOut + q_xOne
			next
		next
		return jvNew(q_aOut)

	# sort by the value that the code gives for an item (stable: items with the same value keep their order)
	func sortBy  q_xCode
		q_oQuery = jvNew(items())
		q_oQuery.aqSort = [[jvLambda(q_xCode,1),0]]
		return q_oQuery

	# sort by the value that the code gives, the largest first
	func sortByDesc  q_xCode
		q_oQuery = jvNew(items())
		q_oQuery.aqSort = [[jvLambda(q_xCode,1),1]]
		return q_oQuery

	# after sortBy: items with the same value are sorted by another value
	func thenBy  q_xCode
		return jvThen(q_xCode,0)

	# after sortBy: items with the same value are sorted by another value, the largest first
	func thenByDesc  q_xCode
		return jvThen(q_xCode,1)

	func jvThen  q_xCode, q_nDesc
		if len(aqSort) = 0
			raise("Java Error: thenBy comes after sortBy")
		ok
		q_oQuery = jvNew(aqItems)
		q_aSpecs = aqSort
		q_aSpecs + [jvLambda(q_xCode,1),q_nDesc]
		q_oQuery.aqSort = q_aSpecs
		return q_oQuery

	# the items in their natural order (numbers by value, texts like strcmp, objects with compareTo())
	func sorted
		q_oQuery = jvNew(items())
		q_oQuery.aqSort = [["",0]]
		return q_oQuery

	# the items in the opposite order
	func reverse
		q_aItems = items()
		q_aOut = []
		q_nSize = len(q_aItems)
		for q_x = q_nSize to 1 step -1
			q_aOut + q_aItems[q_x]
		next
		return jvNew(q_aOut)

	# only the first nCount items
	func limit  q_nCount
		q_aItems = items()
		q_aOut = []
		q_nSize = len(q_aItems)
		if q_nCount < q_nSize
			q_nSize = q_nCount
		ok
		for q_x = 1 to q_nSize
			q_aOut + q_aItems[q_x]
		next
		return jvNew(q_aOut)

	# leave out the first nCount items
	func skip  q_nCount
		q_aItems = items()
		q_aOut = []
		q_nSize = len(q_aItems)
		for q_x = q_nCount + 1 to q_nSize
			q_aOut + q_aItems[q_x]
		next
		return jvNew(q_aOut)

	# the items from the start while the code gives true
	func takeWhile  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		q_aOut = []
		for q_xItem in items()
			if not call q_cFunction(q_xItem)
				exit
			ok
			q_aOut + q_xItem
		next
		return jvNew(q_aOut)

	# leave out the items from the start while the code gives true
	func dropWhile  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		q_aOut = []
		q_lDropping = true
		for q_xItem in items()
			if q_lDropping and call q_cFunction(q_xItem)
				loop
			ok
			q_lDropping = false
			q_aOut + q_xItem
		next
		return jvNew(q_aOut)

	# each value once (the first one stays)
	func distinct
		q_oSet = new JavaValueSet
		q_aOut = []
		for q_xItem in items()
			if q_oSet.isNew(q_xItem)
				q_oSet.add(q_xItem)
				q_aOut + q_xItem
			ok
		next
		return jvNew(q_aOut)

	# the items followed by the items of another source (a query, a list or a Java collection)
	func concat  q_xOther
		q_aOut = []
		for q_xItem in items()
			q_aOut + q_xItem
		next
		for q_xItem in jvQuerySource(q_xOther)
			q_aOut + q_xItem
		next
		return jvNew(q_aOut)

	# the values of both sources, each one once
	func union  q_xOther
		return concat(q_xOther).distinct()

	# the values that both sources have (each one once, in the order of this source)
	func intersect  q_xOther
		q_oOther = new JavaValueSet
		for q_xItem in jvQuerySource(q_xOther)
			q_oOther.add(q_xItem)
		next
		q_oSeen = new JavaValueSet
		q_aOut = []
		for q_xItem in items()
			if q_oOther.has(q_xItem) and q_oSeen.isNew(q_xItem)
				q_oSeen.add(q_xItem)
				q_aOut + q_xItem
			ok
		next
		return jvNew(q_aOut)

	# the values of this source that the other source does not have (each one once)
	func except  q_xOther
		q_oOther = new JavaValueSet
		for q_xItem in jvQuerySource(q_xOther)
			q_oOther.add(q_xItem)
		next
		q_oSeen = new JavaValueSet
		q_aOut = []
		for q_xItem in items()
			if q_oOther.isNew(q_xItem) and q_oSeen.isNew(q_xItem)
				q_oSeen.add(q_xItem)
				q_aOut + q_xItem
			ok
		next
		return jvNew(q_aOut)

	# the items in groups: a query of [key, [items...]] (the keys in the order of their first item)
	func groupBy  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		q_oKeys = new JavaValueSet
		q_aGroups = []
		for q_xItem in items()
			q_xKey = call q_cFunction(q_xItem)
			q_nAt = q_oKeys.add(q_xKey)
			if q_nAt > len(q_aGroups)
				q_aGroups + [q_xKey,[]]
			ok
			q_aGroups[q_nAt][2] + q_xItem
		next
		return jvNew(q_aGroups)

	# run the code for each item (a query is still returned)
	func each  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		for q_xItem in items()
			call q_cFunction(q_xItem)
		next
		return self

	# ---- operators that give a value

	# the items as a Ring list
	func toList
		return items()

	# the items as a Java ArrayList
	func toJava
		return jNew("java.util.ArrayList",[items()])

	# the items as a list of [key, value] pairs: the code gives the key (and the second code the value: the item when it is missing)
	func toMap  q_xKeyCode, q_xValueCode
		q_cKey = jvLambda(q_xKeyCode,1)
		q_cValue = ""
		if isstring(q_xValueCode) and q_xValueCode != ""
			q_cValue = jvLambda(q_xValueCode,1)
		ok
		q_oKeys = new JavaValueSet
		q_aOut = []
		for q_xItem in items()
			q_xKey = call q_cKey(q_xItem)
			q_xValue = q_xItem
			if q_cValue != ""
				q_xValue = call q_cValue(q_xItem)
			ok
			q_nAt = q_oKeys.add(q_xKey)
			if q_nAt > len(q_aOut)
				q_aOut + [q_xKey,q_xValue]
			else
				q_aOut[q_nAt][2] = q_xValue
			ok
		next
		return q_aOut

	# the number of items
	func count
		return len(items())

	# the number of items for which the code gives true
	func countWhere  q_xCode
		return filter(q_xCode).count()

	# True when the query has no items
	func isEmpty
		return len(items()) = 0

	# true when the code gives true for at least one item
	func anyMatch  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		for q_xItem in items()
			if call q_cFunction(q_xItem)
				return true
			ok
		next
		return false

	# true when the code gives true for every item (also when there are none)
	func allMatch  q_xCode
		q_cFunction = jvLambda(q_xCode,1)
		for q_xItem in items()
			if not call q_cFunction(q_xItem)
				return false
			ok
		next
		return true

	# true when the code gives true for no item
	func noneMatch  q_xCode
		return not anyMatch(q_xCode)

	# true when the source has the value
	func contains  q_xValue
		q_oSet = new JavaValueSet
		for q_xItem in items()
			q_oSet.add(q_xItem)
		next
		return q_oSet.has(q_xValue)

	# the first item (an error when there is none)
	func first
		q_aItems = items()
		if len(q_aItems) = 0
			raise("Java Error: the query has no items")
		ok
		return q_aItems[1]

	# the first item for which the code gives true (an error when there is none)
	func firstWhere  q_xCode
		return filter(q_xCode).first()

	# the first item, or the value when there is none
	func firstOr  q_xDefault
		q_aItems = items()
		if len(q_aItems) = 0
			return q_xDefault
		ok
		return q_aItems[1]

	# the last item (an error when there is none)
	func last
		q_aItems = items()
		if len(q_aItems) = 0
			raise("Java Error: the query has no items")
		ok
		return q_aItems[len(q_aItems)]

	# the item at the position nIndex (Ring counts from 1)
	func elementAt  q_nIndex
		q_aItems = items()
		if q_nIndex < 1 or q_nIndex > len(q_aItems)
			raise("Java Error: the position " + q_nIndex + " is not in the query")
		ok
		return q_aItems[q_nIndex]

	# the values that the code selects (the items themselves for ""), as a Ring list: used by sum, average, min and max
	func jvSelected  q_xCode
		if q_xCode = ""
			return items()
		ok
		return map(q_xCode).items()

	# the sum of the selected values ("" for the items themselves)
	func sum  q_xCode
		q_nTotal = 0
		for q_xValue in jvSelected(q_xCode)
			q_nTotal += q_xValue
		next
		return q_nTotal

	# the average of the selected values (an error when there are none)
	func average  q_xCode
		q_aValues = jvSelected(q_xCode)
		if len(q_aValues) = 0
			raise("Java Error: the query has no items")
		ok
		return sum(q_xCode) / len(q_aValues)

	# the smallest of the selected values (numbers, texts, or objects with compareTo)
	func min  q_xCode
		q_aValues = jvSelected(q_xCode)
		if len(q_aValues) = 0
			raise("Java Error: the query has no items")
		ok
		q_xMin = q_aValues[1]
		for q_xValue in q_aValues
			if jvCompare(q_xValue,q_xMin) < 0
				q_xMin = q_xValue
			ok
		next
		return q_xMin

	# the largest of the selected values
	func max  q_xCode
		q_aValues = jvSelected(q_xCode)
		if len(q_aValues) = 0
			raise("Java Error: the query has no items")
		ok
		q_xMax = q_aValues[1]
		for q_xValue in q_aValues
			if jvCompare(q_xValue,q_xMax) > 0
				q_xMax = q_xValue
			ok
		next
		return q_xMax

	# fold the items into one value: the code gets the result so far (x) and the item (y): reduce(0,"x + y")
	func reduce  q_xStart, q_xCode
		q_cFunction = jvLambda(q_xCode,2)
		q_xResult = q_xStart
		for q_xItem in items()
			q_xResult = call q_cFunction(q_xResult,q_xItem)
		next
		return q_xResult

	# the items as one text, with the separator between them (the objects with toString())
	func join  q_cSeparator
		q_cOut = ""
		q_lFirst = true
		for q_xItem in items()
			if not q_lFirst
				q_cOut += q_cSeparator
			ok
			q_cOut += jvText(q_xItem)
			q_lFirst = false
		next
		return q_cOut
