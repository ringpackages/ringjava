# A form: text fields, a combo box, a check box, and message boxes
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"java.awt"
	"java.awt.event"
}

jGui()

oFrame = new JFrame("Registration")
oFrame.setDefaultCloseOperation(2)

oPanel = new JPanel
oPanel.setLayout((new GridLayout).@New([5,2,6,6]))      # rows, columns, gaps
oPanel.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[12,12,12,12]))

oName    = new JTextField
oEmail   = new JTextField
oCountry = new JComboBox
for cCountry in ["Egypt","France","Japan","Brazil"]
	oCountry.addItem(cCountry)
next
oNews    = new JCheckBox("Send me the news")

oPanel.add(new JLabel("Name"))
oPanel.add(oName)
oPanel.add(new JLabel("Email"))
oPanel.add(oEmail)
oPanel.add(new JLabel("Country"))
oPanel.add(oCountry)
oPanel.add(new JLabel(""))
oPanel.add(oNews)
oSave = new JButton("Save")
oSave.addActionListener(jCallback("onSave"))
oPanel.add(new JLabel(""))
oPanel.add(oSave)

oFrame.add(oPanel)
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

jAutoClose()
jMainLoop()

func onSave aArgs
	cName = oName.getText(NULL)
	if trim(cName) = ""
		jMessage("Please write the name","Registration")
		return
	ok
	cNews = "no"
	if oNews.isSelected()
		cNews = "yes"
	ok
	? "Saved: " + cName + ", " + oEmail.getText(NULL) + ", " + oCountry.getSelectedItem() + ", news: " + cNews
	jMessage("Saved " + cName,"Registration")
