# Sokoban: push every box onto a target with the arrow keys. The squares are drawn on a JCanvas.
#   # wall   @ player   $ box   . target   * box on a target   + player on a target
load "java.ring"

using {
	"javax.swing"
	"java.awt.event"
}

C_CELL = 34

aLevels = [
	["#######",
	 "#.@ $ #",
	 "#     #",
	 "#######"],
	["########",
	 "#      #",
	 "# .$.$ #",
	 "#  @   #",
	 "########"],
	["  #####",
	 "###   #",
	 "#.@$  #",
	 "### $.#",
	 "#.##$ #",
	 "# # . ##",
	 "#$ *$$.#",
	 "#   .  #",
	 "########"]
]
nLevel = 1
aMap = []		# list of strings
nPlayerColumn = 0
nPlayerRow = 0
nMoves = 0

oCanvas = new JCanvas(8 * C_CELL,9 * C_CELL)
oInfo = new JLabel("")
oRestart = new JButton("Restart")
oNext = new JButton("Next")
oRestart.addActionListener("onRestart")
oNext.addActionListener("onNext")
oSouth = new JPanel(new BorderLayout)
oSouth.add([oInfo,"Center"])
oButtons = new JPanel
oButtons.add(oRestart)
oButtons.add(oNext)
oSouth.add([oButtons,"East"])
oFrame = new JFrame("Sokoban")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oCanvas.component(),"Center"])
oFrame.add([oSouth,"South"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oCanvas.component().setFocusable(true)
oCanvas.component().addKeyListener("onKey")
oCanvas.component().requestFocus(NULL)
loadLevel(1)
jAutoClose()
jMainLoop()

func onRestart aArgs
	loadLevel(nLevel)
	oCanvas.component().requestFocus(NULL)

func onNext aArgs
	nextLevel()
	oCanvas.component().requestFocus(NULL)

func loadLevel nNumber
	nLevel = nNumber
	aMap = []
	for cRow in aLevels[nLevel]
		aMap + cRow
	next
	nMoves = 0
	for nRow = 1 to len(aMap)
		for nColumn = 1 to len(aMap[nRow])
			if aMap[nRow][nColumn] = "@" or aMap[nRow][nColumn] = "+"
				nPlayerColumn = nColumn
				nPlayerRow = nRow
			ok
		next
	next
	draw()

func nextLevel
	loadLevel(nLevel % len(aLevels) + 1)

func tileAt nColumn, nRow
	if nRow < 1 or nRow > len(aMap) or nColumn < 1 or nColumn > len(aMap[nRow])
		return "#"
	ok
	return aMap[nRow][nColumn]

func setTile nColumn, nRow, cTile
	aMap[nRow][nColumn] = cTile

func isTarget cTile
	return cTile = "." or cTile = "*" or cTile = "+"

func isBox cTile
	return cTile = "$" or cTile = "*"

# the tile left behind: a target stays a target
func without cTile
	if isTarget(cTile)
		return "."
	ok
	return " "

func move nDx, nDy
	nTargetColumn = nPlayerColumn + nDx
	nTargetRow = nPlayerRow + nDy
	cTarget = tileAt(nTargetColumn,nTargetRow)
	if cTarget = "#"
		return false
	but isBox(cTarget)
		cBeyond = tileAt(nTargetColumn + nDx,nTargetRow + nDy)
		if cBeyond = "#" or isBox(cBeyond)
			return false
		ok
		if isTarget(cBeyond)                # push the box
			setTile(nTargetColumn + nDx,nTargetRow + nDy,"*")
		else
			setTile(nTargetColumn + nDx,nTargetRow + nDy,"$")
		ok
	ok
	cHere = tileAt(nPlayerColumn,nPlayerRow)    # move the player
	setTile(nPlayerColumn,nPlayerRow,without(cHere))
	if isTarget(cTarget)
		setTile(nTargetColumn,nTargetRow,"+")
	else
		setTile(nTargetColumn,nTargetRow,"@")
	ok
	nPlayerColumn = nTargetColumn
	nPlayerRow = nTargetRow
	nMoves++
	return true

func boxesLeft
	nCount = 0
	for cRow in aMap
		for x = 1 to len(cRow)
			if cRow[x] = "$"
				nCount++
			ok
		next
	next
	return nCount

func onKey aArgs
	if cJavaMethod != "keyPressed"
		return
	ok
	nCode = aArgs[1].getKeyCode()
	if nCode = 37
		move(-1,0)
	but nCode = 39
		move(1,0)
	but nCode = 38
		move(0,-1)
	but nCode = 40
		move(0,1)
	ok
	draw()

func square nColumn, nRow, cTile
	nX = (nColumn - 1) * C_CELL
	nY = (nRow - 1) * C_CELL
	if cTile = "#"
		oCanvas.color(jColor(120,80,60))
		oCanvas.fillRect(nX,nY,C_CELL,C_CELL)
		oCanvas.color(jColor(90,55,40))
		oCanvas.rect(nX,nY,C_CELL - 1,C_CELL - 1)
		return
	ok
	oCanvas.color(jColor(60,60,60))
	oCanvas.fillRect(nX,nY,C_CELL,C_CELL)
	if isTarget(cTile)
		oCanvas.color(jColor(230,200,40))
		oCanvas.fillOval(nX + 12,nY + 12,10,10)
	ok
	if isBox(cTile)
		if cTile = "*"
			oCanvas.color(jColor(90,180,90))
		else
			oCanvas.color(jColor(200,140,60))
		ok
		oCanvas.fillRect(nX + 4,nY + 4,C_CELL - 8,C_CELL - 8)
		oCanvas.color(jColor(110,70,30))
		oCanvas.rect(nX + 4,nY + 4,C_CELL - 9,C_CELL - 9)
	ok
	if cTile = "@" or cTile = "+"
		oCanvas.color(jColor(80,140,230))
		oCanvas.fillOval(nX + 6,nY + 6,C_CELL - 12,C_CELL - 12)
	ok

func draw
	oCanvas.clear(jColor(34,34,34))
	for nRow = 1 to len(aMap)
		for nColumn = 1 to len(aMap[nRow])
			square(nColumn,nRow,aMap[nRow][nColumn])
		next
	next
	if boxesLeft() = 0
		oInfo.setText(" Level " + nLevel + " solved in " + nMoves + " moves!")
	else
		oInfo.setText(" Level " + nLevel + "   moves " + nMoves)
	ok
	oCanvas.update()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	loadLevel(1)
	aChecks + ["the player is found",nPlayerColumn * 10 + nPlayerRow,32]
	aChecks + ["a wall stops the player",move(0,-1),false]
	aChecks + ["a free square",move(1,0),true]
	aChecks + ["pushing a box",move(1,0),true]
	aChecks + ["the box moved",tileAt(6,2),"$"]
	aChecks + ["a box against the wall stays",move(1,0),false]
	loadLevel(1)
	move(-1,0)
	aChecks + ["the player stands on a target",tileAt(2,2),"+"]
	move(1,0)
	aChecks + ["the target stays after leaving",tileAt(2,2),"."]
	loadLevel(2)
	aChecks + ["level 2 has two boxes",boxesLeft(),2]
	nextLevel()
	aChecks + ["next level",nLevel,3]
	nextLevel()
	aChecks + ["the levels go round",nLevel,1]
	loadLevel(1)
	oRestart.doClick(NULL)
	aChecks + ["restart",nMoves,0]
	# solve level 1: walk round the box, then push it left onto the target
	loadLevel(1)
	move(0,1)
	move(1,0)
	move(1,0)
	move(1,0)
	move(0,-1)
	move(-1,0)
	move(-1,0)
	move(-1,0)
	draw()
	aChecks + ["the box is on the target",tileAt(2,2),"*"]
	aChecks + ["no box left",boxesLeft(),0]
	aChecks + ["the message",left(trim(oInfo.getText()),17),"Level 1 solved in"]
	return aChecks
