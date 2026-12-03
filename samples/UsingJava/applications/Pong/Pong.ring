# Pong: Up/Down (or W/S) move your paddle, the computer plays the other one. A Swing timer moves the ball.
load "java.ring"

using {
	"javax.swing"
	"java.awt.event"
}

C_WIDTH = 600
C_HEIGHT = 400
C_PADDLE_HEIGHT = 80
C_PADDLE_WIDTH = 12

nPlayerY = 160		# the top of the paddles
nComputerY = 160
nBallX = 300
nBallY = 200
nBallDX = 5
nBallDY = 3
nPlayerScore = 0
nComputerScore = 0
nPlayerMove = 0		# -1, 0 or 1 while a key is held
nUpHeld = 0		# 1 while Up or W is held
nDownHeld = 0

oCanvas = new JCanvas(C_WIDTH,C_HEIGHT)
oScore = new JLabel("")
oFrame = new JFrame("Pong")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oScore,"North"])
oFrame.add([oCanvas.component(),"Center"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oCanvas.component().setFocusable(true)
oCanvas.component().addKeyListener("onKey")
oCanvas.component().requestFocus()
oTimer = jTimer(20,"onTick")
oTimer.start()
draw()
jAutoClose()
jMainLoop()
oTimer.stop()

func onKey aArgs
	if cJavaMethod = "keyPressed"
		keyChanged(aArgs[1].getKeyCode(),true)
	but cJavaMethod = "keyReleased"
		keyChanged(aArgs[1].getKeyCode(),false)
	ok

func keyChanged nCode, lDown
	nDirection = 0
	if nCode = 38 or nCode = 87         # Up, W
		nDirection = -1
	but nCode = 40 or nCode = 83        # Down, S
		nDirection = 1
	else
		return
	ok
	if nDirection = -1		# two keys can be held: releasing one must not stop the other
		nUpHeld = lDown
	else
		nDownHeld = lDown
	ok
	nPlayerMove = nDownHeld - nUpHeld

func clampPaddle nY
	if nY < 0
		return 0
	but nY > C_HEIGHT - C_PADDLE_HEIGHT
		return C_HEIGHT - C_PADDLE_HEIGHT
	ok
	return nY

# the ball speeds up at every hit; a ball faster than the paddle is thick would pass through it
func limitSpeed
	if fabs(nBallDX) > 14
		nBallDX = 14 * nBallDX / fabs(nBallDX)
	ok
	if fabs(nBallDY) > 9
		nBallDY = 9 * nBallDY / fabs(nBallDY)
	ok

func serve nDirection
	nBallX = C_WIDTH / 2
	nBallY = C_HEIGHT / 2
	nBallDX = 5 * nDirection
	nBallDY = 3

func onTick aArgs
	tick()

# one step of the game
func tick
	nPlayerY = clampPaddle(nPlayerY + nPlayerMove * 7)
	nTarget = nBallY - C_PADDLE_HEIGHT / 2      # the computer follows the ball slowly
	if nComputerY < nTarget - 4
		nComputerY = clampPaddle(nComputerY + 4)
	but nComputerY > nTarget + 4
		nComputerY = clampPaddle(nComputerY - 4)
	ok
	nBallX += nBallDX
	nBallY += nBallDY
	if nBallY < 6 or nBallY > C_HEIGHT - 6
		nBallDY = -nBallDY
	ok
	if nBallDX < 0 and nBallX < 30 + C_PADDLE_WIDTH and nBallY >= nPlayerY and nBallY <= nPlayerY + C_PADDLE_HEIGHT
		nBallDX = -nBallDX * 1.05
		nBallDY += (nBallY - (nPlayerY + C_PADDLE_HEIGHT / 2)) / 12
		limitSpeed()
	ok
	if nBallDX > 0 and nBallX > C_WIDTH - 30 - C_PADDLE_WIDTH and nBallY >= nComputerY and nBallY <= nComputerY + C_PADDLE_HEIGHT
		nBallDX = -nBallDX * 1.05
		nBallDY += (nBallY - (nComputerY + C_PADDLE_HEIGHT / 2)) / 12
		limitSpeed()
	ok
	if nBallX < 0
		nComputerScore++
		serve(1)
	but nBallX > C_WIDTH
		nPlayerScore++
		serve(-1)
	ok
	draw()

func draw
	oCanvas.clear("black")
	oCanvas.color("gray")
	for nY = 0 to C_HEIGHT step 24
		oCanvas.fillRect(C_WIDTH / 2 - 2,nY,4,12)
	next
	oCanvas.color(jColor(30,144,255))
	oCanvas.fillRect(30,floor(nPlayerY),C_PADDLE_WIDTH,C_PADDLE_HEIGHT)
	oCanvas.color(jColor(255,99,71))
	oCanvas.fillRect(C_WIDTH - 30 - C_PADDLE_WIDTH,floor(nComputerY),C_PADDLE_WIDTH,C_PADDLE_HEIGHT)
	oCanvas.color("white")
	oCanvas.fillOval(floor(nBallX) - 7,floor(nBallY) - 7,14,14)
	oScore.setText("  You " + nPlayerScore + "  :  " + nComputerScore + " Computer")
	oCanvas.update()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oTimer.stop()
	aChecks + ["paddle stays on top",clampPaddle(-20),0]
	aChecks + ["paddle stays at the bottom",clampPaddle(500),C_HEIGHT - C_PADDLE_HEIGHT]
	keyChanged(87,true)
	aChecks + ["W moves up",nPlayerMove,-1]
	keyChanged(87,false)
	aChecks + ["the key up stops it",nPlayerMove,0]
	keyChanged(40,true)
	aChecks + ["Down moves down",nPlayerMove,1]
	keyChanged(40,false)
	nPlayerY = 100
	nComputerY = 100
	nBallX = 25
	nBallY = 130
	nBallDX = -5
	nBallDY = 0
	tick()
	aChecks + ["the paddle returns the ball",nBallDX > 0,true]
	nBallX = C_WIDTH - 2
	nBallY = 10
	nBallDX = 5
	nBallDY = 0
	nPlayerScore = 0
	tick()
	aChecks + ["a goal counts",nPlayerScore,1]
	aChecks + ["the score text",trim(oScore.getText()),"You 1  :  0 Computer"]
	keyChanged(38,true)
	keyChanged(40,true)
	keyChanged(38,false)
	aChecks + ["releasing Up keeps Down",nPlayerMove,1]
	keyChanged(40,false)
	nBallDX = 80
	nBallDY = -50
	limitSpeed()
	aChecks + ["the ball speed is limited",nBallDX * 100 + nBallDY,1391]
	return aChecks
