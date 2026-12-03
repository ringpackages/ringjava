# A tree (JTree): the folders of a path, loaded when a node is expanded
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"javax.swing.tree"
	"javax.swing.event"
	"java.awt"
}

jGui()

oRoot = new DefaultMutableTreeNode("Languages")
for aLanguage in [["Ring",["Ring 1.29","RingDotNet","RingJava"]],["Java",["JDK 25","Swing","JDBC"]],["C",["clang","gcc"]]]
	oNode = new DefaultMutableTreeNode(aLanguage[1])
	for cChild in aLanguage[2]
		oNode.add(new DefaultMutableTreeNode(cChild))
	next
	oRoot.add(oNode)
next

oTree = new JTree(oRoot)
oTree.addTreeSelectionListener(jCallback("onSelect"))
for nRow = 0 to 2
	oTree.expandRow(nRow)
next

oFrame = new JFrame("Tree")
oFrame.setDefaultCloseOperation(2)
oFrame.add([new JScrollPane(oTree),"Center"])
oInfo = new JLabel(" Select a node")
oFrame.add([oInfo,"South"])
oFrame.setSize([300,320])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

jAutoClose()
jMainLoop()

func onSelect aArgs
	oNode = oTree.getLastSelectedPathComponent()
	if not isnull(oNode)
		oInfo.setText(" " + oNode.toString() + " (" + oNode.getChildCount() + " children)")
	ok
