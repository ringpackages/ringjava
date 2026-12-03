# A table (JTable) with a model made from Ring data, and a button that sorts by a column
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"javax.swing.table"
	"java.awt"
}

jGui()

aPeople = [
	["Mahmoud","Egypt",45],
	["Sakura","Japan",31],
	["Luc","France",52],
	["Ana","Brazil",27]
]

oModel = (new DefaultTableModel).@New([ jArray("java.lang.String",["Name","Country","Age"]) , 0 ])
for aRow in aPeople
	oModel.addRow(jArray("java.lang.Object",aRow))
next

oTable = new JTable(oModel)
oTable.setAutoCreateRowSorter(true)                      # click a column header to sort

oFrame = new JFrame("People")
oFrame.setDefaultCloseOperation(2)
oFrame.add([new JScrollPane(oTable),"Center"])
oStatus = new JLabel("Select a row")
oFrame.add([oStatus,"South"])
oTable.getSelectionModel().addListSelectionListener(jCallback("onSelect"))
oFrame.setSize([420,220])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

jAutoClose()
jMainLoop()

func onSelect aArgs
	nRow = oTable.getSelectedRow()
	if nRow >= 0
		oStatus.setText("Selected: " + oTable.getValueAt(nRow,0) + " (" + oTable.getValueAt(nRow,2) + ")")
	ok
