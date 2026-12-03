# The documentation project of RingJava, built with ringdoc:
#
#     cd docs
#     ringdoc build [--refresh]       the site (docs/site)
#     ringdoc pdf                     the PDF
#     ringdoc check                   links, files, outputs

aDocProject = [
	:name = "RingJava",
	:tagline = "for Ring",
	:logo = "J",
	:description = "Use Java classes and methods from Ring programs",
	:footer = "RingJava - use Java classes and methods from Ring programs.",
	:source = "src",
	:output = "site",
	:root = "..",
	:pages = [
		["index","Overview","Start"],
		["getting-started","Getting started","Start"],
		["concepts","Core concepts","Start"],
		["rules-and-limits","Rules and limits","Start"],
		["core-api","Core API","Using Java"],
		["callbacks-threads","Callbacks and threads","Using Java"],
		["gui","Windows and events","Using Java"],
		["maven","Maven packages","The Java ecosystem"],
		["jdbc","Databases","The Java ecosystem"],
		["javafx","JavaFX","The Java ecosystem"],
		["how-it-works","How it works","Inside"],
		["generator","The generator","Inside"],
		["testing","Tests","Inside"],
		["roadmap","Roadmap","Inside"]
	]
]
