# 2048: the arrow keys slide the tiles, equal tiles that meet are joined. The board is drawn on a JCanvas.
load "java.ring"

using {
	"javax.swing"
	"java.awt.event"
}

C_SIZE = 4
C_TILE = 80
aBoard = list(C_SIZE * C_SIZE)       # 0 = empty
nScore = 0
lGameOver = false

oCanvas = new JCanvas(C_SIZE * C_TILE + 10,C_SIZE * C_TILE + 10)
oStatus = new JLabel("Score: 0 (arrow keys move, R restarts)")
oFrame = new JFrame("2048")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oCanvas.component(),"Center"])
oFrame.add([oStatus,"South"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oCanvas.component().setFocusable(true)
oCanvas.component().addKeyListener("onKey")
oCanvas.component().requestFocus(NULL)
newGame()
jAutoClose()
jMainLoop()

func tileColor nValue
	switch nValue
	on 0	return jColor(205,193,180)
	on 2	return jColor(238,228,218)
	on 4	return jColor(237,224,200)
	on 8	return jColor(242,177,121)
	on 16	return jColor(245,149,99)
	on 32	return jColor(246,124,95)
	on 64	return jColor(246,94,59)
	on 128	return jColor(237,207,114)
	on 256	return jColor(237,204,97)
	on 512	return jColor(237,200,80)
	other	return jColor(237,194,46)
	off

func showBoard
	oCanvas.clear(jColor(187,173,160))
	oCanvas.font("SansSerif",24,true)
	for nCell = 1 to len(aBoard)
		nX = ((nCell - 1) % C_SIZE) * C_TILE + 10
		nY = floor((nCell - 1) / C_SIZE) * C_TILE + 10
		oCanvas.color(tileColor(aBoard[nCell]))
		oCanvas.fillRoundRect(nX,nY,C_TILE - 10,C_TILE - 10,10)
		if aBoard[nCell] > 0
			cText = "" + aBoard[nCell]
			if aBoard[nCell] <= 4
				oCanvas.color(jColor(119,110,101))
			else
				oCanvas.color(jColor(255,255,255))
			ok
			oCanvas.text(cText,nX + floor((C_TILE - 10 - oCanvas.textWidth(cText)) / 2),nY + floor((C_TILE - 10) / 2) + 9)
		ok
	next
	oCanvas.update()
	oStatus.setText("Score: " + nScore + " (arrow keys move, R restarts)")

# slide one line to the left: [new line, points gained]
func slideLine aLine
	aKept = []
	for nValue in aLine
		if nValue != 0
			aKept + nValue
		ok
	next
	aOut = []
	nGained = 0
	nIndex = 1
	while nIndex <= len(aKept)
		if nIndex < len(aKept) and aKept[nIndex] = aKept[nIndex + 1]
			aOut + (aKept[nIndex] * 2)
			nGained += aKept[nIndex] * 2
			nIndex += 2
		else
			aOut + aKept[nIndex]
			nIndex++
		ok
	end
	while len(aOut) < len(aLine)
		aOut + 0
	end
	return [aOut,nGained]

# move the whole board: "Left" "Right" "Up" "Down"; true when something moved
func moveBoard cDirection
	lMoved = false
	for nLine = 1 to C_SIZE
		aLine = []
		for nStep = 1 to C_SIZE
			aLine + aBoard[cellIndex(nLine,nStep,cDirection)]
		next
		aResult = slideLine(aLine)
		for nStep = 1 to C_SIZE
			nIndex = cellIndex(nLine,nStep,cDirection)
			if aBoard[nIndex] != aResult[1][nStep]
				lMoved = true
				aBoard[nIndex] = aResult[1][nStep]
			ok
		next
		nScore += aResult[2]
	next
	return lMoved

# the cell that is the nStep-th of line nLine when sliding in cDirection (nStep 1 = the cell the tiles slide to)
func cellIndex nLine, nStep, cDirection
	switch cDirection
	on "Left"
		return (nLine - 1) * C_SIZE + nStep
	on "Right"
		return (nLine - 1) * C_SIZE + (C_SIZE + 1 - nStep)
	on "Up"
		return (nStep - 1) * C_SIZE + nLine
	on "Down"
		return (C_SIZE - nStep) * C_SIZE + nLine
	off

func addRandomTile
	aFree = []
	for nCell = 1 to len(aBoard)
		if aBoard[nCell] = 0
			aFree + nCell
		ok
	next
	if len(aFree) > 0
		if random(9) = 0
			aBoard[aFree[random(len(aFree) - 1) + 1]] = 4
		else
			aBoard[aFree[random(len(aFree) - 1) + 1]] = 2
		ok
	ok

func canMove
	for cDirection in ["Left","Right","Up","Down"]
		aSaved = aBoard
		nSavedScore = nScore
		lPossible = moveBoard(cDirection)
		aBoard = aSaved
		nScore = nSavedScore
		if lPossible
			return true
		ok
	next
	return false

func move cDirection
	if lGameOver
		return
	ok
	if moveBoard(cDirection)
		addRandomTile()
		if not canMove()
			lGameOver = true
			oStatus.setText("Game over - score " + nScore + " (R restarts)")
		ok
	ok
	showBoard()
	if lGameOver
		oStatus.setText("Game over - score " + nScore + " (R restarts)")
	ok

func onKey aArgs
	if cJavaMethod != "keyPressed"
		return
	ok
	nCode = aArgs[1].getKeyCode()
	if nCode = 37
		move("Left")
	but nCode = 39
		move("Right")
	but nCode = 38
		move("Up")
	but nCode = 40
		move("Down")
	but nCode = 82
		newGame()
	ok

func newGame
	aBoard = list(C_SIZE * C_SIZE)
	nScore = 0
	lGameOver = false
	addRandomTile()
	addRandomTile()
	showBoard()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aSlid = slideLine([2,2,4,0])
	aChecks + ["slide and join",list2str(aSlid[1]),"4" + nl + "4" + nl + "0" + nl + "0"]
	aChecks + ["points of a join",aSlid[2],4]
	aSlid = slideLine([2,2,2,2])
	aChecks + ["no double join",aSlid[1][1] + aSlid[1][2] + aSlid[1][3],8]
	aChecks + ["points of two joins",aSlid[2],8]
	aBoard = [2,0,0,2, 0,0,0,0, 0,0,0,0, 4,4,0,0]
	nScore = 0
	aChecks + ["move left",moveBoard("Left"),true]
	aChecks + ["row 1",aBoard[1] * 10 + aBoard[2],40]
	aChecks + ["row 4",aBoard[13] * 10 + aBoard[14],80]
	aChecks + ["score",nScore,12]
	aBoard = [2,4,2,4, 4,2,4,2, 2,4,2,4, 4,2,4,2]
	aChecks + ["a full board cannot move",canMove(),false]
	newGame()
	nTiles = 0
	for nValue in aBoard
		if nValue > 0
			nTiles++
		ok
	next
	aChecks + ["new game has two tiles",nTiles,2]
	return aChecks
