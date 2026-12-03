# Hangman: guess the word letter by letter; the gallows is drawn on a JCanvas.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

aWords = ["RING","PROGRAMMING","LANGUAGE","WINDOWS","SWING","EXTENSION","CALCULATOR","KEYBOARD","DEVELOPER","FUNCTION"]
cWord = ""
cGuessed = ""
nWrong = 0
C_MAXWRONG = 6
aLetterButtons = []

oCanvas = new JCanvas(200,200)
oWord = new JLabel("")
oWord.setFont((new Font).@New(["Monospaced",1,22]))
oInfo = new JLabel("")
oRight = new JPanel((new GridLayout).@New([3,1,4,4]))
oRight.add(oWord)
oRight.add(oInfo)
oNew = new JButton("New word")
oNew.addActionListener("onNew")
oRight.add(oNew)
oTop = new JPanel(new BorderLayout)
oTop.add([oCanvas.component(),"West"])
oTop.add([oRight,"Center"])
oKeys = new JPanel((new GridLayout).@New([3,9,3,3]))
for nLetter = 0 to 25
	cLetter = char(65 + nLetter)
	oButton = new JButton(cLetter)
	oButton.setMargin((new Insets).@New([2,2,2,2]))
	oButton.setActionCommand(cLetter)
	oButton.addActionListener("onLetter")
	aLetterButtons + oButton
	oKeys.add(oButton)
next
oFrame = new JFrame("Hangman")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oTop,"Center"])
oFrame.add([oKeys,"South"])
oFrame.setSize([480,380])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
newGame()
jAutoClose()
jMainLoop()

func onNew aArgs
	newGame()

func newGame
	cWord = aWords[random(len(aWords) - 1) + 1]
	cGuessed = ""
	nWrong = 0
	for oButton in aLetterButtons
		oButton.setEnabled(true)
	next
	showState()

# the word with the unknown letters as underscores
func maskedWord
	cMask = ""
	for x = 1 to len(cWord)
		if substr(cGuessed,cWord[x])
			cMask += cWord[x] + " "
		else
			cMask += "_ "
		ok
	next
	return trim(cMask)

func isWon
	return substr(maskedWord(),"_") = 0

func onLetter aArgs
	letter(aArgs[1].getActionCommand())

func letter cLetter
	if substr(cGuessed,cLetter) or nWrong >= C_MAXWRONG or isWon()
		return
	ok
	cGuessed += cLetter
	aLetterButtons[ascii(cLetter) - 64].setEnabled(false)
	if not substr(cWord,cLetter)
		nWrong++
	ok
	showState()

func drawGallows
	oCanvas.clear("white")
	oCanvas.color("black")
	oCanvas.lineWidth(4)
	oCanvas.line(20,190,180,190)
	oCanvas.line(60,190,60,20)
	oCanvas.line(60,20,130,20)
	oCanvas.lineWidth(3)
	oCanvas.line(130,20,130,40)
	if nWrong >= 1 oCanvas.oval(118,40,24,24) ok
	if nWrong >= 2 oCanvas.line(130,64,130,115) ok
	if nWrong >= 3 oCanvas.line(130,75,110,100) ok
	if nWrong >= 4 oCanvas.line(130,75,150,100) ok
	if nWrong >= 5 oCanvas.line(130,115,112,145) ok
	if nWrong >= 6 oCanvas.line(130,115,148,145) ok
	oCanvas.update()

func showState
	oWord.setText(maskedWord())
	if isWon()
		oInfo.setText("You won!")
	but nWrong >= C_MAXWRONG
		oInfo.setText("You lost. The word was " + cWord)
		oWord.setText(cWord)
	else
		oInfo.setText("Wrong guesses: " + nWrong + " of " + C_MAXWRONG)
	ok
	drawGallows()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	cWord = "RING"
	cGuessed = ""
	nWrong = 0
	showState()
	aChecks + ["the word is hidden",oWord.getText(),"_ _ _ _"]
	letter("R")
	aChecks + ["a right letter shows",oWord.getText(),"R _ _ _"]
	aChecks + ["and does not count as wrong",nWrong,0]
	letter("Z")
	aChecks + ["a wrong letter counts",nWrong,1]
	aChecks + ["its key is disabled",aLetterButtons[26].isEnabled(),false]
	letter("Z")
	aChecks + ["the same letter is ignored",nWrong,1]
	letter("I")
	letter("N")
	letter("G")
	aChecks + ["the game is won",oInfo.getText(),"You won!"]
	cWord = "RING"
	cGuessed = ""
	nWrong = 0
	for cLetter in ["A","B","C","D","E","F"]
		letter(cLetter)
	next
	aChecks + ["six mistakes lose",oInfo.getText(),"You lost. The word was RING"]
	return aChecks
