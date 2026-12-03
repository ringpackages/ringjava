# Lights Out: press a cell to toggle it and its neighbours until all the lights are off.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

C_SIZE = 5
aLights = list(C_SIZE * C_SIZE)
aCells = []
nPresses = 0

oFrame = new JFrame("Lights Out")
oFrame.setDefaultCloseOperation(2)
oGrid = new JPanel((new GridLayout).@New([C_SIZE,C_SIZE,4,4]))
oGrid.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[8,8,8,8]))
for nCell = 1 to C_SIZE * C_SIZE
	oCell = new JButton("")
	oCell.setContentAreaFilled(false)		# first: it turns opaque off, so setOpaque comes after it
	oCell.setOpaque(true)
	oCell.setFocusable(false)
	oCell.setActionCommand("" + nCell)
	oCell.addActionListener("onCell")
	aCells + oCell
	oGrid.add(oCell)
next
oInfo = new JLabel("")
oNew = new JButton("New game")
oNew.addActionListener("onNew")
oSouth = new JPanel(new BorderLayout)
oSouth.add([oInfo,"Center"])
oSouth.add([oNew,"East"])
oFrame.add([oGrid,"Center"])
oFrame.add([oSouth,"South"])
oFrame.setSize([340,400])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
newGame()
jAutoClose()
jMainLoop()

func lightsOn
	nOn = 0
	for nLight in aLights
		nOn += nLight
	next
	return nOn

func showLights
	for nCell = 1 to len(aLights)
		if aLights[nCell]
			aCells[nCell].setBackground(jColor(255,200,0))
		else
			aCells[nCell].setBackground(jColor(90,90,90))
		ok
	next
	nOn = lightsOn()
	if nOn = 0
		oInfo.setText("All lights are off - you won in " + nPresses + " presses!")
	else
		oInfo.setText("" + nOn + " lights on, presses: " + nPresses)
	ok

func toggle nCell
	aLights[nCell] = not aLights[nCell]

# toggle the cell and its neighbours
func flip nCell
	nRow = floor((nCell - 1) / C_SIZE)
	nCol = (nCell - 1) % C_SIZE
	toggle(nCell)
	if nRow > 0 toggle(nCell - C_SIZE) ok
	if nRow < C_SIZE - 1 toggle(nCell + C_SIZE) ok
	if nCol > 0 toggle(nCell - 1) ok
	if nCol < C_SIZE - 1 toggle(nCell + 1) ok

func onCell aArgs
	flip(0 + aArgs[1].getActionCommand())
	nPresses++
	showLights()

func onNew aArgs
	newGame()

func newGame
	aLights = list(C_SIZE * C_SIZE)
	while lightsOn() = 0                # random presses keep the game solvable; they can cancel each other, so press again
		for nStep = 1 to 12
			flip(random(C_SIZE * C_SIZE - 1) + 1)
		next
	end
	nPresses = 0
	showLights()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aLights = list(C_SIZE * C_SIZE)
	nPresses = 0
	aCells[13].doClick()
	aChecks + ["a press in the middle turns on five lights",lightsOn(),5]
	aCells[13].doClick()
	aChecks + ["the same press turns them off",lightsOn(),0]
	aChecks + ["the message",left(oInfo.getText(),23),"All lights are off - yo"]
	aCells[1].doClick()
	aChecks + ["a corner turns on three lights",lightsOn(),3]
	aChecks + ["a lit cell is gold",aCells[1].getBackground().getRed(),255]
	aChecks + ["an unlit cell is gray",aCells[25].getBackground().getRed(),90]
	return aChecks
