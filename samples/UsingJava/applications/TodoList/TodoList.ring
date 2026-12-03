# A to-do list kept in a database: JavaDatabase for the rows, the window builders for the screen.
load "java.ring"

jMaven("com.h2database:h2:2.2.224")
oDb = new JavaDatabase("jdbc:h2:mem:todo",[
	["Tasks",[
		["Id","int",1],
		["Title","string",0,[["required",1]]],
		["Done","int",0,[["default",0]]]
	]]
])
oDb.insert("Tasks",[["Title","Write the tutorial"]])
oDb.insert("Tasks",[["Title","Try the web server"],["Done",1]])
oDb.insert("Tasks",[["Title","Publish the package"]])

aIds = []
oWin = jWindow("To-do",440,380)
oTitle = jField("",20,"onAdd")
oAdd = jButton("Add","onAdd")
oFilter = jCombo(["All","Open","Done"],"onRefresh")
oList = jListBox([])
oToggle = jButton("Done / open","onToggle")
oDelete = jButton("Delete","onDelete")
oStatus = jLabel(" ")

oWin.add([jBorder(
		jScroll(oList),
		jPad(jBorder(oTitle,NULL,NULL,jLabel("New task  "),jRow([oAdd,oFilter],6)),8),
		jPad(jBorder(oStatus,NULL,NULL,NULL,jRow([oToggle,oDelete],6)),8),
		NULL,
		NULL
	),"Center"])
refresh()
jShow(oWin)
jAutoClose()
jMainLoop()
oDb.close()

func refresh
	oModel = oList.getModel()
	oModel.clear()
	aIds = []
	aCondition = []
	if oFilter.getSelectedIndex() = 1
		aCondition = ["Done","=",0]
	but oFilter.getSelectedIndex() = 2
		aCondition = ["Done","=",1]
	ok
	for aRow in oDb.query("Tasks",[["where",aCondition],["orderby",[["Id","asc"]]]])
		cMark = "[ ] "
		if jDbValue(aRow,"done") = 1
			cMark = "[x] "
		ok
		oModel.addElement(cMark + jDbValue(aRow,"title"))
		aIds + jDbValue(aRow,"id")
	next
	nOpen = oDb.countWhere("Tasks",["Done","=",0])
	oStatus.setText(" " + nOpen + " open of " + oDb.count("Tasks"))

func onRefresh aArgs
	refresh()

func onAdd aArgs
	cTitle = trim(oTitle.getText(NULL))
	if cTitle != ""
		oDb.insert("Tasks",[["Title",cTitle]])
		oTitle.setText("")
		refresh()
	ok

func selectedId
	nAt = oList.getSelectedIndex()
	if nAt < 0
		return 0
	ok
	return aIds[nAt + 1]

func onToggle aArgs
	nId = selectedId()
	if nId > 0
		nDone = jDbValue(oDb.byKey("Tasks",nId),"done")
		oDb.update("Tasks",nId,[["Done",1 - nDone]])
		refresh()
	ok

func onDelete aArgs
	nId = selectedId()
	if nId > 0
		oDb.remove("Tasks",nId)
		refresh()
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the tasks at the start",len(aIds),3]
	oTitle.setText("Water the plants")
	oAdd.doClick(NULL)
	aChecks + ["Add",len(aIds),4]
	oList.setSelectedIndex(0)
	oToggle.doClick(NULL)
	oFilter.setSelectedIndex(1)
	aChecks + ["the filter of the open tasks",len(aIds),2]
	oFilter.setSelectedIndex(0)
	oList.setSelectedIndex(0)
	oDelete.doClick(NULL)
	aChecks + ["Delete",len(aIds),3]
	return aChecks
