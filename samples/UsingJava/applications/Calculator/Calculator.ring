# Calculator: buttons and the keyboard (digits, + - * /, Enter, Escape, Backspace).
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.event"
}

cDisplay = "0"		# the number being typed or the result
nAccumulator = 0	# the left operand
cOperator = ""		# + - * /
lFresh = true		# the next digit starts a new number
cHistory = ""

oFrame = new JFrame("Calculator")
oFrame.setDefaultCloseOperation(2)
oHistory = new JLabel(" ")
oHistory.setHorizontalAlignment(4)
oHistory.setForeground(jColor(120,120,120))
oScreen = new JTextField("0")
oScreen.setEditable(false)
oScreen.setHorizontalAlignment(4)
oScreen.setFont((new Font).@New(["SansSerif",0,26]))
oTop = new JPanel((new GridLayout).@New([2,1,0,2]))
oTop.add(oHistory)
oTop.add(oScreen)
oKeys = new JPanel((new GridLayout).@New([5,4,4,4]))
aKeys = ["C","+/-","%","/", "7","8","9","*", "4","5","6","-", "1","2","3","+", "0",".","sqrt","="]
for cKey in aKeys
	oButton = new JButton(cKey)
	oButton.setFocusable(false)
	oButton.setFont((new Font).@New(["SansSerif",0,16]))
	oButton.setActionCommand(cKey)
	oButton.addActionListener("onButton")
	if find(["/","*","-","+","="],cKey) > 0
		oButton.setBackground(jColor(176,196,222))
	ok
	oKeys.add(oButton)
next
oPanel = new JPanel(new BorderLayout)
oPanel.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[8,8,8,8]))
oPanel.add([oTop,"North"])
oPanel.add([oKeys,"Center"])
oFrame.add([oPanel,"Center"])
oFrame.setSize([300,400])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oScreen.addKeyListener("onKey")
oScreen.requestFocus(NULL)
jAutoClose()
jMainLoop()

func onButton aArgs
	press(aArgs[1].getActionCommand())

# the text of a number: 4 not 4.0
func formatNumber nValue
	cText = string(nValue)
	if substr(cText,".")
		while right(cText,1) = "0"
			cText = left(cText,len(cText) - 1)
		end
		if right(cText,1) = "."
			cText = left(cText,len(cText) - 1)
		ok
	ok
	return cText

func onKey aArgs
	oEvent = aArgs[1]
	if cJavaMethod = "keyTyped"
		xChar = oEvent.getKeyChar()
		if isnumber(xChar)
			xChar = char(xChar)
		ok
		if find(["0","1","2","3","4","5","6","7","8","9",".","+","-","*","/","%"],xChar) > 0
			press(xChar)
		but xChar = "=" or xChar = char(10)
			press("=")
		but xChar = "c" or xChar = "C"
			press("C")
		ok
	but cJavaMethod = "keyPressed"
		nCode = oEvent.getKeyCode()
		if nCode = 27
			press("C")
		but nCode = 8
			backspace()
		ok
	ok

func backspace
	if not lFresh and len(cDisplay) > 0
		cDisplay = left(cDisplay,len(cDisplay) - 1)
		if cDisplay = "" or cDisplay = "-"
			cDisplay = "0"
			lFresh = true
		ok
		oScreen.setText(cDisplay)
	ok

func press cKey
	if find(["0","1","2","3","4","5","6","7","8","9"],cKey) > 0
		if lFresh
			cDisplay = cKey
			lFresh = false
		but len(cDisplay) < 16
			if cDisplay = "0"
				cDisplay = cKey
			else
				cDisplay += cKey
			ok
		ok
	but cKey = "."
		if lFresh
			cDisplay = "0."
			lFresh = false
		but not substr(cDisplay,".")
			cDisplay += "."
		ok
	but cKey = "C"
		cDisplay = "0"
		nAccumulator = 0
		cOperator = ""
		lFresh = true
		cHistory = ""
	but cKey = "+/-"
		if cDisplay != "0"
			if left(cDisplay,1) = "-"
				cDisplay = substr(cDisplay,2)
			else
				cDisplay = "-" + cDisplay
			ok
		ok
	but cKey = "%"
		cDisplay = formatNumber(number(cDisplay) / 100)
		lFresh = true
	but cKey = "sqrt"
		if number(cDisplay) < 0
			cDisplay = "Error"
		else
			cDisplay = formatNumber(sqrt(number(cDisplay)))
		ok
		lFresh = true
	but find(["+","-","*","/"],cKey) > 0
		if cOperator != "" and not lFresh
			calculate()
		ok
		nAccumulator = number(cDisplay)
		cOperator = cKey
		cHistory = cDisplay + " " + cKey
		lFresh = true
	but cKey = "="
		if cOperator != ""
			cHistory = formatNumber(nAccumulator) + " " + cOperator + " " + cDisplay + " ="
			calculate()
			cOperator = ""
		ok
	ok
	oScreen.setText(cDisplay)
	oHistory.setText(" " + cHistory)

func calculate
	nRight = number(cDisplay)
	switch cOperator
	on "+"
		nResult = nAccumulator + nRight
	on "-"
		nResult = nAccumulator - nRight
	on "*"
		nResult = nAccumulator * nRight
	on "/"
		if nRight = 0
			cDisplay = "Cannot divide by zero"
			lFresh = true
			nAccumulator = 0
			cOperator = ""
			return
		ok
		nResult = nAccumulator / nRight
	off
	cDisplay = formatNumber(nResult)
	nAccumulator = nResult
	lFresh = true

func typeKeys cKeys
	for x = 1 to len(cKeys)
		press(cKeys[x])
	next

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	press("C")
	oScreen.dispatchEvent(jNew("java.awt.event.KeyEvent",[oScreen,400,0,0,0,"7"]))     # the keyboard works too
	aChecks + ["a typed key",cDisplay,"7"]
	press("C")
	typeKeys("12+30=")
	aChecks + ["12 + 30",cDisplay,"42"]
	aChecks + ["the screen shows it",oScreen.getText(NULL),"42"]
	press("C")
	typeKeys("7/2=")
	aChecks + ["7 / 2",cDisplay,"3.5"]
	press("C")
	typeKeys("5/0=")
	aChecks + ["division by zero",cDisplay,"Cannot divide by zero"]
	press("C")
	typeKeys("2+3*4=")
	aChecks + ["left to right: (2 + 3) * 4",cDisplay,"20"]
	press("C")
	typeKeys("81")
	press("sqrt")
	aChecks + ["square root",cDisplay,"9"]
	press("+/-")
	aChecks + ["change of sign",cDisplay,"-9"]
	press("C")
	typeKeys("50")
	press("%")
	aChecks + ["percent",cDisplay,"0.5"]
	press("C")
	typeKeys("1.5.2")
	aChecks + ["one decimal point",cDisplay,"1.52"]
	backspace()
	aChecks + ["backspace",cDisplay,"1.5"]
	press("C")
	typeKeys("9-4=")
	aChecks + ["the history line",trim(oHistory.getText()),"9 - 4 ="]
	return aChecks
