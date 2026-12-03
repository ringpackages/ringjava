# A memory game: find the pairs. A Swing timer turns two different cards back.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

aSymbols = ["A","B","C","D","E","F","G","H"]
aCards = []                    # the symbol of each card
aButtons = []
aOpen = []                     # the cards that are turned now
nFound = 0
nMoves = 0
lBusy = false

oFrame = new JFrame("Memory")
oFrame.setDefaultCloseOperation(2)
oGrid = new JPanel((new GridLayout).@New([4,4,6,6]))
oGrid.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[8,8,8,8]))
oStatus = new JLabel("Find the 8 pairs")
oStatus.setHorizontalAlignment(0)
oNew = new JButton("New game")
oNew.addActionListener("onNew")
for nI = 1 to 16
	oButton = new JButton("?")
	oButton.setFont((new Font).@New(["SansSerif",1,28]))
	oButton.setActionCommand("" + nI)
	oButton.addActionListener("onCard")
	aButtons + oButton
	oGrid.add(oButton)
next
oSouth = new JPanel(new BorderLayout)
oSouth.add([oStatus,"Center"])
oSouth.add([oNew,"East"])
oFrame.add([oGrid,"Center"])
oFrame.add([oSouth,"South"])
oFrame.setSize([360,420])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oHide = jTimer(700,"onHide")
oHide.setRepeats(false)
shuffleCards()
jAutoClose()
jMainLoop()

func shuffleCards
	oHide.stop()		# a pending turn back must not hide a card of the new game
	aCards = []
	for cSymbol in aSymbols
		aCards + cSymbol
		aCards + cSymbol
	next
	for nI = len(aCards) to 2 step -1               # Fisher-Yates
		nJ = 1 + random(nI - 1)
		cTemp = aCards[nI]
		aCards[nI] = aCards[nJ]
		aCards[nJ] = cTemp
	next
	for oButton in aButtons
		oButton.setText("?")
		oButton.setEnabled(true)
	next
	aOpen = []
	nFound = 0
	nMoves = 0
	lBusy = false
	oStatus.setText("Find the 8 pairs")

func onNew aArgs
	shuffleCards()

func onCard aArgs
	nCard = 0 + aArgs[1].getActionCommand()
	if lBusy or find(aOpen,nCard) > 0
		return
	ok
	aButtons[nCard].setText(aCards[nCard])
	aOpen + nCard
	if len(aOpen) = 2
		nMoves++
		if aCards[aOpen[1]] = aCards[aOpen[2]]
			aButtons[aOpen[1]].setEnabled(false)
			aButtons[aOpen[2]].setEnabled(false)
			aOpen = []
			nFound++
			if nFound = 8
				oStatus.setText("Done in " + nMoves + " moves!")
			else
				oStatus.setText("Found " + nFound + " pairs, " + nMoves + " moves")
			ok
		else
			lBusy = true
			oHide.start()
		ok
	ok

func onHide aArgs
	for nCard in aOpen
		aButtons[nCard].setText("?")
	next
	aOpen = []
	lBusy = false
	oStatus.setText("Found " + nFound + " pairs, " + nMoves + " moves")

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	nB = 0
	for n = 2 to 16
		if aCards[n] = aCards[1]
			nB = n
		ok
	next
	aButtons[1].doClick()
	aButtons[nB].doClick()
	aChecks + ["a pair found",nFound,1]
	oNew.doClick()
	aChecks + ["New game",nFound,0]
	return aChecks
