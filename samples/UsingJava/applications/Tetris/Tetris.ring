# Tetris: Left/Right move, Up turns, Down drops one row, Space drops all the way, R restarts. A Swing timer lets the piece fall.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.event"
}

C_COLUMNS = 10
C_ROWS = 20
C_CELL = 24

# the 7 pieces: each is a list of [column, row] cells (turned around the first cell)
aPieces = [
	[[0,0],[-1,0],[1,0],[2,0]],	# I
	[[0,0],[1,0],[0,1],[1,1]],	# O
	[[0,0],[-1,0],[1,0],[0,1]],	# T
	[[0,0],[-1,0],[1,0],[1,1]],	# L
	[[0,0],[-1,0],[1,0],[-1,1]],	# J
	[[0,0],[1,0],[-1,1],[0,1]],	# S
	[[0,0],[-1,0],[0,1],[1,1]]	# Z
]
aColors = [[0,200,220],[240,200,0],[150,50,170],[250,150,0],[60,90,210],[60,200,60],[220,40,40]]

aBoard = list(C_COLUMNS * C_ROWS)	# 0 = empty, otherwise the piece number
aCurrent = []		# the cells of the falling piece (offsets)
nPiece = 0
nPieceX = 0
nPieceY = 0
nScore = 0
nLines = 0
lGameOver = false

