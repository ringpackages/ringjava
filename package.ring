aPackageInfo = [
	:name = "The RingJava Package",
	:description = "Our RingJava package (use Java classes and methods from Ring programs) using the Ring programming language",
	:folder = "ringjava",
	:developer = "Mahmoud Fayed",
	:email = "msfclipper@yahoo.com",
	:license = "MIT License",
	:version = "0.1.0",
	:ringversion = "1.28",
	:versions = 	[
		[
			:version = "0.1.0",
			:branch = "master"
		]
	],
	:libs = 	[

	],
	:files = 	[
		"main.ring",
		"README.md",
		"Building.md"
	],
	:ringfolderfiles = 	[
		"bin/ring_java.dll",
		"bin/ringjava.jar",
		"bin/load/java.ring",
		"extensions/ringjava",
		"libraries/javalib",
		"samples/UsingJava"
	],
	:run = "ring main.ring"
]
