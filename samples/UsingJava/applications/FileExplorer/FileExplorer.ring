# File explorer: a tree of folders on the left, the files of the selected folder in a table on the right.
load "java.ring"

using {
	"javax.swing"
	"javax.swing.tree"
	"javax.swing.event"
	"javax.swing.table"
	"java.awt"
	"java.io"
	"java.util"
}

cStart = (new File).@New([currentdir() + "/../.."]).getCanonicalPath()
oPaths = new HashMap                      # the path of each node of the tree (the node shows only the name)
oRoot = new DefaultMutableTreeNode((new File).@New([cStart]).getName())
oPaths.@put(oRoot,cStart)
add_folders(oRoot,cStart)
oTree = new JTree(oRoot)
oModel = (new DefaultTableModel).@New([jArray("java.lang.String",["Name","Size","Kind"]),0])
oTable = new JTable(oModel)
oStatus = new JLabel(" ")

oSplit = (new JSplitPane).@New([1,new JScrollPane(oTree),new JScrollPane(oTable)])
oSplit.setDividerLocation(220)
oFrame = new JFrame("File explorer")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oSplit,"Center"])
oFrame.add([oStatus,"South"])
oFrame.setSize([720,420])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oTree.addTreeSelectionListener("onSelect")
oTree.addTreeWillExpandListener("onExpand")
oTree.expandRow(0)
oTree.setSelectionRow(0)
jAutoClose()
jMainLoop()

func add_folders oNode,cPath
	oDir = new File(cPath)
	aFiles = jToList(oDir.listFiles(NULL))
	if isnull(aFiles) or len(aFiles) = 0
		return
	ok
	for oFile in aFiles
		if oFile.isDirectory() and not oFile.isHidden()
			oChild = new DefaultMutableTreeNode(oFile.getName())
			oPaths.@put(oChild,oFile.getAbsolutePath())
			oChild.add(new DefaultMutableTreeNode("..."))      # placeholder so that the node can expand
			oNode.add(oChild)
		ok
	next

func onExpand aArgs
	if cJavaMethod != "treeWillExpand"
		return
	ok
	oNode = aArgs[1].getPath().getLastPathComponent()
	if oNode.getChildCount() = 1 and oNode.getFirstChild().toString() = "..."
		oNode.removeAllChildren()
		add_folders(oNode,oPaths.@get(oNode))
		oTree.getModel().nodeStructureChanged(oNode)
	ok

func onSelect aArgs
	oNode = oTree.getLastSelectedPathComponent()
	if isnull(oNode)
		return
	ok
	oDir = (new File).@New([oPaths.@get(oNode)])
	oModel.setRowCount(0)
	aFiles = jToList(oDir.listFiles(NULL))
	nCount = 0
	if not isnull(aFiles)
		for oFile in aFiles
			if oFile.isDirectory()
				cKind = "Folder"
				cSize = ""
			else
				cKind = "File"
				cSize = "" + oFile.length() + " bytes"
			ok
			oModel.addRow(jArray("java.lang.Object",[oFile.getName(),cSize,cKind]))
			nCount++
		next
	ok
	oStatus.setText(" " + oDir.getAbsolutePath() + " - " + nCount + " items")

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the start folder is listed",oModel.getRowCount() > 0,1]
	aChecks + ["the status names the items",substr(oStatus.getText()," items") > 0,1]
	aChecks + ["the root of the tree",oTree.getRowCount() > 0,1]
	return aChecks