oCanvas = new JCanvas(C_COLUMNS * C_CELL,C_ROWS * C_CELL)
oInfo = new JLabel("")
oInfo.setPreferredSize((new Dimension).@New([130,100]))
oInfo.setVerticalAlignment(1)
oInfo.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[12,12,0,0]))
oFrame = new JFrame("Tetris")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oCanvas.component(),"Center"])
oFrame.add([oInfo,"East"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oCanvas.component().setFocusable(true)
oCanvas.component().addKeyListener("onKey")
oCanvas.component().requestFocus(NULL)
oTimer = jTimer(500,"onTick")
newGame()
jAutoClose()
jMainLoop()
oTimer.stop()

func cellOf nColumn, nRow
	return nRow * C_COLUMNS + nColumn + 1

# does the piece fit at the position
func fits aCells, nX, nY
	for aCell in aCells
		nColumn = nX + aCell[1]
		nRow = nY + aCell[2]
		if nColumn < 0 or nColumn >= C_COLUMNS or nRow >= C_ROWS
			return false
		but nRow >= 0 and aBoard[cellOf(nColumn,nRow)] != 0
			return false
		ok
	next
	return true

func rotated aCells
	aNew = []
	for aCell in aCells
		aNew + [-aCell[2],aCell[1]]
	next
	return aNew

func newPiece
	nPiece = random(len(aPieces) - 1) + 1
	aCurrent = aPieces[nPiece]
	nPieceX = 4
	nPieceY = 0
	if not fits(aCurrent,nPieceX,nPieceY)
		lGameOver = true
		oTimer.stop()
	ok

func newGame
	aBoard = list(C_COLUMNS * C_ROWS)
	nScore = 0
	nLines = 0
	lGameOver = false
	newPiece()
	draw()
	oTimer.start()

# lock the piece into the board and clear the full rows
func lockPiece
	for aCell in aCurrent
		nColumn = nPieceX + aCell[1]
		nRow = nPieceY + aCell[2]
		if nRow >= 0
			aBoard[cellOf(nColumn,nRow)] = nPiece
		ok
	next
	nCleared = clearRows()
	aPoints = [0,100,300,500,800]
	nScore += aPoints[nCleared + 1]
	nLines += nCleared
	newPiece()

func clearRows
	nCleared = 0
	nRow = C_ROWS - 1
	while nRow >= 0
		lFull = true
		for nColumn = 0 to C_COLUMNS - 1
			if aBoard[cellOf(nColumn,nRow)] = 0
				lFull = false
				exit
			ok
		next
		if lFull
			for nMove = nRow to 1 step -1       # everything above moves one row down
				for nColumn = 0 to C_COLUMNS - 1
					aBoard[cellOf(nColumn,nMove)] = aBoard[cellOf(nColumn,nMove - 1)]
				next
			next
			for nColumn = 0 to C_COLUMNS - 1
				aBoard[cellOf(nColumn,0)] = 0
			next
			nCleared++
		else
			nRow--
		ok
	end
	return nCleared

func tick
	if lGameOver
		return
	but fits(aCurrent,nPieceX,nPieceY + 1)
		nPieceY++
	else
		lockPiece()
	ok
	draw()

func onTick aArgs
	tick()

func onKey aArgs
	if cJavaMethod != "keyPressed"
		return
	ok
	nCode = aArgs[1].getKeyCode()
	if nCode = 82
		return newGame()
	ok
	if lGameOver
		return
	ok
	if nCode = 37
		if fits(aCurrent,nPieceX - 1,nPieceY)
			nPieceX--
		ok
	but nCode = 39
		if fits(aCurrent,nPieceX + 1,nPieceY)
			nPieceX++
		ok
	but nCode = 38
		aTurned = rotated(aCurrent)
		if fits(aTurned,nPieceX,nPieceY)
			aCurrent = aTurned
		ok
	but nCode = 40
		tick()
	but nCode = 32
		while fits(aCurrent,nPieceX,nPieceY + 1)
			nPieceY++
		end
		lockPiece()
	ok
	draw()

func drawCell nColumn, nRow, nKind
	oCanvas.color(jColor(aColors[nKind][1],aColors[nKind][2],aColors[nKind][3]))
	oCanvas.fillRect(nColumn * C_CELL + 1,nRow * C_CELL + 1,C_CELL - 2,C_CELL - 2)

func draw
	oCanvas.clear(jColor(16,24,32))
	for nRow = 0 to C_ROWS - 1
		for nColumn = 0 to C_COLUMNS - 1
			nValue = aBoard[cellOf(nColumn,nRow)]
			if nValue > 0
				drawCell(nColumn,nRow,nValue)
			ok
		next
	next
	if not lGameOver
		for aCell in aCurrent
			drawCell(nPieceX + aCell[1],nPieceY + aCell[2],nPiece)
		next
	ok
	cText = "<html>Score " + nScore + "<br>Lines " + nLines
	if lGameOver
		cText += "<br><br>GAME OVER<br>(R restarts)"
	ok
	oInfo.setText(cText + "</html>")
	oCanvas.update()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oTimer.stop()
	aBoard = list(C_COLUMNS * C_ROWS)
	aChecks + ["a piece fits in the middle",fits(aPieces[2],4,5),true]
	aChecks + ["next to the left wall",fits(aPieces[2],1,5),true]
	aChecks + ["not out of the left wall",fits(aPieces[1],0,5),false]
	aChecks + ["not through the floor",fits(aPieces[2],4,C_ROWS - 1),false]
	aTurned = rotated([[0,0],[1,0]])
	aChecks + ["a turned cell",aTurned[2][1] * 10 + aTurned[2][2],1]
	for nColumn = 0 to C_COLUMNS - 1
		aBoard[cellOf(nColumn,C_ROWS - 1)] = 1
		aBoard[cellOf(nColumn,C_ROWS - 2)] = 2
	next
	aBoard[cellOf(0,C_ROWS - 2)] = 0
	aBoard[cellOf(3,C_ROWS - 3)] = 3
	aChecks + ["one row is full",clearRows(),1]
	aChecks + ["the rows above fall",aBoard[cellOf(3,C_ROWS - 2)],3]
	aChecks + ["the incomplete row stays",aBoard[cellOf(5,C_ROWS - 1)],2]
	newGame()
	oTimer.stop()
	nY = nPieceY
	tick()
	aChecks + ["the piece falls",nPieceY,nY + 1]
	aChecks + ["the info text",left(oInfo.getText(),19),"<html>Score 0<br>Li"]
	return aChecks
