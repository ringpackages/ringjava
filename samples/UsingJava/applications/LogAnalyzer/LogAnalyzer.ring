# A log analyzer: jQuery counts and filters the lines of a log file (a sample log is made at the start; "Open..." reads another one).
load "java.ring"

using {
	"javax.swing.table"
}

aLevels = ["INFO","WARN","ERROR"]
aSources = ["db","web","auth"]
cFile = jProperty("java.io.tmpdir") + "/ringjava_sample.log"
makeSampleLog(cFile)
aEntries = []

oWin = jWindow("Log analyzer",720,480)
oLevel = jCombo(["All levels","INFO","WARN","ERROR"],"onRefresh")
oSearch = jField("",16,"onRefresh")
oOpen = jButton("Open...","onOpen")
oModel = (new DefaultTableModel).@New([jArray("java.lang.String",["Time","Level","Source","Message"]),0])
oTable = new JTable(oModel)
oSummary = jLabel(" ")
oFile = jLabel(" ")

oWin.add([jBorder(
		jScroll(oTable),
		jPad(jRow([jLabel("Level"),oLevel,jLabel("Message contains"),oSearch,oOpen],6),6),
		jPad(jColumn([oSummary,oFile],4),6),
		NULL,
		NULL
	),"Center"])
loadFile(cFile)
jShow(oWin)
jAutoClose()
jMainLoop()

func makeSampleLog cName
	aLines = []
	for nAt = 0 to 59
		cLevel = aLevels[(nAt * 7) % 5 % 3 + 1]
		cSource = aSources[nAt % 3 + 1]
		cTime = "12:" + right("0" + floor(nAt / 2),2) + ":" + right("0" + (nAt % 2) * 30,2)
		aLines + ("2024-05-01 " + cTime + " " + cLevel + " [" + cSource + "] message number " + nAt)
	next
	write(cName,jQuery(aLines).join(nl))

# every line is "date time LEVEL [source] message": a list [time, level, source, message]
func loadFile cName
	aEntries = []
	for cLine in str2list(substr(read(cName),char(13),""))
		aParts = str2list(substr(cLine," ",nl))
		if len(aParts) >= 5 and left(aParts[4],1) = "["
			cMessage = ""
			for nAt = 5 to len(aParts)
				cMessage += aParts[nAt] + " "
			next
			aEntries + [aParts[2],aParts[3],substr(aParts[4],2,len(aParts[4]) - 2),trim(cMessage)]
		ok
	next
	oFile.setText(" " + cName)
	refresh()

func refresh
	oQuery = jQuery(aEntries)
	if oLevel.getSelectedIndex() > 0
		oQuery = oQuery.filter("x[2] = '" + oLevel.getSelectedItem() + "'")
	ok
	cText = trim(oSearch.getText())
	if cText != ""
		oQuery = oQuery.filter("substr(x[4],'" + quoted(cText) + "') > 0")
	ok
	aShown = oQuery.toList()
	oModel.setRowCount(0)
	for aEntry in aShown
		oModel.addRow(jArray("java.lang.Object",aEntry))
	next
	aCounts = jQuery(aEntries).groupBy("x[2]").map("x[1] + ' ' + len(x[2])").toList()
	oSummary.setText(" " + len(aShown) + " of " + len(aEntries) + " lines   (" + jQuery(aCounts).join(", ") + ")")

# a text inside the quotes of a query: a quote in it would end the text early and the query would be an error
func quoted cText
	return substr(cText,"'","' + char(39) + '")

func onRefresh aArgs
	refresh()

func onOpen aArgs
	cName = jOpenFile("Open a log file")
	if cName != ""
		loadFile(cName)
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the entries",len(aEntries),60]
	oLevel.setSelectedIndex(3)
	refresh()
	aChecks + ["one level",oModel.getRowCount(),12]
	oSearch.setText("number 5")
	refresh()
	aChecks + ["a search in a level",oModel.getRowCount(),2]
	aChecks + ["the first entry",aEntries[1][1],"12:00:00"]
	oSearch.setText("it's")
	refresh()
	aChecks + ["a quote in the search is not an error",oModel.getRowCount(),0]
	oSearch.setText("")
	return aChecks
