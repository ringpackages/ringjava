# A small paint program with JCanvas: drag the mouse to draw, the buttons change the colour
load "java.ring"

oWin = jWindow("Paint",520,420)
oCanvas = new JCanvas(500,340)
oCanvas.lineWidth(4)
oCanvas.text("Drag the mouse here",20,30)
oCanvas.update()
nLastX = -1
nLastY = -1

aColours = ["black","red","green","blue","orange"]
aButtons = []
for cColour in aColours
	aButtons + jButton(cColour,"onColour")
next
aButtons + jButton("Clear","onClear")

oWin.add([jBorder(jScroll(oCanvas.component()),jPad(jRow(aButtons,6),6),NULL,NULL,NULL),"Center"])

oCanvas.onPress("onPress")
oCanvas.onDrag("onDrag")
oCanvas.onRelease("onRelease")
jShow(oWin)
jAutoClose()
jMainLoop()

func onColour aArgs
	oCanvas.color(aArgs[1].getActionCommand())

func onClear aArgs
	oCanvas.clear("white")
	oCanvas.update()

func onPress nX, nY
	nLastX = nX
	nLastY = nY
	oCanvas.fillOval(nX - 2,nY - 2,4,4)
	oCanvas.update()

func onDrag nX, nY
	oCanvas.line(nLastX,nLastY,nX,nY)
	nLastX = nX
	nLastY = nY
	oCanvas.update()

func onRelease nX, nY
	nLastX = -1
