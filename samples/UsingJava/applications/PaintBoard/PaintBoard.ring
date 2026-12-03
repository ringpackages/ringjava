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
lDown = false		# true between a press and a release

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
	lDown = true
	nStartX = nX
	nStartY = nY
	nLastX = nX
	nLastY = nY

func onDrag nX, nY
	if not lDown		# a drag whose press was missed (for example the click that activated the window): start the stroke here
		onPress(nX,nY)
		return
	ok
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
	if not lDown
		return
	ok
	lDown = false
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
	aColourButtons[2].doClick()
	aChecks + ["a colour button",cColour,"red"]
	oClear.doClick()
	aChecks + ["Clear",oCanvas.pixel(10,20),16777215]
	# a drag without its press (the click that activates the window) draws nothing: no line from the old position
	oClear.doClick()
	oTool.setSelectedIndex(0)
	onRelease(0,0)
	onDrag(300,300)
	onDrag(310,300)
	aChecks + ["no stray line before the first press",oCanvas.pixel(150,150),16777215]
	aChecks + ["the stroke starts where the drag is",oCanvas.pixel(305,300),16711680]
	onRelease(310,300)
	onDrag(50,50)
	aChecks + ["no stroke after the release",oCanvas.pixel(180,180),16777215]
	return aChecks
