# Minesweeper: a 9 x 9 grid of buttons, 10 mines. Click a cell to open it (an empty cell opens its neighbours); the "Flag" box marks a mine instead of opening.
load "java.ring"

nSize = 9
nMines = 10
aMine = []
aShown = []
aFlag = []
aButtons = []
lOver = false
nOpened = 0

oWin = jWindow("Minesweeper",420,480)
oFlag = jCheck("Flag",false,"")
oNew = jButton("New game","onNew")
oStatus = jLabel(" ")
for nAt = 1 to nSize * nSize
	oButton = jButton(" ","onCell")
	oButton.setActionCommand("" + nAt)
	oButton.setMargin(jNew("java.awt.Insets",[0,0,0,0]))
	aButtons + oButton
next
oWin.add([jBorder(
		jGrid(nSize,nSize,aButtons,1),
		jPad(jRow([oNew,oFlag,oStatus],10),6),
		NULL,
		NULL,
		NULL
	),"Center"])
newGame()
jShow(oWin)
jAutoClose()
jMainLoop()

func newGame
	lOver = false
	nOpened = 0
	aMine = list(nSize * nSize)
	aShown = list(nSize * nSize)
	aFlag = list(nSize * nSize)
	for nAt = 1 to nSize * nSize
		aMine[nAt] = 0
		aShown[nAt] = 0
		aFlag[nAt] = 0
		aButtons[nAt].setText(" ")
		aButtons[nAt].setEnabled(true)
	next
	nPlaced = 0
	while nPlaced < nMines
		nAt = random(nSize * nSize - 1) + 1
		if aMine[nAt] = 0
			aMine[nAt] = 1
			nPlaced++
		ok
	end
	oStatus.setText("Mines: " + nMines)

# the cells around a cell: a list of numbers
func around nAt
	nRow = floor((nAt - 1) / nSize)
	nCol = (nAt - 1) % nSize
	aOut = []
	for nDy = -1 to 1
		for nDx = -1 to 1
			if nDx != 0 or nDy != 0
				nR = nRow + nDy
				nC = nCol + nDx
				if nR >= 0 and nR < nSize and nC >= 0 and nC < nSize
					aOut + (nR * nSize + nC + 1)
				ok
			ok
		next
	next
	return aOut

func mineCount nAt
	nCount = 0
	for nOther in around(nAt)
		nCount += aMine[nOther]
	next
	return nCount

func openCell nAt
	if aShown[nAt] = 1 or aFlag[nAt] = 1
		return
	ok
	aShown[nAt] = 1
	nOpened++
	nCount = mineCount(nAt)
	aButtons[nAt].setEnabled(false)
	if nCount > 0
		aButtons[nAt].setText("" + nCount)
	else
		for nOther in around(nAt)
			openCell(nOther)
		next
	ok

func onCell aArgs
	if lOver
		return
	ok
	nAt = 0 + aArgs[1].getActionCommand()
	if oFlag.isSelected()
		if aShown[nAt] = 0
			aFlag[nAt] = 1 - aFlag[nAt]
			if aFlag[nAt] = 1
				aButtons[nAt].setText("F")
			else
				aButtons[nAt].setText(" ")
			ok
		ok
		return
	ok
	if aFlag[nAt] = 1
		return
	ok
	if aMine[nAt] = 1
		lOver = true
		for nCell = 1 to nSize * nSize
			if aMine[nCell] = 1
				aButtons[nCell].setText("*")
			ok
		next
		oStatus.setText("Game over")
		return
	ok
	openCell(nAt)
	if nOpened = nSize * nSize - nMines
		lOver = true
		oStatus.setText("You win!")
	ok

func onNew aArgs
	newGame()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	nSafe = find(aMine,0)
	aButtons[nSafe].doClick(NULL)
	aChecks + ["a safe cell opens",nOpened > 0,1]
	nMineAt = find(aMine,1)
	oFlag.setSelected(true)
	aButtons[nMineAt].doClick(NULL)
	aChecks + ["a flag",aFlag[nMineAt],1]
	oFlag.setSelected(false)
	aButtons[nMineAt].doClick(NULL)
	aChecks + ["a flagged cell does not open",oStatus.getText(),"Mines: 10"]
	oFlag.setSelected(true)
	aButtons[nMineAt].doClick(NULL)
	oFlag.setSelected(false)
	aButtons[nMineAt].doClick(NULL)
	aChecks + ["a mine ends the game",oStatus.getText(),"Game over"]
	oNew.doClick(NULL)
	aChecks + ["New game",oStatus.getText(),"Mines: 10"]
	return aChecks
