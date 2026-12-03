# Guess the number between 1 and 100: higher/lower hints and a list of the guesses.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

nSecret = 0
nAttempts = 0
lWon = false		# the number was found: more guesses are ignored
nBest = 0

oFrame = new JFrame("Guess the number")
oFrame.setDefaultCloseOperation(2)
oGuess = new JSpinner((new SpinnerNumberModel).@New([50,1,100,1]))
oGuessButton = new JButton("Guess")
oNew = new JButton("New game")
oGuessButton.addActionListener("onGuess")
oNew.addActionListener("onNew")
oBar = new JPanel
oBar.add(new JLabel("I am thinking of a number between 1 and 100:"))
oBar.add(oGuess)
oBar.add(oGuessButton)
oBar.add(oNew)
oHint = new JLabel("")
oHint.setFont((new Font).@New(["SansSerif",1,15]))
oHint.setHorizontalAlignment(0)
oHistory = new DefaultListModel
oTop = new JPanel(new BorderLayout)
oTop.add([oBar,"North"])
oTop.add([oHint,"Center"])
oFrame.add([oTop,"North"])
oFrame.add([new JScrollPane(new JList(oHistory)),"Center"])
oFrame.setSize([420,320])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
newGame()
jAutoClose()
jMainLoop()

func onNew aArgs
	newGame()

func onGuess aArgs
	guess(floor(0 + oGuess.getValue()))

func newGame
	nSecret = random(99) + 1
	nAttempts = 0
	lWon = false
	oHint.setText("Take a guess")
	oHistory.clear()
	oGuess.setValue(50)

func guess nNumber
	if lWon
		return
	ok
	nAttempts++
	if nNumber < nSecret
		cResult = "too low"
	but nNumber > nSecret
		cResult = "too high"
	else
		cResult = "correct"
	ok
	oHistory.insertElementAt("" + nAttempts + ". " + nNumber + " is " + cResult,0)
	if cResult = "correct"
		lWon = true
		oHint.setText("Yes! " + nNumber + " in " + nAttempts + " attempts")
		if nBest = 0 or nAttempts < nBest
			nBest = nAttempts
		ok
	else
		oHint.setText("Try a number that is " + substr(cResult,"too ","") + "er")
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	nSecret = 40
	nAttempts = 0
	oHistory.clear()
	oGuess.setValue(10)
	oGuessButton.doClick()
	aChecks + ["too low",oHint.getText(),"Try a number that is lower"]
	oGuess.setValue(90)
	oGuessButton.doClick()
	aChecks + ["too high",oHint.getText(),"Try a number that is higher"]
	oGuess.setValue(40)
	oGuessButton.doClick()
	aChecks + ["correct",oHint.getText(),"Yes! 40 in 3 attempts"]
	aChecks + ["three lines in the list",oHistory.getSize(),3]
	aChecks + ["the best score",nBest,3]
	oNew.doClick()
	aChecks + ["new game",nAttempts,0]
	aChecks + ["the secret is in range",nSecret >= 1 and nSecret <= 100,true]
	return aChecks
