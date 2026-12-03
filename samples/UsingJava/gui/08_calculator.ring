# A calculator: a grid of buttons that share one listener; the event tells which button was pressed
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"java.awt"
}

jGui()

cEntry = ""         # the number being typed
nLeft = 0
cOperator = ""
lFresh = true

oFrame = new JFrame("Calculator")
oFrame.setDefaultCloseOperation(2)
oFrame.setLayout(new BorderLayout)

oDisplay = new JTextField("0")
oDisplay.setHorizontalAlignment(4)          # RIGHT
oDisplay.setEditable(false)
oDisplay.setFont((new Font).@New(["Monospaced",1,26]))
oFrame.add([oDisplay,"North"])

oGrid = new JPanel
oGrid.setLayout((new GridLayout).@New([4,4,4,4]))
for cKey in ["7","8","9","/","4","5","6","*","1","2","3","-","0",".","=","+"]
	oButton = new JButton(cKey)
	oButton.setFont((new Font).@New(["SansSerif",1,20]))
	oButton.addActionListener(jCallback("onKey"))
	oGrid.add(oButton)
next
oFrame.add([oGrid,"Center"])
oClear = new JButton("C")
oClear.addActionListener(jCallback("onKey"))
oFrame.add([oClear,"South"])

oFrame.setSize([280,340])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

jAutoClose()
jMainLoop()

func onKey aArgs
	cKey = aArgs[1].getActionCommand()
	if cKey = "C"
		cEntry = ""
		nLeft = 0
		cOperator = ""
		show("0")
	but isdigit(cKey) or cKey = "."
		if lFresh
			cEntry = ""
			lFresh = false
		ok
		cEntry += cKey
		show(cEntry)
	else
		if cEntry != ""
			nRight = 0 + cEntry
			if cOperator = ""
				nLeft = nRight
			else
				nLeft = calculate(nLeft,cOperator,nRight)
			ok
			show(string(nLeft))
		ok
		cOperator = ""
		if cKey != "="
			cOperator = cKey
		ok
		cEntry = ""
		lFresh = true
	ok

func calculate nA, cOp, nB
	switch cOp
	on "+" return nA + nB
	on "-" return nA - nB
	on "*" return nA * nB
	on "/" if nB = 0 return 0 ok return nA / nB
	off
	return nB

func show cText
	oDisplay.setText(cText)
