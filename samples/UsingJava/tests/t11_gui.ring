load "testlib.ring"
# Swing without a display: the events run on the event thread and the Ring program runs them (java.awt.headless)
jOptions(["-Djava.awt.headless=true"])
using {
	"javax.swing"
	"java.awt"
	"java.awt.event"
	"java.lang"
}

nClicks = 0
cText = ""
aEvents = []

# an object that Java returns as a hidden class (the Graphics2D of an image) has the methods of its public super class
oImg = (new BufferedImage).@New([4,4,1])
oG = oImg.createGraphics()
oG.setColor(jColor(255,0,0))
oG.fillRect(0,0,4,4)
jtCheck("hidden class, public super class",oImg.getRGB([1,1]) != 0,true)
oG.dispose()

# using { "javax.swing" } has already called jGui()
jtCheck("using calls jGui",nJavaGuiKind,1)

# a listener that is a Ring function: doClick() runs on the event thread and the listener runs on the Ring thread
oButton = new JButton("Go")
oButton.addActionListener("onClick")
oButton.doClick(NULL)
jtCheck("button click",nClicks,1)
oButton.doClick(NULL)
jtCheck("second click",nClicks,2)
jtCheck("action command",cText,"Go")

# a call from inside an event: the Ring thread runs it while the event thread waits
oLabel = new JLabel("start")
oButton2 = new JButton("Change")
oButton2.addActionListener("onChange")
oButton2.doClick(NULL)
jtCheck("call inside the event",oLabel.getText(),"changed by the event")

# text components and their events
oField = new JTextField("abc")
jtCheck("text field",oField.getText(NULL),"abc")
oField.setText("new text")
jtCheck("set text",oField.getText(NULL),"new text")
oField.getDocument().addDocumentListener("onDocument")
oField.setText("again")
jtCheck("document events",len(aEvents) > 0,1)

# models and tables
oModel = new DefaultListModel
oModel.addElement("one")
oModel.addElement("two")
jtCheck("list model",oModel.getSize(),2)
oList = new JList(oModel)
oList.setSelectedIndex(1)
jtCheck("selected value",oList.getSelectedValue(),"two")

oTable = (new JTable).@New([3,2])
oTable.setValueAt("x",1,1)
jtCheck("table value",oTable.getValueAt(1,1),"x")
jtCheck("table size",oTable.getRowCount(),3)

# invokeLater and the timer run Ring functions on the event thread
nLater = 0
jInvokeLater("later")
jSleep(300)
jtCheck("invokeLater",nLater,1)

nTicks = 0
oTimer = jTimer(20,"tick")
oTimer.start()
jWaitUntil("ticked",3000)
oTimer.stop()
jtCheck("timer",nTicks >= 3,1)

# the layout and the properties of components
oPanel = new JPanel
oPanel.setLayout(new BorderLayout)
oPanel.add([oButton,"Center"])
jtCheck("panel children",oPanel.getComponentCount(),1)
oButton.setPreferredSize((new Dimension).@New([120,30]))
jtCheck("preferred width",oButton.getPreferredSize().getWidth(),120)
oColor = jColor(255,128,0)
jtCheck("color",oColor.getGreen(),128)

# the usual mode again
jGuiMode(false)
jtCheck("usual mode",Math.max(3,9),9)
jtSummary()

func onClick aArgs
	nClicks++
	cText = aArgs[1].getActionCommand()

func onChange aArgs
	oLabel.setText("changed by the event")

func onDocument aArgs
	aEvents + cJavaMethod

func later aArgs
	nLater++

func tick aArgs
	nTicks++

func ticked
	return nTicks >= 3
