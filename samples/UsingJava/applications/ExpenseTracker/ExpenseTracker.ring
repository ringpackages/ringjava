# An expense tracker: JavaDatabase keeps the rows, a JTable lists them and a JCanvas draws the total of each category.
load "java.ring"

using {
	"javax.swing.table"
}

jMaven("com.h2database:h2:2.2.224")
oDb = new JavaDatabase("jdbc:h2:mem:expenses",[
	["Expenses",[
		["Id","int",1],
		["Spent","string",0],
		["Category","string",0,[["index",1]]],
		["Amount","double",0],
		["Note","string",0]
	]]
])
aCategories = ["Food","Transport","Books","Fun"]
aSeed = [
	["2024-05-01","Food",12.5,"Lunch"],
	["2024-05-02","Transport",3,"Bus"],
	["2024-05-03","Books",45,"Ring book"],
	["2024-05-04","Food",8.75,"Coffee and cake"],
	["2024-05-05","Fun",20,"Cinema"]
]
for aItem in aSeed
	oDb.insert("Expenses",[["Spent",aItem[1]],["Category",aItem[2]],["Amount",aItem[3]],["Note",aItem[4]]])
next

oWin = jWindow("Expenses",640,520)
oDay = jField("2024-05-06",10,"")
oCategory = jCombo(aCategories,"")
oAmount = jField("",8,"onAdd")
oNote = jField("",14,"onAdd")
oAdd = jButton("Add","onAdd")
oDelete = jButton("Delete selected","onDelete")
oModel = (new DefaultTableModel).@New([jArray("java.lang.String",["Id","Date","Category","Amount","Note"]),0])
oTable = new JTable(oModel)
oCanvas = new JCanvas(600,170)
oTotal = jLabel(" ")

oWin.add([jBorder(
		jScroll(oTable),
		jPad(jRow([oDay,oCategory,oAmount,oNote,oAdd,oDelete],6),6),
		jColumn([oCanvas.component(),oTotal],4),
		NULL,
		NULL
	),"Center"])
refresh()
jShow(oWin)
jAutoClose()
jMainLoop()
oDb.close()

func refresh
	oModel.setRowCount(0)
	for aRow in oDb.query("Expenses",[["orderby",[["Id","asc"]]]])
		oModel.addRow(jArray("java.lang.Object",[jDbValue(aRow,"id"),jDbValue(aRow,"spent"),jDbValue(aRow,"category"),jDbValue(aRow,"amount"),jDbValue(aRow,"note")]))
	next
	nTotalAmount = oDb.sum("Expenses","Amount",[])
	oTotal.setText(" " + oDb.count("Expenses") + " expenses, total " + nTotalAmount)
	drawChart()

func drawChart
	oCanvas.clear("white")
	aTotals = []
	nMax = 1
	for cName in aCategories
		nSum = oDb.sum("Expenses","Amount",["Category","=",cName])
		if not isnumber(nSum)
			nSum = 0
		ok
		aTotals + nSum
		if nSum > nMax
			nMax = nSum
		ok
	next
	aColours = ["orange","blue","green","magenta"]
	for nAt = 1 to len(aCategories)
		nHeight = floor(aTotals[nAt] / nMax * 110)
		nX = 40 + (nAt - 1) * 140
		oCanvas.color(aColours[nAt])
		oCanvas.fillRect(nX,130 - nHeight,90,nHeight)
		oCanvas.color("black")
		oCanvas.text(aCategories[nAt] + " " + aTotals[nAt],nX,150)
	next
	oCanvas.update()

func onAdd aArgs
	cAmount = trim(oAmount.getText(NULL))
	if cAmount = "" or not isnumber(0 + cAmount)
		return
	ok
	oDb.insert("Expenses",[["Spent",oDay.getText(NULL)],["Category",oCategory.getSelectedItem()],["Amount",0 + cAmount],["Note",oNote.getText(NULL)]])
	oAmount.setText("")
	oNote.setText("")
	refresh()

func onDelete aArgs
	nRow = oTable.getSelectedRow()
	if nRow >= 0
		oDb.remove("Expenses",oModel.getValueAt(nRow,0))
		refresh()
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the expenses at the start",oModel.getRowCount(),5]
	oAmount.setText("12.5")
	oAdd.doClick(NULL)
	aChecks + ["Add",oModel.getRowCount(),6]
	aChecks + ["the total",oDb.sum("Expenses","Amount",[]),101.75]
	oTable.setRowSelectionInterval(0,0)
	oDelete.doClick(NULL)
	aChecks + ["Delete",oModel.getRowCount(),5]
	return aChecks
