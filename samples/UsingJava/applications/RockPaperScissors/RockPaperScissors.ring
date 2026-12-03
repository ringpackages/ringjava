# Rock, paper, scissors against the computer.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

aNames = ["Rock","Paper","Scissors"]
nWins = 0
nLosses = 0
nTies = 0

oFrame = new JFrame("Rock, paper, scissors")
oFrame.setDefaultCloseOperation(2)
aButtons = []
oBar = new JPanel
oBar.add(new JLabel("Choose:"))
for nChoice = 1 to 3
	oButton = new JButton(aNames[nChoice])
	oButton.setActionCommand("" + nChoice)
	oButton.addActionListener("onChoice")
	aButtons + oButton
	oBar.add(oButton)
next
oResult = new JLabel("Make your move")
oResult.setFont((new Font).@New(["SansSerif",1,16]))
oResult.setHorizontalAlignment(0)
oScore = new JLabel("")
oScore.setHorizontalAlignment(0)
oHistory = new DefaultListModel
oTop = new JPanel((new GridLayout).@New([3,1,4,4]))
oTop.add(oBar)
oTop.add(oResult)
oTop.add(oScore)
oFrame.add([oTop,"North"])
oFrame.add([new JScrollPane(new JList(oHistory)),"Center"])
oFrame.setSize([400,320])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
showScore()
jAutoClose()
jMainLoop()

# 1 = the player wins, 0 = tie, -1 = the computer wins (rock = 1, paper = 2, scissors = 3)
func compare nPlayer, nComputer
	if nPlayer = nComputer
		return 0
	but (nPlayer = 1 and nComputer = 3) or (nPlayer = 2 and nComputer = 1) or (nPlayer = 3 and nComputer = 2)
		return 1
	ok
	return -1

func showScore
	oScore.setText("Wins " + nWins + "   Losses " + nLosses + "   Ties " + nTies)

func playAgainst nPlayer, nComputer
	nOutcome = compare(nPlayer,nComputer)
	switch nOutcome
	on 1
		nWins++
		cText = "You win! " + aNames[nPlayer] + " beats " + aNames[nComputer]
	on 0
		nTies++
		cText = "Tie: both chose " + aNames[nPlayer]
	on -1
		nLosses++
		cText = "You lose. " + aNames[nComputer] + " beats " + aNames[nPlayer]
	off
	oResult.setText(cText)
	oHistory.insertElementAt(cText,0)
	showScore()
	return nOutcome

func onChoice aArgs
	playAgainst(0 + aArgs[1].getActionCommand(),random(2) + 1)

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["rock beats scissors",compare(1,3),1]
	aChecks + ["paper beats rock",compare(2,1),1]
	aChecks + ["scissors lose to rock",compare(3,1),-1]
	aChecks + ["a tie",compare(2,2),0]
	playAgainst(1,3)
	aChecks + ["a win",oResult.getText(),"You win! Rock beats Scissors"]
	playAgainst(1,2)
	aChecks + ["a loss",oResult.getText(),"You lose. Paper beats Rock"]
	playAgainst(3,3)
	aChecks + ["a tie text",oResult.getText(),"Tie: both chose Scissors"]
	aChecks + ["the score",oScore.getText(),"Wins 1   Losses 1   Ties 1"]
	aButtons[2].doClick(NULL)
	aChecks + ["a button plays a round",nWins + nLosses + nTies,4]
	aChecks + ["the history",oHistory.getSize(),4]
	return aChecks
