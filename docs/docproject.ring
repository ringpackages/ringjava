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
	:bin = "../bin",
	:load = ["tools/shots.ring"],
	:shotlist = "javaShots",
	:galleries = [
		[ :name = "gui", :folder = "samples/UsingJava/gui", :prefix = "gui-", :run = "ring samples/UsingJava/gui/{file}", :delay = 2500 ],
		[ :name = "javafx", :folder = "samples/UsingJava/ecosystem", :needs = ["jJavaFX"], :prefix = "fx-", :run = "ring samples/UsingJava/ecosystem/{file}", :delay = 4000 ]
	],
	:pages = [
		["index","Overview","Start"],
		["getting-started","Getting started","Start"],
		["distribution","Installing and distributing","Start"],
		["concepts","Core concepts","Start"],
		["core-api","Core API","Using Java"],
		["callbacks-threads","Callbacks and threads","Using Java"],
		["gui","Windows and events","Using Java"],
		["samples","Samples with their output","Samples"],
		["gallery-gui","Swing samples","Samples"],
		["gallery-javafx","JavaFX sample","Samples"],
		["maven","Maven packages","The Java ecosystem"],
		["jdbc","Databases","The Java ecosystem"],
		["javafx","JavaFX","The Java ecosystem"],
		["rules-and-limits","Rules and limits","Inside"],
		["how-it-works","How it works","Inside"],
		["generator","The generator","Inside"],
		["testing","Tests","Inside"]
	]
]
