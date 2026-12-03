# Tic-tac-toe: two players, nine buttons. A Ring function is the listener of all the buttons.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

aBoard = list(9)            # "" , "X" or "O"
cTurn = "X"
lOver = false
nMoves = 0
aButtons = []

oFrame = new JFrame("Tic-tac-toe")
oFrame.setDefaultCloseOperation(2)
oFrame.setLayout(new BorderLayout)
oGrid = new JPanel((new GridLayout).@New([3,3,4,4]))
for nI = 1 to 9
	oButton = new JButton(" ")
	oButton.setFont((new Font).@New(["SansSerif",1,40]))
	oButton.setActionCommand("" + nI)
	oButton.addActionListener("onPlay")
	aButtons + oButton
	oGrid.add(oButton)
next
oStatus = new JLabel("X plays")
oStatus.setHorizontalAlignment(0)
oNew = new JButton("New game")
oNew.addActionListener("onNew")
oFrame.add([oGrid,"Center"])
oSouth = new JPanel(new BorderLayout)
oSouth.add([oStatus,"Center"])
oSouth.add([oNew,"East"])
oFrame.add([oSouth,"South"])
oFrame.setSize([300,360])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
jAutoClose()
jMainLoop()

func onPlay aArgs
	nCell = 0 + aArgs[1].getActionCommand()
	if lOver or aBoard[nCell] != ""
		return
	ok
	aBoard[nCell] = cTurn
	aButtons[nCell].setText(cTurn)
	if winner(cTurn)
		oStatus.setText(cTurn + " wins!")
		lOver = true
		return
	ok
	nMoves++
	if nMoves = 9
		oStatus.setText("A draw")
		lOver = true
		return
	ok
	if cTurn = "X"
		cTurn = "O"
	else
		cTurn = "X"
	ok
	oStatus.setText(cTurn + " plays")

func onNew aArgs
	for nI = 1 to 9
		aBoard[nI] = ""
		aButtons[nI].setText(" ")
	next
	cTurn = "X"
	lOver = false
	nMoves = 0
	oStatus.setText("X plays")

# the eight lines of three cells
func winner cPlayer
	aLines = [[1,2,3],[4,5,6],[7,8,9],[1,4,7],[2,5,8],[3,6,9],[1,5,9],[3,5,7]]
	for aLine in aLines
		if aBoard[aLine[1]] = cPlayer and aBoard[aLine[2]] = cPlayer and aBoard[aLine[3]] = cPlayer
			return true
		ok
	next
	return false

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	for n = 1 to 5
		aButtons[n].doClick(NULL)
	next
	aChecks + ["after five moves",oStatus.getText(),"O plays"]
	aButtons[6].doClick(NULL)
	aButtons[7].doClick(NULL)
	aChecks + ["X completes the line",oStatus.getText(),"X wins!"]
	oNew.doClick(NULL)
	aChecks + ["New game",oStatus.getText(),"X plays"]
	return aChecks
