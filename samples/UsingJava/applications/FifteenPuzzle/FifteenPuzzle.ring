# Fifteen puzzle: slide the tiles into order. A tile next to the empty cell moves when you click it.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

C_SIZE = 4
aTiles = []		# aTiles[cell] = tile number (0 = the empty cell)
aCells = []		# the buttons
nMoves = 0

oFrame = new JFrame("Fifteen puzzle")
oFrame.setDefaultCloseOperation(2)
oGrid = new JPanel((new GridLayout).@New([C_SIZE,C_SIZE,4,4]))
oGrid.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[8,8,8,8]))
for nCell = 1 to C_SIZE * C_SIZE
	oCell = new JButton("")
	oCell.setFont((new Font).@New(["SansSerif",1,24]))
	oCell.setActionCommand("" + nCell)
	oCell.addActionListener("onCell")
	aCells + oCell
	oGrid.add(oCell)
	aTiles + (nCell % (C_SIZE * C_SIZE))
next
oMoves = new JLabel("Moves: 0")
oShuffle = new JButton("Shuffle")
oShuffle.addActionListener("onShuffle")
oSouth = new JPanel(new BorderLayout)
oSouth.add([oMoves,"Center"])
oSouth.add([oShuffle,"East"])
oFrame.add([oGrid,"Center"])
oFrame.add([oSouth,"South"])
oFrame.setSize([340,420])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
shuffleBoard()
jAutoClose()
jMainLoop()

func showBoard
	for nCell = 1 to len(aTiles)
		if aTiles[nCell] = 0
			aCells[nCell].setText("")
			aCells[nCell].setBackground(jColor(220,220,220))
		else
			aCells[nCell].setText("" + aTiles[nCell])
			aCells[nCell].setBackground(jColor(255,255,255))
		ok
	next
	if isSolved()
		oMoves.setText("Solved in " + nMoves + " moves!")
	else
		oMoves.setText("Moves: " + nMoves)
	ok

func emptyCell
	return find(aTiles,0)

# cells that touch the cell
func neighbors nCell
	aList = []
	nRow = floor((nCell - 1) / C_SIZE)
	nCol = (nCell - 1) % C_SIZE
	if nRow > 0 aList + (nCell - C_SIZE) ok
	if nRow < C_SIZE - 1 aList + (nCell + C_SIZE) ok
	if nCol > 0 aList + (nCell - 1) ok
	if nCol < C_SIZE - 1 aList + (nCell + 1) ok
	return aList

func slideTile nCell
	nEmpty = emptyCell()
	if find(neighbors(nEmpty),nCell) > 0
		aTiles[nEmpty] = aTiles[nCell]
		aTiles[nCell] = 0
		return true
	ok
	return false

func clickCell nCell
	if slideTile(nCell)
		nMoves++
		showBoard()
	ok

func onCell aArgs
	clickCell(0 + aArgs[1].getActionCommand())

func isSolved
	for nCell = 1 to len(aTiles) - 1
		if aTiles[nCell] != nCell
			return false
		ok
	next
	return true

func onShuffle aArgs
	shuffleBoard()

# shuffle with legal moves only, so the puzzle is always solvable
func shuffleBoard
	for nCell = 1 to len(aTiles)
		aTiles[nCell] = nCell % len(aTiles)
	next
	for nStep = 1 to 200
		aNear = neighbors(emptyCell())
		slideTile(aNear[random(len(aNear) - 1) + 1])
	next
	nMoves = 0
	showBoard()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["a shuffled board has one empty cell",find(aTiles,0) > 0,true]
	for nCell = 1 to len(aTiles)
		aTiles[nCell] = nCell % len(aTiles)
	next
	nMoves = 0
	aChecks + ["the ordered board is solved",isSolved(),true]
	aCells[15].doClick(NULL)
	aChecks + ["a tile moves into the empty cell",aTiles[16],15]
	aChecks + ["and counts as a move",nMoves,1]
	aCells[1].doClick(NULL)
	aChecks + ["a far tile does not move",nMoves,1]
	aChecks + ["the board is no longer solved",isSolved(),false]
	aCells[16].doClick(NULL)
	aChecks + ["moving back solves it",oMoves.getText(),"Solved in 2 moves!"]
	return aChecks
