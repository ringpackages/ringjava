/*
	JavaFX is not part of the JDK: it comes from Maven Central (org.openjfx). jJavaFX() downloads the jars of this computer's platform
	(javafx-base, javafx-graphics, javafx-controls), starts the toolkit and puts the program in GUI mode (like jGui() does for Swing): the calls of Ring
	run on the JavaFX application thread, and the event functions (setOnAction(jCallback("f")) ...) run on the Ring thread in jMainLoop().

		load "java.ring"
		jJavaFX("21.0.2")
		jJavaFXClasses("21.0.2")
		using {
			"javafx.stage"
			"javafx.scene"
			"javafx.scene.control"
			"javafx.scene.layout"
		}
		oButton = new Button("Click")
		oButton.setOnAction(jCallback("onClick"))
		oStage = new Stage
		oStage.setScene((new Scene).@New([ new StackPane(oButton) , 300 , 200 ]))
		oStage.show()
		jMainLoop()
*/

aJavaFXModules = ["base","graphics","controls"]

# Download JavaFX (the jars of the platform), add it to the class path, start the toolkit. cVersion: "21.0.2". aModules (optional, with jJavaFXModules):
# also "fxml", "media", "web", "swing".
func jJavaFX  j_cVersion
	j_cPlatform = java_do("mavenconfig",["fxplatform"])
	for j_cModule in aJavaFXModules
		jMaven("org.openjfx:javafx-" + j_cModule + ":" + j_cVersion + ":" + j_cPlatform)
	next
	java_gui(1)
	java_do("gui",[2])
	lJavaGuiStarted = true
	nJavaGuiKind = 2
	return true

# More modules of JavaFX before jJavaFX(): jJavaFXModules(["base","graphics","controls","fxml"])
func jJavaFXModules  j_aModules
	aJavaFXModules = j_aModules
	return true

# The Ring classes of JavaFX (the public packages javafx.*) for the version of jJavaFX(): they are made once and kept in the cache
func jJavaFXClasses  j_cVersion
	j_cPlatform = java_do("mavenconfig",["fxplatform"])
	j_aJars = []
	j_aPackages = []
	for j_cModule in aJavaFXModules
		j_cName = "org.openjfx:javafx-" + j_cModule + ":" + j_cVersion + ":" + j_cPlatform
		for j_aItem in aJavaMavenJars
			if j_aItem[1] = j_cName
				for j_cJar in j_aItem[2]
					if find(j_aJars,j_cJar) = 0
						j_aJars + j_cJar
					ok
				next
			ok
		next
	next
	for j_cJar in j_aJars
		j_aLoop61 = jFinish(java_do("jarpackages",[j_cJar]))
		for j_cPackage in j_aLoop61
			if left(j_cPackage,7) = "javafx." and not substr(j_cPackage,"internal") > 0 and find(j_aPackages,j_cPackage) = 0
				j_aPackages + j_cPackage
			ok
		next
	next
	# the classes of JavaFX keep their plain names (Button, Label, Color ...) although AWT and Swing have the same: a program uses one of the two
	# (jImport tells it when both are loaded). So the Ring names of java.awt, javax.swing ... are not avoided ("nogui:" in front of the index).
	return jGenerateClassesAvoiding(j_aJars,j_aPackages,jvMavenFolder("org.openjfx:javafx:" + j_cVersion),["nogui:" + cJavaLibFolder + "generated/classindex.txt"])

# Run a Ring function on the JavaFX thread later (Platform.runLater)
func jFXRunLater  j_cCode
	return jStatic("javafx.application.Platform","runLater",[jCallback(j_cCode)])

# A message box of JavaFX (an Alert); it waits until it is closed
func jFXMessage  j_cText
	j_oAlert = jNew("javafx.scene.control.Alert",[jGetStatic("javafx.scene.control.Alert$AlertType","INFORMATION"),j_cText])
	j_oAlert.showAndWait()
	return true
