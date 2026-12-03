# Sudoku: type the digits, "Check" marks the mistakes, "Solve" uses backtracking.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.event"
}

cPuzzle = "530070000600195000098000060800060003400803001700020006060000280000419005000080079"
aGrid = list(81)	# the digits, 0 = empty
aFixed = list(81)	# 1 for the digits that belong to the puzzle
aBoxes = []

oFrame = new JFrame("Sudoku")
oFrame.setDefaultCloseOperation(2)
oBoard = new JPanel((new GridLayout).@New([9,9,2,2]))
oBoard.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[8,8,8,8]))
for nCell = 1 to 81
	oBox = new JTextField("")
	oBox.setHorizontalAlignment(0)
	oBox.setFont((new Font).@New(["SansSerif",1,20]))
	oBox.addKeyListener(jCallback("typed(" + nCell + ")"))
	aBoxes + oBox
	oBoard.add(oBox)
next
oInfo = new JLabel("")
oButtons = new JPanel
for aButton in [["New","onNew"],["Check","onCheck"],["Solve","onSolve"],["Clear","onClear"]]
	oButton = new JButton(aButton[1])
	oButton.addActionListener(aButton[2])
	oButtons.add(oButton)
next
oSouth = new JPanel(new BorderLayout)
oSouth.add([oInfo,"North"])
oSouth.add([oButtons,"Center"])
oFrame.add([oBoard,"Center"])
oFrame.add([oSouth,"South"])
oFrame.setSize([460,540])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
loadPuzzle(cPuzzle)
jAutoClose()
jMainLoop()

func onNew aArgs
	loadPuzzle(cPuzzle)

func onCheck aArgs
	checkBoard()

func onSolve aArgs
	solveBoard()

func onClear aArgs
	loadPuzzle(copy("0",81))

func loadPuzzle cDigits
	for nCell = 1 to 81
		aGrid[nCell] = number(cDigits[nCell])
		aFixed[nCell] = (aGrid[nCell] > 0)
		if aGrid[nCell] > 0
			aBoxes[nCell].setText("" + aGrid[nCell])
		else
			aBoxes[nCell].setText("")
		ok
		aBoxes[nCell].setEditable(not aFixed[nCell])
		aBoxes[nCell].setForeground(jColor(0,0,0))
		if aFixed[nCell]
			aBoxes[nCell].setBackground(jColor(220,220,220))
		else
			aBoxes[nCell].setBackground(jColor(255,255,255))
		ok
	next
	oInfo.setText(" Fill the empty squares")

# a key was released in a box: keep one digit 1-9, or clear the box
func typed nCell
	if aFixed[nCell]
		return
	ok
	cText = aBoxes[nCell].getText(NULL)
	if len(cText) > 1
		cText = right(cText,1)
	ok
	if len(cText) = 1 and isdigit(cText) and cText != "0"
		aGrid[nCell] = number(cText)
	else
		cText = ""
		aGrid[nCell] = 0
	ok
	if aBoxes[nCell].getText(NULL) != cText
		aBoxes[nCell].setText(cText)
	ok
	aBoxes[nCell].setForeground(jColor(0,0,0))

# can nDigit go in the cell without breaking a rule
func canPlace aCells, nCell, nDigit
	nRow = floor((nCell - 1) / 9)
	nColumn = (nCell - 1) % 9
	for nOther = 0 to 8
		if aCells[nRow * 9 + nOther + 1] = nDigit and nRow * 9 + nOther + 1 != nCell
			return false
		but aCells[nOther * 9 + nColumn + 1] = nDigit and nOther * 9 + nColumn + 1 != nCell
			return false
		ok
	next
	nBoxRow = floor(nRow / 3) * 3
	nBoxColumn = floor(nColumn / 3) * 3
	for nR = 0 to 2
		for nC = 0 to 2
			nIndex = (nBoxRow + nR) * 9 + nBoxColumn + nC + 1
			if aCells[nIndex] = nDigit and nIndex != nCell
				return false
			ok
		next
	next
	return true

# backtracking solver; fills aCells and returns true when the puzzle has a solution
func solve aCells
	nEmpty = 0
	for nCell = 1 to 81
		if aCells[nCell] = 0
			nEmpty = nCell
			exit
		ok
	next
	if nEmpty = 0
		return true
	ok
	for nDigit = 1 to 9
		if canPlace(aCells,nEmpty,nDigit)
			aCells[nEmpty] = nDigit
			if solve(aCells)
				return true
			ok
			aCells[nEmpty] = 0
		ok
	next
	return false

func solveBoard
	aWork = aGrid
	if solve(aWork)
		for nCell = 1 to 81
			aGrid[nCell] = aWork[nCell]
			aBoxes[nCell].setText("" + aWork[nCell])
		next
		oInfo.setText(" Solved")
	else
		oInfo.setText(" This puzzle has no solution")
	ok

# mark the digits that break a rule
func checkBoard
	nWrong = 0
	for nCell = 1 to 81
		if aGrid[nCell] > 0 and not canPlace(aGrid,nCell,aGrid[nCell])
			aBoxes[nCell].setForeground(jColor(255,0,0))
			nWrong++
		else
			aBoxes[nCell].setForeground(jColor(0,0,0))
		ok
	next
	nEmpty = 0
	for nValue in aGrid
		if nValue = 0
			nEmpty++
		ok
	next
	if nWrong > 0
		oInfo.setText(" " + nWrong + " digits break the rules")
	but nEmpty > 0
		oInfo.setText(" So far so good, " + nEmpty + " squares left")
	else
		oInfo.setText(" Complete and correct!")
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the puzzle is loaded",aBoxes[1].getText(NULL),"5"]
	aChecks + ["a fixed box cannot be edited",aBoxes[1].isEditable(),false]
	aChecks + ["an empty box can",aBoxes[3].isEditable(),true]
	aBoxes[3].setText("5")                    # a 5 again in the first row
	typed(3)
	aChecks + ["a typed digit is stored",aGrid[3],5]
	checkBoard()
	aChecks + ["a wrong digit is found",left(trim(oInfo.getText()),1),"2"]
	aChecks + ["and shown in red",aBoxes[3].getForeground().getRed(),255]
	aBoxes[3].setText("x")
	typed(3)
	aChecks + ["a letter is refused",aBoxes[3].getText(NULL),""]
	aChecks + ["and the digit is gone",aGrid[3],0]
	solveBoard()
	aChecks + ["solved: the first row",aBoxes[3].getText(NULL),"4"]
	checkBoard()
	aChecks + ["the solution is correct",trim(oInfo.getText()),"Complete and correct!"]
	loadPuzzle("123456780" + "000000009" + copy("0",63))
	solveBoard()
	aChecks + ["an impossible puzzle",trim(oInfo.getText()),"This puzzle has no solution"]
	return aChecks
