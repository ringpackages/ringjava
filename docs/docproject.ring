# The documentation project of RingJava, built with ringdoc:
#
#     cd docs
#     ringdoc build [--refresh]       the site (docs/site)
#     ringdoc pdf                     the PDF
#     ringdoc check                   links, files, outputs

# The functions that start with jv are internal: {{functions:}} leaves them out
aJavaHide = []
aJavaFiles = dir("../libraries/javalib")
for cJavaFile in aJavaFiles
	if not cJavaFile[2] and right(cJavaFile[1],5) = ".ring"
		aJavaLines = str2list(substr(read("../libraries/javalib/" + cJavaFile[1]),char(13),""))
		cJavaClass = ""
		for cJavaLine in aJavaLines
			if left(cJavaLine,6) = "class "
				cJavaClass = str2list(substr(trim(cJavaLine)," ",nl))[2]
			ok
			if left(trim(cJavaLine),7) = "func jv"
				cJavaWords = str2list(substr(trim(cJavaLine)," ",nl))
				aJavaHide + cJavaWords[2]
				if cJavaClass != "" and left(cJavaLine,1) = char(9)
					aJavaHide + (cJavaClass + "." + cJavaWords[2])
				ok
			ok
		next
	ok
next

aDocProject = [
	:name = "RingJava",
	:tagline = "for Ring",
	:logo = "J",
	:description = "Use Java classes and methods from Ring programs",
	:footer = "RingJava - use Java classes and methods from Ring programs.",
	:hide = aJavaHide,
	:source = "src",
	:output = "site",
	:root = "..",
	:bin = "../bin",
	:load = ["tools/shots.ring","tools/apidocs.ring","tools/overview.ring"],
	:directives = [ ["stats","statsHtml"] ],
	:placeholders = "javaPlaceholders",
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
		["how-it-works","How it works","Start"],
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
		["tut-22-queries","Queries","Tutorials"],
		["tut-23-builders","Window builders","Tutorials"],
		["tut-24-javadatabase","JavaDatabase","Tutorials"],
		["tut-25-webserver","A web server","Tutorials"],
		["tut-26-csv-report","A CSV report","Tutorials"],
		["tut-27-images","Images","Tutorials"],
		["tut-28-json-api","A JSON API","Tutorials"],
		["core-api","Core API","Using Java"],
		["queries","Queries","Using Java"],
		["callbacks-threads","Callbacks and threads","Using Java"],
		["gui","Windows and events","Using Java"],
		["builders","Window builders","Using Java"],
		["charts","Charts and drawing","Using Java"],
		["applications","Applications","Samples"],
		["samples","Samples with their output","Samples"],
		["gallery","Gallery","Samples"],
		["gallery-gui","Swing samples","Samples"],
		["gallery-javafx","JavaFX sample","Samples"],
		["maven","Maven packages","The Java ecosystem"],
		["maven-audit","Maven packages tried","The Java ecosystem"],
		["jdbc","Databases","The Java ecosystem"],
		["web","Web server","The Java ecosystem"],
		["javafx","JavaFX","The Java ecosystem"],
		["rules-and-limits","Rules and limits","Inside"],
		["generator","The generator","Inside"],
		["testing","Tests","Inside"],
		["reference","Function index","Reference"],
		["api","Class reference","Reference"],
		["ring-intro","Quick introduction to Ring","Appendix"],
		["troubleshooting","Troubleshooting","Appendix"]
	]
]
