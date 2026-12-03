# Towers of Hanoi: click a peg to pick its top disk, click another peg to drop it; or let the program solve it.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

nDisks = 4
aPegs = [[],[],[]]	# each peg is a list of disk sizes, the bottom disk first
nHeld = 0		# the peg we picked from (0 = nothing in the hand)
nMoves = 0
aPlan = []		# the moves of the solver: [from,to]
nPlanned = 0
lSolving = false	# true while the solver plays: clicks are ignored

oCanvas = new JCanvas(600,300)
oFrame = new JFrame("Towers of Hanoi")
oFrame.setDefaultCloseOperation(2)
oCount = new JSpinner((new SpinnerNumberModel).@New([4,1,8,1]))
oNew = new JButton("New")
oSolve = new JButton("Solve")
oNew.addActionListener("onNew")
oSolve.addActionListener("onSolve")
oInfo = new JLabel("")
oBar = new JPanel
oBar.add(new JLabel("Disks:"))
oBar.add(oCount)
oBar.add(oNew)
oBar.add(oSolve)
oBar.add(oInfo)
oFrame.add([oCanvas.component(),"Center"])
oFrame.add([oBar,"South"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oCanvas.onPress("onPress")
oSolver = jTimer(300,"onStep")
newGame()
jAutoClose()
jMainLoop()
oSolver.stop()

func onNew aArgs
	newGame()

func onSolve aArgs
	startSolver()

func onStep aArgs
	solverStep()

func newGame
	oSolver.stop()
	lSolving = false
	nDisks = floor(0 + oCount.getValue())
	aPegs = [[],[],[]]
	for nSize = nDisks to 1 step -1
		aPegs[1] + nSize
	next
	nHeld = 0
	nMoves = 0
	draw()

func diskColor nSize
	aColors = [[230,25,75],[245,130,49],[255,225,25],[60,180,75],[67,99,216],[145,30,180],[240,50,230],[128,128,0]]
	return jColor(aColors[nSize][1],aColors[nSize][2],aColors[nSize][3])

func draw
	oCanvas.clear("white")
	for nPeg = 1 to 3
		nX = 100 + (nPeg - 1) * 200
		oCanvas.color(jColor(139,69,19))
		oCanvas.fillRect(nX - 4,60,8,220)
		if nPeg = nHeld
			oCanvas.color(jColor(255,140,0))
		else
			oCanvas.color("gray")
		ok
		oCanvas.fillRect(nX - 60,282,120,8)
		for nLevel = 1 to len(aPegs[nPeg])
			nSize = aPegs[nPeg][nLevel]
			nWidth = 20 + nSize * 14
			oCanvas.color(diskColor(nSize))
			oCanvas.fillRect(nX - floor(nWidth / 2),262 - (nLevel - 1) * 24,nWidth,20)
		next
	next
	if isSolved()
		oInfo.setText("Solved in " + nMoves + " moves (minimum " + (pow(2,nDisks) - 1) + ")")
	else
		oInfo.setText("Moves: " + nMoves)
	ok
	oCanvas.update()

func isSolved
	return len(aPegs[3]) = nDisks

# can the top disk of nFrom go to nTo
func canMove nFrom, nTo
	if nFrom = nTo or len(aPegs[nFrom]) = 0
		return false
	but len(aPegs[nTo]) = 0
		return true
	ok
	return aPegs[nFrom][len(aPegs[nFrom])] < aPegs[nTo][len(aPegs[nTo])]

func moveDisk nFrom, nTo
	if not canMove(nFrom,nTo)
		return false
	ok
	aPegs[nTo] + aPegs[nFrom][len(aPegs[nFrom])]
	del(aPegs[nFrom],len(aPegs[nFrom]))
	nMoves++
	return true

func onPress nMouseX, nMouseY
	clicked(nMouseX)

func clicked nMouseX
	if lSolving		# a click would leave a disk in the hand while the solver moves the disks
		return
	ok
	nPeg = floor(nMouseX / 200) + 1
	if nPeg > 3
		nPeg = 3
	ok
	if nHeld = 0
		if len(aPegs[nPeg]) > 0
			nHeld = nPeg
		ok
	else
		moveDisk(nHeld,nPeg)
		nHeld = 0
	ok
	draw()

# the recursive solution, collected as a list of moves
func solve nCount, nFrom, nTo, nVia
	if nCount = 0
		return
	ok
	solve(nCount - 1,nFrom,nVia,nTo)
	aPlan + [nFrom,nTo]
	solve(nCount - 1,nVia,nTo,nFrom)

func startSolver
	newGame()
	aPlan = []
	solve(nDisks,1,3,2)
	nPlanned = 0
	lSolving = true
	oSolver.start()

func solverStep
	nPlanned++
	if nPlanned > len(aPlan)
		oSolver.stop()
		lSolving = false
		return
	ok
	moveDisk(aPlan[nPlanned][1],aPlan[nPlanned][2])
	draw()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	newGame()
	aChecks + ["four disks on the first peg",len(aPegs[1]),4]
	aChecks + ["a big disk cannot go on a small one",canMove(1,2),true]
	clicked(100)
	clicked(300)
	aChecks + ["a click moves the top disk",len(aPegs[2]),1]
	aChecks + ["and counts as a move",nMoves,1]
	clicked(100)
	clicked(300)
	aChecks + ["a bigger disk is refused",len(aPegs[2]),1]
	oCount.setValue(3)
	oNew.doClick()
	aChecks + ["the spinner sets the disks",nDisks,3]
	aPlan = []
	solve(nDisks,1,3,2)
	aChecks + ["the plan has 7 moves",len(aPlan),7]
	for aMove in aPlan
		moveDisk(aMove[1],aMove[2])
	next
	aChecks + ["the plan solves it",isSolved(),true]
	draw()
	aChecks + ["the message",left(oInfo.getText(),9),"Solved in"]
	# a click during the solver is ignored
	newGame()
	startSolver()
	clicked(100)
	aChecks + ["no disk in the hand while solving",nHeld,0]
	newGame()
	clicked(100)
	aChecks + ["clicks work again after New",nHeld,1]
	newGame()
	return aChecks
