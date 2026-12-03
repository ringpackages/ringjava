# Notepad: a menu, a text area, and the open/save dialogs (JFileChooser) with Java file I/O.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.event"
	"java.io"
	"java.nio.file"
	"java.nio.charset"
}

Files = new Files
StandardCharsets = new StandardCharsets

cFile = ""
lChanged = false

oFrame = new JFrame("Notepad - untitled")
oFrame.setDefaultCloseOperation(2)
oText = new JTextArea
oText.setFont((new Font).@New(["Monospaced",0,14]))
oStatus = new JLabel(" Ready")

oMenuBar = new JMenuBar
oFile = new JMenu("File")
for aItem in [["New","onNew"],["Open...","onOpen"],["Save","onSave"],["Save as...","onSaveAs"],["Exit","onExit"]]
	oItem = new JMenuItem(aItem[1])
	oItem.addActionListener(aItem[2])
	oFile.add(oItem)
next
oMenuBar.add(oFile)
oFrame.setJMenuBar(oMenuBar)
oFrame.add([new JScrollPane(oText),"Center"])
oFrame.add([oStatus,"South"])
oFrame.setSize([520,380])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oText.getDocument().addDocumentListener("onEdit")

jAutoClose()
jMainLoop()

func onEdit aArgs
	lChanged = true
	oStatus.setText(" " + len(oText.getText()) + " characters, " + oText.getLineCount() + " lines")

func title
	cName = "untitled"
	if cFile != ""
		cName = (new File).@New([cFile]).getName()
	ok
	oFrame.setTitle("Notepad - " + cName)

# true when nothing would be lost: no changes, or the user agrees to drop them
func discardOk
	return (not lChanged) or jConfirm("Discard the changes?","Notepad")

func onNew aArgs
	if not discardOk()
		return
	ok
	oText.setText("")
	cFile = ""
	lChanged = false
	title()

func onOpen aArgs
	if not discardOk()
		return
	ok
	oChooser = new JFileChooser
	if oChooser.showOpenDialog(oFrame) = 0
		openFile(oChooser.getSelectedFile().getAbsolutePath())
	ok

func openFile cPath
	cFile = cPath
	oPath = (new File).@New([cFile]).toPath()
	oText.setText((new String).@New([Files.readAllBytes(oPath),StandardCharsets.UTF_8]).toString())
	lChanged = false
	title()

func onSave aArgs
	if cFile = ""
		return onSaveAs(aArgs)
	ok
	saveFile()

func saveFile
	oPath = (new File).@New([cFile]).toPath()
	Files.write([oPath,(new String(oText.getText())).@getBytes(StandardCharsets.UTF_8),jArray("java.nio.file.OpenOption",[])])
	lChanged = false
	oStatus.setText(" Saved " + cFile)

func onSaveAs aArgs
	oChooser = new JFileChooser
	if oChooser.showSaveDialog(oFrame) = 0
		cFile = oChooser.getSelectedFile().getAbsolutePath()
		title()
		saveFile()
	ok

func onExit aArgs
	if not discardOk()
		return
	ok
	oFrame.dispose()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	cFile = currentdir() + "/_note.txt"
	oText.setText("hello")
	saveFile()
	oText.setText("")
	openFile(cFile)
	aChecks + ["save and open a file",oText.getText(),"hello"]
	remove(cFile)
	return aChecks
