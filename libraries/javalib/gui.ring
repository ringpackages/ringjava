/*
	JavaLib - Swing and AWT (windows, events, dialogs)

	Swing runs on its own thread, the event thread (EDT). jGui() makes every call of the Ring program run on that thread, and the Ring program runs the
	events (the listeners that are Ring functions) while it waits, so the program is written as in any Swing program:

		load "java.ring"
		using {
			"javax.swing"
			"java.awt.event"
		}
		jGui()
		oFrame = new JFrame("Hello")
		oButton = new JButton("Click")
		oButton.addActionListener(jCallback("onClick"))
		...
		oFrame.setVisible(true)
		jMainLoop()                  # runs the events until the last window is closed (or jStopLoop())

		func onClick aArgs
			jMessage("Clicked","Hello")
*/

# Make the calls of Ring to Java run on the event thread of Swing/AWT. jGuiMode(false) puts the usual mode back.
# The system look and feel is used (jGui() is called before the first window).
func jGui
	return jGuiMode(true)

# jGuiMode(true) is jGui(); jGuiMode(false) puts the usual mode back
func jGuiMode  j_lOn
	if j_lOn
		java_gui(1)
		java_do("gui",[1])
		nJavaGuiKind = 1
		if not lJavaGuiStarted
			lJavaGuiStarted = true
			try
				java_do("scall",["javax.swing.UIManager","setLookAndFeel",jFinish(java_do("scall",["javax.swing.UIManager","getSystemLookAndFeelClassName"]))])
			catch
			done
		ok
		return true
	ok
	java_gui(0)
	java_do("gui",[0])
	nJavaGuiKind = 0
	lJavaGuiOff = true       # using { "javax.swing" } does not switch it on again
	return true

# Run the events of the windows (the Ring functions of the listeners) until the last window is closed or jStopLoop() is called
func jMainLoop
	lJavaLoopStop = false
	j_nEmpty = 0
	while not lJavaLoopStop
		java_pump(30)
		if nJavaAutoCloseAt > 0 and java_now() > nJavaAutoCloseAt
			nJavaAutoCloseAt = 0
			jvAutoCloseNow([])
		ok
		if java_do("windows",[]) = 0
			j_nEmpty++
			if j_nEmpty > 3
				exit
			ok
		else
			j_nEmpty = 0
		ok
	end
	return true

# End jMainLoop() (call it from an event function)
func jStopLoop
	lJavaLoopStop = true
	return true

# Run a Ring function (or Ring code) on the event thread later: jInvokeLater("myFunction")
func jInvokeLater  j_cCode
	return jStatic("javax.swing.SwingUtilities","invokeLater",[jCallback(j_cCode)])

# A timer of Swing that calls a Ring function every n milliseconds: oTimer = jTimer(500,"tick") then oTimer.start() / oTimer.stop()
func jTimer  j_nMillis, j_cCode
	return jNew("javax.swing.Timer",[j_nMillis,jCallback(j_cCode)])

# A message box
func jMessage  j_cText, j_cTitle
	jStatic("javax.swing.JOptionPane","showMessageDialog",[jNull(),j_cText,j_cTitle,1])
	return true

# A question with Yes and No: true for Yes
func jConfirm  j_cText, j_cTitle
	return jStatic("javax.swing.JOptionPane","showConfirmDialog",[jNull(),j_cText,j_cTitle,0]) = 0

# A box where the user types a text: the text, or "" when the box was cancelled
func jInput  j_cText, j_cTitle
	j_xAnswer = jStatic("javax.swing.JOptionPane","showInputDialog",[jNull(),j_cText,j_cTitle,3])
	if isstring(j_xAnswer)
		return j_xAnswer
	ok
	return ""

# A colour: jColor(255,128,0)
func jColor  j_nRed, j_nGreen, j_nBlue
	return jNew("java.awt.Color",[j_nRed,j_nGreen,j_nBlue])

# The size of the screen as [width, height]
func jScreenSize
	j_oSize = jStatic("java.awt.Toolkit","getDefaultToolkit",[]).getScreenSize()
	return [floor(j_oSize.getWidth()),floor(j_oSize.getHeight())]

# Close the windows after n milliseconds when the environment variable RINGJAVA_AUTOCLOSE is set (for the automatic runs of the samples): the sample
# calls jAutoClose() once before jMainLoop(). Without the variable nothing happens.
# When the program is started with the argument --selftest (or RINGJAVA_SELFTEST is set) and defines the function selfTest(), which returns a
# list of checks [ [name, actual, expected], ... ], the checks run here (the window is built, nothing is pumped yet), each one is printed as
# "ok" or "FAIL", then the program ends with status 0 (all passed) or 1.
func jAutoClose
	if jvSelfTestAsked() and isfunction("selfTest")
		jvSelfTestRun()
	ok
	j_cMillis = sysget("RINGJAVA_AUTOCLOSE")
	if j_cMillis = "" or not isdigit(j_cMillis[1])
		return false
	ok
	nJavaAutoCloseAt = java_now() + (0 + j_cMillis)
	return true

func jvSelfTestAsked
	if sysget("RINGJAVA_SELFTEST") != ""
		return true
	ok
	return find(sysargv,"--selftest") > 0

func jvSelfTestRun
	j_nPassed = 0
	j_nFailed = 0
	try
		j_aChecks = selfTest()
	catch
		? "FAIL selfTest() raised an error: " + cCatchError
		j_aChecks = []
		j_nFailed++
	done
	for j_aCheck in j_aChecks
		j_cActual = jvSelfTestText(j_aCheck[2])
		j_cExpected = jvSelfTestText(j_aCheck[3])
		if j_cActual = j_cExpected
			? "ok   " + j_aCheck[1]
			j_nPassed++
		else
			? "FAIL " + j_aCheck[1] + ": expected " + j_cExpected + ", got " + j_cActual
			j_nFailed++
		ok
	next
	? "" + j_nPassed + " passed, " + j_nFailed + " failed"
	j_nStatus = 0
	if j_nFailed > 0
		j_nStatus = 1
	ok
	jStatic("java.lang.System","exit",[j_nStatus])

func jvSelfTestText j_xValue
	if isnumber(j_xValue)
		return "" + j_xValue
	ok
	if isstring(j_xValue)
		return j_xValue
	ok
	return "<" + type(j_xValue) + ">"

func jvAutoCloseNow  j_aArgs
	if nJavaGuiKind = 2
		j_aLoop121 = jStatic("javafx.stage.Window","getWindows",[]).toList()
		for j_oWindow in j_aLoop121
			if j_oWindow.isShowing()
				j_oWindow.hide()
			ok
		next
		return
	ok
	j_aLoop128 = jStatic("java.awt.Window","getWindows",[]).toList()
	for j_oWindow in j_aLoop128
		j_oWindow.dispose()
	next
