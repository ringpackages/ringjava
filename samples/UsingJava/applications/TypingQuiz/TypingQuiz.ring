# Typing quiz: type the sentence; the quiz measures the speed and counts the mistakes.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

aSentences = [
	"The quick brown fox jumps over the lazy dog",
	"Ring is a practical language for building applications",
	"Swing controls can be used from Ring programs",
	"A journey of a thousand miles begins with a single step"
]
cTarget = ""
nStartTime = 0
lStarted = false
nBest = 0

oFrame = new JFrame("Typing quiz")
oFrame.setDefaultCloseOperation(2)
oSentence = new JLabel("")
oSentence.setFont((new Font).@New(["SansSerif",0,16]))
oInput = new JTextField("")
oInput.setFont((new Font).@New(["SansSerif",0,16]))
oInput.getDocument().addDocumentListener("onChange")
oResult = new JLabel("")
oResult.setFont((new Font).@New(["SansSerif",1,14]))
oNew = new JButton("New sentence")
oNew.addActionListener("onNew")
oBest = new JLabel("")
oBottom = new JPanel
oBottom.add(oNew)
oBottom.add(oBest)
oMiddle = new JPanel((new GridLayout).@New([3,1,6,6]))
oMiddle.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[10,14,10,14]))
oMiddle.add(oSentence)
oMiddle.add(oInput)
oMiddle.add(oResult)
oFrame.add([oMiddle,"Center"])
oFrame.add([oBottom,"South"])
oFrame.setSize([640,230])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
newSentence()
jAutoClose()
jMainLoop()

func onNew aArgs
	newSentence()

func newSentence
	cTarget = aSentences[random(len(aSentences) - 1) + 1]
	oSentence.setText(cTarget)
	oInput.setText("")
	oResult.setText("Start typing...")
	oResult.setForeground(jColor(0,0,0))
	lStarted = false
	oInput.requestFocus()

# the number of typed characters that differ from the target (the part that is not typed yet does not count)
func mistakes cTyped
	nWrong = 0
	for x = 1 to len(cTarget)
		if x <= len(cTyped) and cTyped[x] != cTarget[x]
			nWrong++
		ok
	next
	if len(cTyped) > len(cTarget)
		nWrong += len(cTyped) - len(cTarget)
	ok
	return nWrong

# words per minute: five characters make a word
func wordsPerMinute nCharacters, nMilliseconds
	if nMilliseconds <= 0
		return 0
	ok
	return floor((nCharacters / 5) / (nMilliseconds / 60000))

func onChange aArgs
	typed()

func typed
	cTyped = oInput.getText()
	if cTyped = "" or cTarget = ""
		if cTyped = ""
			lStarted = false		# an empty box starts again: the clock runs from the next first key
		ok
		return
	but not lStarted
		nStartTime = java_now()
		lStarted = true
	ok
	if cTyped = cTarget
		nSpeed = wordsPerMinute(len(cTarget),java_now() - nStartTime)
		oResult.setText("Done! " + nSpeed + " words per minute")
		oResult.setForeground(jColor(0,100,0))
		if nSpeed > nBest
			nBest = nSpeed
			oBest.setText("Best: " + nBest + " wpm")
		ok
	else
		nWrong = mistakes(cTyped)
		if nWrong = 0
			oResult.setText("Good so far...")
			oResult.setForeground(jColor(0,0,0))
		else
			oResult.setText("" + nWrong + " characters are different")
			oResult.setForeground(jColor(178,34,34))
		ok
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	cTarget = "Ring"
	lStarted = false
	aChecks + ["no mistakes",mistakes("Rin"),0]
	aChecks + ["one mistake",mistakes("Rxn"),1]
	aChecks + ["extra characters count",mistakes("Ringxx"),2]
	aChecks + ["speed: 50 characters in 12 seconds",wordsPerMinute(50,12000),50]
	oInput.setText("Rx")
	typed()
	aChecks + ["the result shows the mistake",oResult.getText(),"1 characters are different"]
	oInput.setText("Ri")
	typed()
	aChecks + ["good so far",oResult.getText(),"Good so far..."]
	oInput.setText("Ring")
	typed()
	aChecks + ["done",left(oResult.getText(),5),"Done!"]
	oNew.doClick()
	aChecks + ["a new sentence",oResult.getText(),"Start typing..."]
	return aChecks
