# A to-do list: a JList with a model, add/remove buttons, and Enter in the text field
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"java.awt"
}

jGui()

oFrame = new JFrame("To-do")
oFrame.setDefaultCloseOperation(2)
oFrame.setSize([360,320])
oFrame.setLocationRelativeTo(NULL)

oModel = new DefaultListModel
oList  = new JList(oModel)
oField = new JTextField
oAdd   = new JButton("Add")
oDel   = new JButton("Remove selected")
oCount = new JLabel("0 items")

oField.addActionListener(jCallback("onAdd"))             # Enter
oAdd.addActionListener(jCallback("onAdd"))
oDel.addActionListener(jCallback("onRemove"))

oTop = new JPanel
oTop.setLayout(new BorderLayout)
oTop.add([oField,"Center"])
oTop.add([oAdd,"East"])

oBottom = new JPanel
oBottom.setLayout(new BorderLayout)
oBottom.add([oDel,"West"])
oBottom.add([oCount,"East"])

oFrame.add([oTop,"North"])
oFrame.add([new JScrollPane(oList),"Center"])
oFrame.add([oBottom,"South"])
oFrame.setVisible(true)

# a few items at the start
for cItem in ["Learn Ring","Call Java from Ring","Make a window"]
	oModel.addElement(cItem)
next
refresh()

jAutoClose()
jMainLoop()

func onAdd aArgs
	cText = trim(oField.getText(NULL))
	if cText != ""
		oModel.addElement(cText)
		oField.setText("")
		refresh()
	ok

func onRemove aArgs
	nAt = oList.getSelectedIndex()
	if nAt >= 0
		oModel.remove(nAt)
		refresh()
	ok

func refresh
	oCount.setText(string(oModel.getSize()) + " items")
