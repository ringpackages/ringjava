/*
	using { ... } : import Java packages the way Java does, and load the Ring classes of the packages.

	load "java.ring"
	using {
		"java.lang"
		"java.util"
		"java.io"
	}

	It does the same as jImport("java.lang") ... for each text. Anything that is not a text is an error.
*/

class UsingClass

	func braceExprEval  j_xValue
		if not isstring(j_xValue)
			raise('Java Error: using { } expects package names as texts ("java.util"), not a ' + type(j_xValue))
		ok
		jImport(j_xValue)
