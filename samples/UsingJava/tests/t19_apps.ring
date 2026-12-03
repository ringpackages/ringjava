load "testlib.ring"
# the buttons of the applications do what they say: a copy of the program gets code that presses them (before jAutoClose()) and prints what it sees
cRoot = currentdir() + "/../applications/"

jtCheck("AddressBook",runApp("AddressBook",'
? oModel.getRowCount()
oSearch.setText("cairo")
? oModel.getRowCount()
oSearch.setText("")
oName.setText("Zed")
oCity.setText("Luxor")
oAdd.doClick(NULL)
? oModel.getRowCount()
oTable.setRowSelectionInterval(0,0)
oDelete.doClick(NULL)
? oModel.getRowCount()
'),"4,2,5,4")

jtCheck("TicTacToe",runApp("TicTacToe",'
for n = 1 to 5
	aButtons[n].doClick(NULL)
next
? oStatus.getText()
aButtons[6].doClick(NULL) aButtons[7].doClick(NULL)
? oStatus.getText()
oNew.doClick(NULL)
? oStatus.getText()
'),"O plays,X wins!,X plays")

jtCheck("UnitConverter",runApp("UnitConverter",'
oValue.setText("100")
? oResult.getText()
oValue.setText("x")
? oResult.getText()
oKind.setSelectedIndex(2)
oValue.setText("100")
oTo.setSelectedIndex(1)
? oResult.getText()
'),"0.1,-,212")

jtCheck("WordCounter",runApp("WordCounter",'
oText.setText("a b a")
? oStats.getText()
'),"3 words, 2 different, 5 characters")

jtCheck("Stopwatch",runApp("Stopwatch",'
oStartStop.doClick(NULL)
oLap.doClick(NULL)
? oLaps.getSize()
oReset.doClick(NULL)
? oTime.getText() + " " + oLaps.getSize()
'),"1,00:00.0 0")

jtCheck("MemoryGame",runApp("MemoryGame",'
nB = 0
for n = 2 to 16
	if aCards[n] = aCards[1]
		nB = n
	ok
next
aButtons[1].doClick(NULL)
aButtons[nB].doClick(NULL)
? nFound
oNew.doClick(NULL)
? nFound
'),"1,0")

jtCheck("Notepad",runApp("Notepad",'
cFile = currentdir() + "/_note.txt"
oText.setText("hello")
saveFile()
oText.setText("")
openFile(cFile)
? oText.getText(NULL)
remove(cFile)
'),"hello")
jtSummary()

# runs the application with the code before jAutoClose(): the lines it prints, joined with ","
func runApp cName, cCode
	cSource = read(cRoot + cName + "/" + cName + ".ring")
	cSource = substr(cSource,"jAutoClose()",cCode + nl + "jAutoClose()")
	cTemp = cRoot + cName + "/_test.ring"
	write(cTemp,cSource)
	cOut = currentdir() + "/_app.txt"
	if isWindows()
		cCommand = 'set RINGJAVA_AUTOCLOSE=1000&& cd /d "' + substr(cRoot + cName,"/","\") + '" && ring _test.ring > "' + substr(cOut,"/","\") + '" 2>&1'
	else
		cCommand = 'cd "' + cRoot + cName + '" && RINGJAVA_AUTOCLOSE=1000 ring _test.ring > "' + cOut + '" 2>&1'
	ok
	system(cCommand)
	remove(cTemp)
	cText = read(cOut)
	remove(cOut)
	aLines = str2list(substr(cText,char(13),""))
	cResult = ""
	for cLine in aLines
		if trim(cLine) != ""
			if cResult != ""
				cResult += ","
			ok
			cResult += trim(cLine)
		ok
	next
	return cResult
