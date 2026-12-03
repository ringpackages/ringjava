# A paint program on JCanvas: a pen, lines, rectangles and ovals, colours, a brush size, an eraser, clear and save as a PNG file.
load "java.ring"

oWin = jWindow("Paint board",640,520)
oCanvas = new JCanvas(600,400)
oCanvas.lineWidth(3)
oCanvas.update()
cColour = "black"
nStartX = 0
nStartY = 0
nLastX = 0
nLastY = 0

oTool = jCombo(["Pen","Line","Rectangle","Oval","Eraser"],"")
oSize = jSlider(1,20,3,"onSize")
oClear = jButton("Clear","onClear")
oSave = jButton("Save...","onSave")
oStatus = jLabel(" ")

aBar = [jLabel("Tool"),oTool,jLabel("Size"),oSize]
aColourButtons = []
for cName in ["black","red","green","blue","orange"]
	oButton = jButton(cName,"onColour")
	aColourButtons + oButton
	aBar + oButton
next
aBar + oClear
aBar + oSave
oWin.add([jBorder(jScroll(oCanvas.component()),jPad(jRow(aBar,6),4),jPad(oStatus,4),NULL,NULL),"Center"])

oCanvas.onPress("onPress")
oCanvas.onDrag("onDrag")
oCanvas.onRelease("onRelease")
jShow(oWin)
jAutoClose()
jMainLoop()

func onColour aArgs
	cColour = aArgs[1].getActionCommand()

func onSize aArgs
	oCanvas.lineWidth(oSize.getValue())

func onClear aArgs
	oCanvas.clear("white")
	oCanvas.update()
	oStatus.setText("cleared")

func onSave aArgs
	cFile = jSaveFile("Save the picture")
	if cFile != ""
		oCanvas.save(cFile)
		oStatus.setText("saved " + cFile)
	ok

func onPress nX, nY
	nStartX = nX
	nStartY = nY
	nLastX = nX
	nLastY = nY

func onDrag nX, nY
	cTool = oTool.getSelectedItem()
	if cTool = "Pen"
		oCanvas.color(cColour)
		oCanvas.line(nLastX,nLastY,nX,nY)
		oCanvas.update()
	but cTool = "Eraser"
		oCanvas.color("white")
		oCanvas.line(nLastX,nLastY,nX,nY)
		oCanvas.update()
	ok
	nLastX = nX
	nLastY = nY
	oStatus.setText(" " + nX + ", " + nY)

func onRelease nX, nY
	cTool = oTool.getSelectedItem()
	nLeft = smaller(nStartX,nX)
	nTop = smaller(nStartY,nY)
	nWidth = fabs(nX - nStartX)
	nHeight = fabs(nY - nStartY)
	oCanvas.color(cColour)
	if cTool = "Line"
		oCanvas.line(nStartX,nStartY,nX,nY)
	but cTool = "Rectangle"
		oCanvas.rect(nLeft,nTop,nWidth,nHeight)
	but cTool = "Oval"
		oCanvas.oval(nLeft,nTop,nWidth,nHeight)
	ok
	oCanvas.update()

func smaller a, b
	if a < b
		return a
	ok
	return b

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oTool.setSelectedIndex(2)
	onPress(10,10)
	onRelease(60,40)
	aChecks + ["the rectangle outline",oCanvas.pixel(10,20),0]
	aChecks + ["the inside is empty",oCanvas.pixel(30,30),16777215]
	aColourButtons[2].doClick(NULL)
	aChecks + ["a colour button",cColour,"red"]
	oClear.doClick(NULL)
	aChecks + ["Clear",oCanvas.pixel(10,20),16777215]
	return aChecks
