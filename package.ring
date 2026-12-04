aPackageInfo = [
	:name = "The RingJava Package",
	:description = "Our RingJava package (use Java classes and methods from Ring programs) using the Ring programming language",
	:folder = "ringjava",
	:developer = "Mahmoud Fayed",
	:email = "msfclipper@yahoo.com",
	:license = "MIT License",
	:version = "1.0.11",
	:ringversion = "1.28",
	:versions = 	[
		[
			:version = "1.0.11",
			:branch = "master"
		]
	],
	:libs = 	[
		[
			:name = "ringzip",
			:version = "1.0",
			:providerusername = ""
		]
	],
	:files = 	[
		"main.ring",
		"README.md",
		"Building.md",
		"setup.ring",
		"uninstall.ring"
	],
	:ringfolderfiles = 	[
		"extensions/ringjava.zip"
	],
	:run = "ring main.ring",
	:setup = "ring setup.ring",
	:remove = "ring uninstall.ring"
]
