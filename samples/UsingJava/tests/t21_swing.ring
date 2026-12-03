load "testlib.ring"
# The builders of Swing windows (swing.ring) without a display
jOptions(["-Djava.awt.headless=true"])

nClicks = 0
nChanges = 0
cChosen = ""
aPress = []
aMenuHits = []

# controls
oButton = jButton("Go","onClick")
oButton.doClick(NULL)
oButton.doClick(NULL)
jtCheck("button with a handler",nClicks,2)
jtCheck("button text",oButton.getText(),"Go")
jtCheck("a button without a handler",jButton("x","").getText(),"x")

oField = jField("abc",12,"")
jtCheck("field text",oField.getText(NULL),"abc")
jtCheck("field columns",oField.getColumns(),12)

oCheck = jCheck("On",true,"onChange")
jtCheck("check is selected",oCheck.isSelected(),true)
oCheck.doClick(NULL)
jtCheck("check handler",nChanges,1)
jtCheck("check is cleared",oCheck.isSelected(),false)

oCombo = jCombo(["red","green","blue"],"onChoose")
jtCheck("combo count",oCombo.getItemCount(),3)
oCombo.setSelectedIndex(2)
jtCheck("combo handler",cChosen,"blue")
jtCheck("combo value",oCombo.getSelectedItem(),"blue")

oList = jListBox(["a","b","c","d"])
jtCheck("list size",oList.getModel().getSize(),4)
oList.setSelectedIndex(1)
jtCheck("list selection",oList.getSelectedValue(),"b")

oSlider = jSlider(0,100,25,"")
jtCheck("slider value",oSlider.getValue(),25)
jtCheck("slider max",oSlider.getMaximum(),100)

oArea = jTextArea("one" + nl + "two",5,20)
jtCheck("text area lines",oArea.getLineCount(),2)

# layouts
oRow = jRow([jLabel("a"),jLabel("b"),jLabel("c")],4)
jtCheck("row has the controls",oRow.getComponentCount(),3)
oColumn = jColumn([jLabel("a"),jLabel("b"),jLabel("c")],5)
jtCheck("column has the controls and the gaps",oColumn.getComponentCount(),5)
oGrid = jGrid(2,2,[jLabel("1"),jLabel("2"),jLabel("3"),jLabel("4")],3)
jtCheck("grid",oGrid.getComponentCount(),4)
oForm = jForm([["Name",jField("",10,"")],["City",jField("",10,"")]],4)
jtCheck("form has a label and a control for each line",oForm.getComponentCount(),4)
oBorder = jBorder(jLabel("c"),jLabel("n"),NULL,0,jLabel("e"))
jtCheck("border uses the areas that are given",oBorder.getComponentCount(),3)
oPad = jPad(jLabel("p"),8)
jtCheck("pad has one control",oPad.getComponentCount(),1)
jtCheck("titled",jTitled(jLabel("t"),"Title").getComponentCount(),1)
jtCheck("scroll",jScroll(oList).getViewport().getView().getModel().getSize(),4)

# menus
oHostWin = new JRootPane
oMenuHost = jMenuBar(oHostWin,[
	["File",[
		["Open","onMenu","ctrl O"],
		"-",
		["Exit","onMenu"]
	]],
	["Help",[
		["About","onMenu"]
	]]
])
jtCheck("menu bar menus",oMenuHost.getMenuCount(),2)
jtCheck("menu items and the separator",oMenuHost.getMenu(0).getItemCount(),3)
oMenuHost.getMenu(0).getItem(0).doClick(NULL)
oMenuHost.getMenu(1).getItem(0).doClick(NULL)
jtCheck("menu handlers",aMenuHits,["Open","About"])

# colours
jtCheck("colour from a list",jvColor([10,20,30]).getRed(),10)
jtCheck("colour from a hex text",jvColor("#ff8000").getGreen(),128)
jtCheck("colour with alpha",jvColor([1,2,3,4]).getAlpha(),4)
jtCheck("colour name",jvColor("RED").getRed(),255)
jtRaises('jvColor("nothing")',"unknown colour")

# the canvas
oCanvas = new JCanvas(40,30)
jtCheck("canvas starts white",oCanvas.pixel(5,5),16777215)
oCanvas.color("red")
oCanvas.fillRect(10,10,10,10)
jtCheck("a red rectangle",oCanvas.pixel(12,12),16711680)
jtCheck("outside it",oCanvas.pixel(30,25),16777215)
oCanvas.clear([0,0,255])
jtCheck("clear with a colour",oCanvas.pixel(0,0),255)
jtCheck("clear keeps the drawing colour",oCanvas.pixel(12,12),255)
oCanvas.color("#00ff00")
oCanvas.line(0,0,39,0)
jtCheck("a line",oCanvas.pixel(20,0),65280)
oCanvas.fillOval(5,5,20,20)
jtCheck("an oval",oCanvas.pixel(15,15),65280)
jtCheck("size",[oCanvas.width(),oCanvas.height()],[40,30])
oCanvas.update()
cFile = jvTempFile("canvas.png")
oCanvas.save(cFile)
jtCheck("saved picture",jStatic("java.nio.file.Files","size",[jStatic("java.nio.file.Path","of",[cFile,[]])]) > 0,true)

# the mouse of the canvas: an event is sent to the control
oEvent = jNew("java.awt.event.MouseEvent",[oCanvas.component(),501,0,0,7,9,1,false])
oCanvas.onPress("onPress")
oCanvas.component().dispatchEvent(oEvent)
jtCheck("mouse position for the handler",aPress,[7,9])
oEvent2 = jNew("java.awt.event.MouseEvent",[oCanvas.component(),502,0,0,3,3,1,false])
oCanvas.component().dispatchEvent(oEvent2)
jtCheck("a release does not call the press handler",len(aPress),2)

jtSummary()

func onClick aArgs
	nClicks++

func onChange aArgs
	nChanges++

func onChoose aArgs
	cChosen = oCombo.getSelectedItem()

func onPress nX, nY
	aPress = [nX,nY]

func onMenu aArgs
	aMenuHits + aArgs[1].getActionCommand()

func jvTempFile cName
	return jStatic("java.lang.System","getProperty",["java.io.tmpdir"]) + "/" + cName
