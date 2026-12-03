# Dice roller: five dice drawn with their pips on a JCanvas, and statistics.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

C_DICE = 5
aDice = [1,1,1,1,1]
aCounts = list(6)
nRolls = 0

oCanvas = new JCanvas(420,90)
oFrame = new JFrame("Dice roller")
oFrame.setDefaultCloseOperation(2)
oRoll = new JButton("Roll")
oMany = new JButton("Roll 1000 times")
oRoll.addActionListener("onRoll")
oMany.addActionListener("onMany")
oTotal = new JLabel(" ")
oBar = new JPanel
oBar.add(oRoll)
oBar.add(oMany)
oBar.add(oTotal)
oStats = (new JTextArea).@New([8,30])
oStats.setEditable(false)
oStats.setFont((new Font).@New(["Monospaced",0,13]))
oTop = new JPanel(new BorderLayout)
oTop.add([oCanvas.component(),"North"])
oTop.add([oBar,"South"])
oFrame.add([oTop,"North"])
oFrame.add([oStats,"Center"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
draw()
jAutoClose()
jMainLoop()

# the pips of a die face: positions in a 3x3 grid
func pips nFace
	switch nFace
	on 1	return [5]
	on 2	return [1,9]
	on 3	return [1,5,9]
	on 4	return [1,3,7,9]
	on 5	return [1,3,5,7,9]
	on 6	return [1,3,4,6,7,9]
	off

func drawDie nIndex, nFace
	nX = 10 + (nIndex - 1) * 80
	oCanvas.color("white")
	oCanvas.fillRect(nX,10,70,70)
	oCanvas.color("black")
	oCanvas.rect(nX,10,70,70)
	for nPip in pips(nFace)
		nRow = floor((nPip - 1) / 3)
		nCol = (nPip - 1) % 3
		oCanvas.fillOval(nX + 9 + nCol * 20,19 + nRow * 20,12,12)
	next

func draw
	oCanvas.clear(jColor(46,125,50))
	for nIndex = 1 to C_DICE
		drawDie(nIndex,aDice[nIndex])
	next
	nSum = 0
	for nFace in aDice
		nSum += nFace
	next
	oTotal.setText("Total: " + nSum)
	cText = "Rolls of a single die: " + nRolls + nl
	for nFace = 1 to 6
		nBar = 0
		if nRolls > 0
			nBar = floor(aCounts[nFace] * 30 / nRolls)
		ok
		cText += string(nFace) + ": " + copy("#",nBar) + " " + aCounts[nFace] + nl
	next
	oStats.setText(cText)
	oCanvas.update()

func onRoll aArgs
	rollAll()

func onMany aArgs
	rollMany(1000)

func rollAll
	for nIndex = 1 to C_DICE
		aDice[nIndex] = random(5) + 1
		aCounts[aDice[nIndex]]++
		nRolls++
	next
	draw()

func rollMany nTimes
	for nTime = 1 to nTimes
		nFace = random(5) + 1
		aCounts[nFace]++
		nRolls++
	next
	draw()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["a six has six pips",len(pips(6)),6]
	aChecks + ["a one has one pip",len(pips(1)),1]
	oRoll.doClick(NULL)
	aChecks + ["five dice were rolled",nRolls,5]
	nInRange = 0
	for nFace in aDice
		if nFace >= 1 and nFace <= 6
			nInRange++
		ok
	next
	aChecks + ["all faces are 1 to 6",nInRange,5]
	oMany.doClick(NULL)
	aChecks + ["a thousand more",nRolls,1005]
	nSum = 0
	for nCount in aCounts
		nSum += nCount
	next
	aChecks + ["the counts add up",nSum,1005]
	aChecks + ["the total label",left(oTotal.getText(),6),"Total:"]
	aChecks + ["the statistics",left(oStats.getText(NULL),22),"Rolls of a single die:"]
	return aChecks
