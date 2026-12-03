# Address book: a JTable showing the rows of an H2 database; add and delete contacts, search while typing.
load "java.ring"

using {
	"javax.swing"
	"javax.swing.table"
	"javax.swing.event"
	"java.awt"
}

jMaven("com.h2database:h2:2.2.224")
oDb = jSqlConnect("jdbc:h2:mem:addressbook")
jSqlScript(oDb,"
	create table contact (id int auto_increment primary key, name varchar(60), phone varchar(30), city varchar(40));
	insert into contact (name, phone, city) values ('Mahmoud', '0100-111', 'Cairo');
	insert into contact (name, phone, city) values ('Sara', '0111-222', 'Alexandria');
	insert into contact (name, phone, city) values ('Omar', '0122-333', 'Giza');
	insert into contact (name, phone, city) values ('Layla', '0155-444', 'Cairo');
")

oModel = (new DefaultTableModel).@New([jArray("java.lang.String",["ID","Name","Phone","City"]),0])
oTable = new JTable(oModel)
oTable.setAutoCreateRowSorter(true)

oSearch = new JTextField
oName = new JTextField
oPhone = new JTextField
oCity = new JTextField
oAdd = new JButton("Add")
oDelete = new JButton("Delete selected")
oStatus = new JLabel(" ")

oTop = new JPanel(new BorderLayout)
oTop.add([new JLabel(" Search: "),"West"])
oTop.add([oSearch,"Center"])
oForm = new JPanel((new GridLayout).@New([1,0,4,4]))
for oItem in [oName,oPhone,oCity,oAdd,oDelete]
	oForm.add(oItem)
next
oSouth = new JPanel(new BorderLayout)
oSouth.add([oForm,"North"])
oSouth.add([oStatus,"South"])

oFrame = new JFrame("Address book")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oTop,"North"])
oFrame.add([new JScrollPane(oTable),"Center"])
oFrame.add([oSouth,"South"])
oFrame.setSize([620,380])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oSearch.getDocument().addDocumentListener("onSearch")
oAdd.addActionListener("onAdd")
oDelete.addActionListener("onDelete")
load_rows("")
jAutoClose()
jMainLoop()
oDb.close()

func load_rows cFilter
	oModel.setRowCount(0)
	cLike = "%" + lower(cFilter) + "%"
	aRows = jSqlQuery(oDb,"select id, name, phone, city from contact where lower(name) like ? or lower(city) like ? order by name",[cLike,cLike])
	for aRow in aRows
		oModel.addRow(jArray("java.lang.Object",[aRow[:id],aRow[:name],aRow[:phone],aRow[:city]]))
	next
	oStatus.setText(" " + len(aRows) + " contacts")

func onSearch aArgs
	load_rows(oSearch.getText(NULL))

func onAdd aArgs
	cName = oName.getText(NULL)
	if trim(cName) = ""
		oStatus.setText(" The name is required")
		return
	ok
	jSqlExec(oDb,"insert into contact (name, phone, city) values (?, ?, ?)",[cName,oPhone.getText(NULL),oCity.getText(NULL)])
	oName.setText("")
	oPhone.setText("")
	oCity.setText("")
	load_rows(oSearch.getText(NULL))

func onDelete aArgs
	nRow = oTable.getSelectedRow()
	if nRow < 0
		oStatus.setText(" Select a contact first")
		return
	ok
	nId = oModel.getValueAt(oTable.convertRowIndexToModel(nRow),0)
	jSqlExec(oDb,"delete from contact where id = ?",[nId])
	load_rows(oSearch.getText(NULL))

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the contacts at the start",oModel.getRowCount(),4]
	oSearch.setText("cairo")
	aChecks + ["the search keeps the contacts of Cairo",oModel.getRowCount(),2]
	oSearch.setText("")
	oName.setText("Zed")
	oCity.setText("Luxor")
	oAdd.doClick(NULL)
	aChecks + ["Add makes a row",oModel.getRowCount(),5]
	oTable.setRowSelectionInterval(0,0)
	oDelete.doClick(NULL)
	aChecks + ["Delete removes the selected row",oModel.getRowCount(),4]
	return aChecks
