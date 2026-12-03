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
jtCheck("TodoList",runApp("TodoList",'
? len(aIds)
oTitle.setText("Water the plants")
oAdd.doClick(NULL)
? len(aIds)
oList.setSelectedIndex(0)
oToggle.doClick(NULL)
oFilter.setSelectedIndex(1)
? len(aIds)
oFilter.setSelectedIndex(0)
oList.setSelectedIndex(0)
oDelete.doClick(NULL)
? len(aIds)
'),"3,4,2,3")

jtCheck("PaintBoard",runApp("PaintBoard",'
oTool.setSelectedIndex(2)
onPress(10,10)
onRelease(60,40)
? oCanvas.pixel(10,20)
? oCanvas.pixel(30,30)
aColourButtons[2].doClick(NULL)
? cColour
oClear.doClick(NULL)
? oCanvas.pixel(10,20)
'),"0,16777215,red,16777215")

jtCheck("SalesExplorer",runApp("SalesExplorer",'
? oModel.getRowCount()
oRegion.setSelectedIndex(1)
refresh()
? oModel.getRowCount()
oRegion.setSelectedIndex(0)
oSearch.setText("coffee")
refresh()
? oModel.getRowCount()
oRegion.setSelectedIndex(1)
refresh()
? oModel.getRowCount()
'),"40,10,10,0")

jtCheck("WebDashboard",runApp("WebDashboard",'
oStart.doClick(NULL)
? left(cBase,7)
? jHttpGet(cBase + "/hello/Ann")[2]
? nHits
oStop.doClick(NULL)
? oAddress.getText()
'),"http://,Hello Ann,1,not running")
jtCheck("ExpenseTracker",runApp("ExpenseTracker",'
? oModel.getRowCount()
oAmount.setText("12.5")
oAdd.doClick(NULL)
? oModel.getRowCount()
? oDb.sum("Expenses","Amount",[])
oTable.setRowSelectionInterval(0,0)
oDelete.doClick(NULL)
? oModel.getRowCount()
'),"5,6,101.75,5")

jtCheck("LogAnalyzer",runApp("LogAnalyzer",'
? len(aEntries)
oLevel.setSelectedIndex(3)
refresh()
? oModel.getRowCount()
oSearch.setText("number 5")
refresh()
? oModel.getRowCount()
? aEntries[1][1]
'),"60,12,2,12:00:00")

jtCheck("Minesweeper",runApp("Minesweeper",'
nSafe = find(aMine,0)
aButtons[nSafe].doClick(NULL)
? nOpened > 0
nMineAt = find(aMine,1)
oFlag.setSelected(true)
aButtons[nMineAt].doClick(NULL)
? aFlag[nMineAt]
oFlag.setSelected(false)
aButtons[nMineAt].doClick(NULL)
? oStatus.getText()
oFlag.setSelected(true)
aButtons[nMineAt].doClick(NULL)
oFlag.setSelected(false)
aButtons[nMineAt].doClick(NULL)
? oStatus.getText()
oNew.doClick(NULL)
? oStatus.getText()
'),"1,1,Mines: 10,Game over,Mines: 10")

jtCheck("ImageViewer",runApp("ImageViewer",'
? oImage.getRGB([0,0]) & 16777215
oInvert.doClick(NULL)
? oImage.getRGB([0,0]) & 16777215
oReset.doClick(NULL)
oFlip.doClick(NULL)
? oImage.getRGB([239,0]) & 16777215
oReset.doClick(NULL)
oHalf.doClick(NULL)
? oImage.getWidth(NULL)
oReset.doClick(NULL)
oGray.doClick(NULL)
nPixel = oImage.getRGB([0,0]) & 16777215
? floor(nPixel / 65536) = floor(nPixel / 256) % 256
'),"16711680,65535,16711680,120,1")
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
