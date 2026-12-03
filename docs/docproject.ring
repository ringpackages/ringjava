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
	:load = ["tools/shots.ring","tools/apidocs.ring"],
	:prebuild = "javaApiPages",
	:shotlist = "javaShots",
	:galleries = [
		[ :name = "gui", :folder = "samples/UsingJava/gui", :prefix = "gui-", :run = "ring samples/UsingJava/gui/{file}", :delay = 2500 ],
		[ :name = "apps", :folder = "samples/UsingJava/applications", :layout = "folders", :prefix = "app-",
		  :run = "cd samples/UsingJava/applications/{folder}  then  ring {file}", :delay = 3000 ],
		[ :name = "javafx", :folder = "samples/UsingJava/ecosystem", :needs = ["jJavaFX"], :prefix = "fx-", :run = "ring samples/UsingJava/ecosystem/{file}", :delay = 4000 ]
	],
	:pages = [
		["index","Overview","Start"],
		["getting-started","Getting started","Start"],
		["distribution","Installing and distributing","Start"],
		["concepts","Core concepts","Start"],
		["core-api","Core API","Using Java"],
		["queries","Queries","Using Java"],
		["callbacks-threads","Callbacks and threads","Using Java"],
		["gui","Windows and events","Using Java"],
		["builders","Window builders","Using Java"],
		["tutorials","Tutorials home","Tutorials"],
		["tut-01-first-look","A first look","Tutorials"],
		["tut-02-text","Text","Tutorials"],
		["tut-03-numbers","Numbers","Tutorials"],
		["tut-04-collections","Collections and streams","Tutorials"],
		["tut-05-dates","Dates and times","Tutorials"],
		["tut-06-files","Files and folders","Tutorials"],
		["tut-07-errors","When things go wrong","Tutorials"],
		["tut-08-callbacks","Ring code that Java runs","Tutorials"],
		["tut-09-threads","Threads","Tutorials"],
		["tut-10-http","HTTP","Tutorials"],
		["tut-11-security","Hashing and encryption","Tutorials"],
		["tut-12-database","A database","Tutorials"],
		["tut-13-json","JSON with Jackson","Tutorials"],
		["tut-14-html","HTML with jsoup","Tutorials"],
		["tut-15-own-class","Your own Java class","Tutorials"],
		["tut-16-window","A first window","Tutorials"],
		["tut-17-controls","Controls","Tutorials"],
		["tut-18-layouts","Layouts","Tutorials"],
		["tut-19-menus-dialogs","Menus and dialogs","Tutorials"],
		["tut-20-painting","Drawing and images","Tutorials"],
		["tut-21-animation","Animation","Tutorials"],
		["applications","Applications","Samples"],
		["samples","Samples with their output","Samples"],
		["gallery-gui","Swing samples","Samples"],
		["gallery-javafx","JavaFX sample","Samples"],
		["maven","Maven packages","The Java ecosystem"],
		["jdbc","Databases","The Java ecosystem"],
		["web","Web server","The Java ecosystem"],
		["javafx","JavaFX","The Java ecosystem"],
		["api","Class reference","Reference"],
		["rules-and-limits","Rules and limits","Inside"],
		["how-it-works","How it works","Inside"],
		["generator","The generator","Inside"],
		["testing","Tests","Inside"]
	]
]
