# A text editor: a menu bar, a text area, and the file chooser. File > Open / Save use Java's file dialogs.
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"java.awt"
	"java.io"
	"java.nio.file"
}

jGui()

cFile = ""

oFrame = new JFrame("Editor")
oFrame.setDefaultCloseOperation(2)
oArea = new JTextArea
oArea.setFont((new Font).@New(["Monospaced",0,14]))
oFrame.add([new JScrollPane(oArea),"Center"])
oStatus = new JLabel(" Ready")
oFrame.add([oStatus,"South"])

oBar = new JMenuBar
oFileMenu = new JMenu("File")
addItem(oFileMenu,"New","onNew")
addItem(oFileMenu,"Open...","onOpen")
addItem(oFileMenu,"Save","onSave")
oFileMenu.addSeparator()
addItem(oFileMenu,"Exit","onExit")
oBar.add(oFileMenu)
oEditMenu = new JMenu("Edit")
addItem(oEditMenu,"Count words","onCount")
oBar.add(oEditMenu)
oFrame.setJMenuBar(oBar)

oFrame.setSize([560,380])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oArea.setText("Write here, then File > Save.")

jAutoClose()
jMainLoop()

func addItem oMenu, cText, cFunction
	oItem = new JMenuItem(cText)
	oItem.addActionListener(jCallback(cFunction))
	oMenu.add(oItem)

func onNew aArgs
	oArea.setText("")
	cFile = ""
	oFrame.setTitle("Editor")

func onOpen aArgs
	oChooser = new JFileChooser
	if oChooser.showOpenDialog(oFrame) = 0
		cFile = oChooser.getSelectedFile().getPath()
		oArea.setText(jStatic("java.nio.file.Files","readString",[jStatic("java.nio.file.Path","of",[cFile])]))
		oFrame.setTitle("Editor - " + cFile)
	ok

func onSave aArgs
	if cFile = ""
		oChooser = new JFileChooser
		if oChooser.showSaveDialog(oFrame) != 0
			return
		ok
		cFile = oChooser.getSelectedFile().getPath()
	ok
	write(cFile,oArea.getText(NULL))
	oStatus.setText(" Saved " + cFile)
	oFrame.setTitle("Editor - " + cFile)

func onCount aArgs
	nWords = len(str2list(substr(trim(substr(oArea.getText(NULL)," ",nl)),"  ",nl))) 
	jMessage("Words: " + nWords,"Count")

func onExit aArgs
	oFrame.dispose()
