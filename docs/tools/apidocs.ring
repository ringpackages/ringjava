# The class reference: docs/src/api.html (the index) and docs/src/api-<package>.html (one page for each package) are written by
# tools/javatools/GenRing.java (the option --api) together with the Ring classes, so they say exactly how each Java member is called from Ring.
# The index is a page of the sidebar; the package pages are hidden pages (reached from the index), found and searched by ringdoc.

func javaApiPages

	aFiles = dir(hereFolder() + "/src")
	aNames = []
	for aFile in aFiles
		cName = aFile[1]
		if left(cName,4) = "api-" and right(cName,5) = ".html"
			aNames + left(cName,len(cName) - 5)
		ok
	next
	aNames = sort(aNames)
	for cName in aNames
		aDocPages + [cName,substr(cName,5),"Reference","hidden"]
	next
