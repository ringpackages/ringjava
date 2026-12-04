# Eight queens: place 8 queens so that none attacks another. Click a square to put or remove a queen; "Solve" uses backtracking.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

C_SIZE = 8
aQueens = list(C_SIZE)	# aQueens[column] = the row of the queen of that column (0 = none)
aSquares = []
oQueen = NULL		# the picture of a queen (images/WQueen.png)

oFrame = new JFrame("Eight queens")
oFrame.setDefaultCloseOperation(2)
oGrid = new JPanel((new GridLayout).@New([C_SIZE,C_SIZE,0,0]))
oGrid.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[8,8,8,8]))
for nCell = 1 to C_SIZE * C_SIZE
	oSquare = new JButton("")
	oSquare.setContentAreaFilled(false)		# first: it turns opaque off, so setOpaque comes after it
	oSquare.setOpaque(true)
	oSquare.setFocusable(false)
	oSquare.setFont((new Font).@New(["SansSerif",1,22]))
	oSquare.setActionCommand("" + nCell)
	oSquare.addActionListener("onSquare")
	aSquares + oSquare
	oGrid.add(oSquare)
next
oInfo = new JLabel("")
oSolve = new JButton("Solve")
oClear = new JButton("Clear")
oSolve.addActionListener("onSolve")
oClear.addActionListener("onClear")
oButtons = new JPanel
oButtons.add(oSolve)
oButtons.add(oClear)
oSouth = new JPanel(new BorderLayout)
oSouth.add([oInfo,"Center"])
oSouth.add([oButtons,"East"])
oFrame.add([oGrid,"Center"])
oFrame.add([oSouth,"South"])
oFrame.setSize([420,500])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
loadQueen()
showBoard()
jAutoClose()
jMainLoop()

func squareOf nRow, nColumn
	return (nRow - 1) * C_SIZE + nColumn

# do two queens (row, column) attack each other
func attacks nRow1, nColumn1, nRow2, nColumn2
	if nRow1 = nRow2 or nColumn1 = nColumn2
		return true
	ok
	return fabs(nRow1 - nRow2) = fabs(nColumn1 - nColumn2)

# the columns whose queen is attacked by another queen
func conflicts
	aBad = list(C_SIZE)
	for nA = 1 to C_SIZE
		for nB = nA + 1 to C_SIZE
			if aQueens[nA] > 0 and aQueens[nB] > 0 and attacks(aQueens[nA],nA,aQueens[nB],nB)
				aBad[nA] = 1
				aBad[nB] = 1
			ok
		next
	next
	return aBad

# the picture is in the folder images next to the program, scaled to fit a square
func loadQueen
	cFolder = ""
	if len(sysargv) > 1
		cFolder = jFolderOf(sysargv[2])
	ok
	oPicture = new ImageIcon(cFolder + "images/WQueen.png")
	oQueen = new ImageIcon(oPicture.getImage().getScaledInstance(40,40,4))

func showBoard
	aBad = conflicts()
	nPlaced = 0
	for nRow = 1 to C_SIZE
		for nColumn = 1 to C_SIZE
			oSquare = aSquares[squareOf(nRow,nColumn)]
			if (nRow + nColumn) % 2 = 0
				oSquare.setBackground(jColor(245,222,179))
			else
				oSquare.setBackground(jColor(160,82,45))
			ok
			if aQueens[nColumn] = nRow
				oSquare.setIcon(oQueen)
				nPlaced++
				if aBad[nColumn]		# a queen that is attacked: its square is red
					oSquare.setBackground(jColor(225,70,70))
				ok
			else
				oSquare.setIcon(NULL)
			ok
		next
	next
	nBad = 0
	for nValue in aBad
		nBad += nValue
	next
	if nPlaced = C_SIZE and nBad = 0
		oInfo.setText(" Solved!")
	else
		oInfo.setText(" Queens: " + nPlaced + "/8   conflicts: " + nBad)
	ok

func toggle nRow, nColumn
	if aQueens[nColumn] = nRow
		aQueens[nColumn] = 0
	else
		aQueens[nColumn] = nRow
	ok
	showBoard()

func onSquare aArgs
	nCell = 0 + aArgs[1].getActionCommand()
	toggle(floor((nCell - 1) / C_SIZE) + 1,(nCell - 1) % C_SIZE + 1)

func onClear aArgs
	clearBoard()

func clearBoard
	aQueens = list(C_SIZE)
	showBoard()

func onSolve aArgs
	aQueens = firstSolution()
	showBoard()

# the number of ways to complete the board from column nColumn (backtracking)
func countSolutions nColumn, aPlaced
	if nColumn > C_SIZE
		return 1
	ok
	nTotal = 0
	for nRow = 1 to C_SIZE
		lSafe = true
		for nBefore = 1 to nColumn - 1
			if attacks(aPlaced[nBefore],nBefore,nRow,nColumn)
				lSafe = false
				exit
			ok
		next
		if lSafe
			aPlaced[nColumn] = nRow
			nTotal += countSolutions(nColumn + 1,aPlaced)
			aPlaced[nColumn] = 0
		ok
	next
	return nTotal

# a solution found by backtracking
func firstSolution
	aResult = list(C_SIZE)
	findOne(1,aResult)
	return aResult

func findOne nColumn, aPlaced
	if nColumn > C_SIZE
		return true
	ok
	for nRow = 1 to C_SIZE
		lSafe = true
		for nBefore = 1 to nColumn - 1
			if attacks(aPlaced[nBefore],nBefore,nRow,nColumn)
				lSafe = false
				exit
			ok
		next
		if lSafe
			aPlaced[nColumn] = nRow
			if findOne(nColumn + 1,aPlaced)
				return true
			ok
			aPlaced[nColumn] = 0
		ok
	next
	return false

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aQueens = list(C_SIZE)
	aSquares[squareOf(1,1)].doClick()
	aSquares[squareOf(2,2)].doClick()
	aChecks + ["two queens on a diagonal attack",conflicts()[1] + conflicts()[2],2]
	aChecks + ["the square shows a queen",jIsNull(aSquares[squareOf(1,1)].getIcon()),false]
	aChecks + ["an empty square has no picture",jIsNull(aSquares[squareOf(3,1)].getIcon()),true]
	aChecks + ["and the conflict is in red",aSquares[squareOf(1,1)].getBackground().getRed(),225]
	aSquares[squareOf(2,2)].doClick()
	aChecks + ["clicking again removes it",aQueens[2],0]
	aChecks + ["no conflict now",left(trim(oInfo.getText()),9),"Queens: 1"]
	oSolve.doClick()
	aChecks + ["solved",trim(oInfo.getText()),"Solved!"]
	aChecks + ["the first solution starts at row 1",aQueens[1],1]
	aChecks + ["there are 92 solutions",countSolutions(1,list(C_SIZE)),92]
	oClear.doClick()
	aChecks + ["clear",aQueens[1],0]
	return aChecks
