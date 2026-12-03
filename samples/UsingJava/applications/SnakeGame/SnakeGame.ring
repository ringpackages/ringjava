# Snake: arrow keys steer, a timer moves the snake, the board is a picture that the timer draws again.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.image"
	"java.awt.event"
}

nCells = 20
nSize = 16
aSnake = [[10,10],[9,10],[8,10]]       # the head first
nDX = 0
nDY = 0                                # the snake waits for the first arrow key
aFood = [15,10]
nScore = 0
lOver = false

oImage = (new BufferedImage).@New([nCells * nSize,nCells * nSize,1])
oLabel = new JLabel(new ImageIcon(oImage))
oLabel.setFocusable(true)
oStatus = new JLabel("Press an arrow key (R restarts)")
oFrame = new JFrame("Snake")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oLabel,"Center"])
oFrame.add([oStatus,"South"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oLabel.addKeyListener("onKey")
oLabel.requestFocus()
oTimer = jTimer(120,"onTick")
oTimer.start()
draw()
jAutoClose()
jMainLoop()
oTimer.stop()

func onKey aArgs
	if cJavaMethod != "keyPressed"
		return
	ok
	nCode = aArgs[1].getKeyCode()
	nHX = aSnake[1][1]                  # the head; the snake cannot turn back into its neck
	nHY = aSnake[1][2]
	nNX = aSnake[2][1]
	nNY = aSnake[2][2]
	if nCode = 37 and nNX != nHX - 1       # left, up, right, down
		nDX = -1  nDY = 0
	but nCode = 39 and nNX != nHX + 1
		nDX = 1  nDY = 0
	but nCode = 38 and nNY != nHY - 1
		nDX = 0  nDY = -1
	but nCode = 40 and nNY != nHY + 1
		nDX = 0  nDY = 1
	but nCode = 82
		restart()
	ok

func restart
	aSnake = [[10,10],[9,10],[8,10]]
	nDX = 0
	nDY = 0
	nScore = 0
	lOver = false
	placeFood()
	draw()
	oStatus.setText("Press an arrow key (R restarts)")

func placeFood
	if len(aSnake) >= nCells * nCells	# the snake fills the board: no free cell to look for
		return
	ok
	while true
		aFood = [random(nCells - 1),random(nCells - 1)]
		lFree = true
		for aPart in aSnake
			if aPart[1] = aFood[1] and aPart[2] = aFood[2]
				lFree = false
			ok
		next
		if lFree
			return
		ok
	end

func onTick aArgs
	if lOver or (nDX = 0 and nDY = 0)
		return
	ok
	nX = aSnake[1][1] + nDX
	nY = aSnake[1][2] + nDY
	if nX < 0 or nY < 0 or nX >= nCells or nY >= nCells
		return gameOver()
	ok
	for aPart in aSnake
		if aPart[1] = nX and aPart[2] = nY
			return gameOver()
		ok
	next
	insert(aSnake,0,[nX,nY])
	if nX = aFood[1] and nY = aFood[2]
		nScore++
		oStatus.setText("Score: " + nScore)
		placeFood()
	else
		del(aSnake,len(aSnake))
	ok
	draw()

func gameOver
	lOver = true
	oStatus.setText("Game over - score " + nScore + " (R restarts)")

func draw
	g = oImage.createGraphics()
	g.setColor(jColor(20,30,20))
	g.fillRect(0,0,nCells * nSize,nCells * nSize)
	g.setColor(jColor(220,60,60))
	g.fillOval(aFood[1] * nSize + 1,aFood[2] * nSize + 1,nSize - 2,nSize - 2)
	for nI = 1 to len(aSnake)
		if nI = 1
			g.setColor(jColor(140,240,120))
		else
			g.setColor(jColor(70,170,70))
		ok
		g.fillRect(aSnake[nI][1] * nSize + 1,aSnake[nI][2] * nSize + 1,nSize - 2,nSize - 2)
	next
	g.dispose()
	oLabel.repaint()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aFood = [12,10]
	nDX = 1
	nDY = 0
	onTick(NULL)
	onTick(NULL)
	aChecks + ["the snake eats",nScore,1]
	aChecks + ["the snake grows",len(aSnake),4]
	restart()
	aChecks + ["restart",len(aSnake),3]
	aSnake = [[19,10],[18,10],[17,10]]
	nDX = 1
	nDY = 0
	onTick(NULL)
	aChecks + ["the wall ends the game",left(oStatus.getText(),9),"Game over"]
	aSnake = [[3,3],[2,3],[1,3]]
	aFood = [9,9]
	restart()
	aChecks + ["restart draws the board again",oImage.getRGB([aFood[1] * nSize + 8,aFood[2] * nSize + 8]) != oImage.getRGB([0,0]),true]
	return aChecks
