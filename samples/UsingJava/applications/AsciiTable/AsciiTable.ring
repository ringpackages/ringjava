# ASCII table in a JTable with a filter that works while you type.
load "java.ring"

using {
	"javax.swing"
	"javax.swing.table"
	"java.awt"
}

aNames = ["NUL","SOH","STX","ETX","EOT","ENQ","ACK","BEL","BS","TAB","LF","VT","FF","CR","SO","SI","DLE","DC1","DC2","DC3","DC4","NAK","SYN","ETB","CAN","EM","SUB","ESC","FS","GS","RS","US"]

oFrame = new JFrame("ASCII table")
oFrame.setDefaultCloseOperation(2)
oFilter = new JTextField("")
oFilter.getDocument().addDocumentListener("onFilter")
oCount = new JLabel(" ")
oTop = new JPanel(new BorderLayout)
oTop.add([new JLabel(" Filter: "),"West"])
oTop.add([oFilter,"Center"])
oTop.add([oCount,"East"])
oModel = (new DefaultTableModel).@New([jArray("java.lang.String",["Dec","Hex","Binary","Char"]),0])
oTable = new JTable(oModel)
oFrame.add([oTop,"North"])
oFrame.add([new JScrollPane(oTable),"Center"])
oFrame.setSize([460,560])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
fillTable()
jAutoClose()
jMainLoop()

func charName nCode
	if nCode < 32
		return aNames[nCode + 1]
	but nCode = 32
		return "SPACE"
	but nCode = 127
		return "DEL"
	ok
	return char(nCode)

func binary nCode
	cBits = ""
	for nBit = 7 to 0 step -1
		if floor(nCode / pow(2,nBit)) % 2 = 1
			cBits += "1"
		else
			cBits += "0"
		ok
	next
	return cBits

func onFilter aArgs
	fillTable()

func fillTable
	cFilter = lower(oFilter.getText(NULL))
	oModel.setRowCount(0)
	nShown = 0
	for nCode = 0 to 127
		cName = charName(nCode)
		cHex = upper(hex(nCode))
		if len(cHex) = 1
			cHex = "0" + cHex
		ok
		cRow = "" + nCode + " " + lower(cHex) + " " + lower(cName)
		if cFilter = "" or substr(cRow,cFilter)
			oModel.addRow(jArray("java.lang.Object",["" + nCode,cHex,binary(nCode),cName]))
			nShown++
		ok
	next
	oCount.setText(string(nShown) + " characters ")

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["all the characters",oModel.getRowCount(),128]
	aChecks + ["the binary text",binary(65),"01000001"]
	aChecks + ["a control character",charName(10),"LF"]
	aChecks + ["the space",charName(32),"SPACE"]
	oFilter.setText("esc")
	aChecks + ["a filter",oModel.getRowCount(),1]
	aChecks + ["the filtered row",oModel.getValueAt(0,0),"27"]
	oFilter.setText("4a")
	aChecks + ["a filter on a hex number",oModel.getValueAt(0,3),"J"]
	oFilter.setText("")
	aChecks + ["no filter again",oModel.getRowCount(),128]
	aChecks + ["the count label",trim(oCount.getText()),"128 characters"]
	return aChecks
