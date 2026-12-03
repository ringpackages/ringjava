/*
	using { ... } : import Java packages the way Java does, and load the Ring classes of the packages.

	load "java.ring"
	using {
		"java.lang"
		"java.util"
		"java.io"
	}

	It does the same as jImport("java.lang") ... for each text. Anything that is not a text is an error.

	using { "javax.swing" } or using { "java.awt" } also calls jGui(): the program is in GUI mode (see gui.ring) without another line.
	jGuiMode(false) after the using puts the usual mode back; JavaFX (jJavaFX) has its own mode and is not changed.
*/

class UsingClass

	func braceExprEval  j_xValue
		if not isstring(j_xValue)
			raise('Java Error: using { } expects package names as texts ("java.util"), not a ' + type(j_xValue))
		ok
		jImport(j_xValue)
		if (j_xValue = "javax.swing" or j_xValue = "java.awt") and nJavaGuiKind = 0 and not lJavaGuiOff
			jGui()
		ok
