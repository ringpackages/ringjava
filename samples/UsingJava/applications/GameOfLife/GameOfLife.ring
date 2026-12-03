# Conway's Game of Life: a grid of cells, a timer makes the next generation; click a cell to flip it.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.image"
	"java.awt.event"
}

nCols = 40
nRows = 28
nCell = 12
aGrid = []
for nY = 1 to nRows
	aRow = list(nCols)
	for nX = 1 to nCols
		aRow[nX] = 0
	next
	aGrid + aRow
next
nGeneration = 0
lRunning = true

# a glider gun is long: a few gliders and an R-pentomino are enough to watch
for aCell in [[2,1],[3,2],[1,3],[2,3],[3,3]]
	aGrid[aCell[2] + 2][aCell[1] + 2] = 1
next
for aCell in [[2,1],[3,1],[1,2],[2,2],[2,3]]
	aGrid[aCell[2] + 12][aCell[1] + 20] = 1
next

oImage = (new BufferedImage).@New([nCols * nCell,nRows * nCell,1])
oLabel = new JLabel(new ImageIcon(oImage))
oInfo = new JLabel("Generation 0")
oPause = new JButton("Pause")
oClear = new JButton("Clear")
oSouth = new JPanel
oSouth.add(oPause)
oSouth.add(oClear)
oSouth.add(oInfo)
oFrame = new JFrame("Game of Life")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oLabel,"Center"])
oFrame.add([oSouth,"South"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oPause.addActionListener("onPause")
oClear.addActionListener("onClear")
oLabel.addMouseListener("onMouse")
oTimer = jTimer(150,"onTick")
oTimer.start()
draw()
jAutoClose()
jMainLoop()
oTimer.stop()

func onPause aArgs
	lRunning = not lRunning
	if lRunning
		oPause.setText("Pause")
	else
		oPause.setText("Run")
	ok

func onClear aArgs
	for nY = 1 to nRows
		for nX = 1 to nCols
			aGrid[nY][nX] = 0
		next
	next
	nGeneration = 0
	draw()

func onMouse aArgs
	if cJavaMethod != "mousePressed"
		return
	ok
	nX = floor(aArgs[1].getX() / nCell) + 1
	nY = floor(aArgs[1].getY() / nCell) + 1
	if nX >= 1 and nX <= nCols and nY >= 1 and nY <= nRows
		aGrid[nY][nX] = 1 - aGrid[nY][nX]
		draw()
	ok

func onTick aArgs
	if not lRunning
		return
	ok
	aNext = []
	for nY = 1 to nRows
		aRow = list(nCols)
		for nX = 1 to nCols
			nAlive = neighbours(nX,nY)
			if aGrid[nY][nX] = 1
				if nAlive = 2 or nAlive = 3
					aRow[nX] = 1
				else
					aRow[nX] = 0
				ok
			else
				if nAlive = 3
					aRow[nX] = 1
				else
					aRow[nX] = 0
				ok
			ok
		next
		aNext + aRow
	next
	aGrid = aNext
	nGeneration++
	draw()

# the grid is a torus: the left edge touches the right edge
func neighbours nX,nY
	nCount = 0
	for nDY = -1 to 1
		for nDX = -1 to 1
			if nDX != 0 or nDY != 0
				nCount += aGrid[1 + (nY - 1 + nDY + nRows) % nRows][1 + (nX - 1 + nDX + nCols) % nCols]
			ok
		next
	next
	return nCount

func draw
	g = oImage.createGraphics()
	g.setColor(jColor(250,250,245))
	g.fillRect(0,0,nCols * nCell,nRows * nCell)
	g.setColor(jColor(30,90,160))
	for nY = 1 to nRows
		for nX = 1 to nCols
			if aGrid[nY][nX] = 1
				g.fillRect((nX - 1) * nCell + 1,(nY - 1) * nCell + 1,nCell - 1,nCell - 1)
			ok
		next
	next
	g.dispose()
	oLabel.repaint(NULL)
	oInfo.setText("Generation " + nGeneration)

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	nAlive = 0
	for aRow in aGrid
		nAlive += sum_row(aRow)
	next
	aChecks + ["the cells at the start",nAlive,10]
	onTick(NULL)
	aChecks + ["a generation",nGeneration,1]
	onPause(NULL)
	aChecks + ["Pause",oPause.getText(),"Run"]
	onTick(NULL)
	aChecks + ["a paused game does not move",nGeneration,1]
	onClear(NULL)
	nAlive = 0
	for aRow in aGrid
		nAlive += sum_row(aRow)
	next
	aChecks + ["Clear",nAlive,0]
	return aChecks

func sum_row aRow
	nSum = 0
	for nCell2 in aRow
		nSum += nCell2
	next
	return nSum
