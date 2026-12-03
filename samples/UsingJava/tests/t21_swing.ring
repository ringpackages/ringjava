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
oButton.doClick()
oButton.doClick()
jtCheck("button with a handler",nClicks,2)
jtCheck("button text",oButton.getText(),"Go")
jtCheck("a button without a handler",jButton("x","").getText(),"x")

oField = jField("abc",12,"")
jtCheck("field text",oField.getText(),"abc")
jtCheck("field columns",oField.getColumns(),12)

oCheck = jCheck("On",true,"onChange")
jtCheck("check is selected",oCheck.isSelected(),true)
oCheck.doClick()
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
oMenuHost.getMenu(0).getItem(0).doClick()
oMenuHost.getMenu(1).getItem(0).doClick()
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

# a picture file: loaded, then drawn scaled
oSource = new JCanvas(2,2)
oSource.clear("#ff0000")
oSource.save("t21_picture.png")
oPicture = oCanvas.loadImage("t21_picture.png")
oCanvas.clear("white")
oCanvas.drawImage(oPicture,10,10,8,8)
jtCheck("drawImage draws the picture scaled",oCanvas.pixel(17,17),16711680)
jtCheck("drawImage stays inside the rectangle",oCanvas.pixel(19,19),16777215)
remove("t21_picture.png")

# pixels in bulk: a text of 3 bytes for each pixel (bytes above 127 too), one call
oPix = new JCanvas(4,2)
cRgb = char(255) + char(0) + char(128) + char(1) + char(2) + char(3) + char(200) + char(201) + char(202) + char(0) + char(0) + char(0)
oPix.setPixels(0,0,4,1,cRgb)
jtCheck("setPixels, first pixel",oPix.pixel(0,0),16711808)
jtCheck("setPixels, second pixel",oPix.pixel(1,0),66051)
jtCheck("setPixels, high bytes",oPix.pixel(2,0),13158858)
jtCheck("setPixels, black",oPix.pixel(3,0),0)
jtCheck("setPixels leaves the other rows",oPix.pixel(0,1),16777215)
jtCheck("getPixels gives the same bytes",oPix.getPixels(0,0,4,1) = cRgb,1)
oPix.setPixel(0,1,10,20,30)
jtCheck("setPixel",oPix.pixel(0,1),660510)
jtCheck("getPixels of a rectangle",len(oPix.getPixels(0,0,4,2)),24)
jtRaises("oPix.setPixels(0,0,4,2,cRgb)","needed")
oBig = new JCanvas(320,240)
cBig = ""
for n = 1 to 320 * 240
	cBig += char(n % 256) + char(128) + char(255)
next
nStart = java_now()
oBig.setPixels(0,0,320,240,cBig)
jtCheck("76800 pixels in one call take less than half a second",java_now() - nStart < 500,1)
jtCheck("the last pixel",oBig.pixel(319,239),(76800 % 256) * 65536 + 128 * 256 + 255)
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


# save: a dot in a folder name is not an extension, and a format that has no writer is an error
oSave = new JCanvas(10,10)
cDotted = currentdir() + "/_dots.dir"
jNew("java.io.File",[cDotted]).mkdirs()
oSave.save(cDotted + "/noextension")
jtCheck("a dot in the folder: saved as png",fexists(cDotted + "/noextension"),1)
oSave.save(cDotted + "/picture.PNG")
jtCheck("the format is not case sensitive",fexists(cDotted + "/picture.PNG"),1)
remove(cDotted + "/noextension")
remove(cDotted + "/picture.PNG")
jNew("java.io.File",[cDotted]).delete()
jtRaises('oSave.save("_x.nothing")',"can not be saved")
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
