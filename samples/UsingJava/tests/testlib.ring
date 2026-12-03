# A tiny test library for the RingJava tests: jtCheck("name",actual,expected), jtSummary()
# Every test file starts with:   load "testlib.ring"   and ends with   jtSummary()
load "../../../libraries/javalib/javalib.ring"

nJtPassed = 0
nJtFailed = 0

func jtCheck  cName, xActual, xExpected
	lOk = false
	if isnumber(xActual) and isnumber(xExpected)
		lOk = fabs(xActual - xExpected) < 0.000001
	but isstring(xActual) and isstring(xExpected)
		lOk = (xActual = xExpected)
	but islist(xActual) and islist(xExpected)
		lOk = (jtText(xActual) = jtText(xExpected))
	else
		lOk = (xActual = xExpected)
	ok
	if lOk
		nJtPassed++
	else
		nJtFailed++
		? "FAIL: " + cName + " expected [" + jtText(xExpected) + "] got [" + jtText(xActual) + "]"
	ok

# the text of any value for a message
func jtText  xValue
	if isstring(xValue) or isnumber(xValue)
		return "" + xValue
	but islist(xValue)
		cText = "{"
		for xItem in xValue
			cText += jtText(xItem) + ";"
		next
		return cText + "}"
	but isobject(xValue)
		return "<object>"
	ok
	return "?"

# true when the Ring code raises an error whose text has the given words
func jtRaises  cCode, cWords
	try
		eval(cCode)
		nJtFailed++
		? "FAIL: no error for: " + cCode
		return false
	catch
		if substr(cCatchError,cWords) = 0
			nJtFailed++
			? "FAIL: the error of [" + cCode + "] has no [" + cWords + "]: " + cCatchError
			return false
		ok
	done
	nJtPassed++
	return true

func jtSummary
	? "" + nJtPassed + " passed, " + nJtFailed + " failed"
