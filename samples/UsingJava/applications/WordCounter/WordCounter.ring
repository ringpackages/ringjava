# Word counter: type or paste text, the statistics and the most frequent words update while you type.
load "java.ring"

using {
	"javax.swing"
	"javax.swing.event"
	"java.awt"
}

oFrame = new JFrame("Word counter")
oFrame.setDefaultCloseOperation(2)
oText = new JTextArea("Ring is a simple language. Java is a big platform. Ring can use the Java platform, and the Java platform can run Ring.")
oText.setLineWrap(true)
oText.setWrapStyleWord(true)
oStats = new JLabel(" ")
oTop = (new JTextArea).@New([8,20])
oTop.setEditable(false)
oTop.setFont((new Font).@New(["Monospaced",0,13]))
oSplit = (new JSplitPane).@New([0,new JScrollPane(oText),new JScrollPane(oTop)])
oSplit.setDividerLocation(130)
oFrame.add([oSplit,"Center"])
oFrame.add([oStats,"South"])
oFrame.setSize([460,380])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oText.getDocument().addDocumentListener("onChange")
update()
jAutoClose()
jMainLoop()

func onChange aArgs
	update()

func update
	cText = oText.getText()
	aWords = words(cText)
	aCount = []                                # [word, count] pairs, as a list with a lookup table
	aIndex = []
	for cWord in aWords
		nPos = find(aIndex,cWord)
		if nPos = 0
			aIndex + cWord
			aCount + [cWord,1]
		else
			aCount[nPos][2]++
		ok
	next
	aCount = sort(aCount,2)                    # by count, the biggest last
	oStats.setText(" " + len(aWords) + " words, " + len(aIndex) + " different, " + oText.getDocument().getLength() + " characters")
	cTop = ""
	for nI = len(aCount) to Math.max(1,len(aCount) - 9) step -1
		cTop += aCount[nI][1] + " : " + aCount[nI][2] + nl
	next
	oTop.setText(cTop)

func words cText
	aList = []
	cWord = ""
	cText = lower(cText) + " "
	for nI = 1 to len(cText)
		cChar = cText[nI]
		if isalpha(cChar) or cChar = "'" or ascii(cChar) > 127	# the bytes of a UTF-8 letter (Arabic, accents) are above 127
			cWord += cChar
		else
			if cWord != ""
				aList + cWord
				cWord = ""
			ok
		ok
	next
	return aList

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oText.setText("a b a")
	aChecks + ["the statistics",oStats.getText()," 3 words, 2 different, 5 characters"]
	aArabic = char(216) + char(167) + char(216) + char(168) + " " + char(216) + char(167)
	aChecks + ["letters that are not ASCII stay in a word",len(words(aArabic)),2]
	return aChecks
