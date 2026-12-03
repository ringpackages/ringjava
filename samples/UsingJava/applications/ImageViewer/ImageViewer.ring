# An image viewer: a picture is drawn at the start (or opened from a file) and changed by Java2D operations: grayscale, invert, flip, half size.
load "java.ring"

using {
	"java.awt"
	"java.awt.color"
	"java.awt.image"
}

oOriginal = NULL
oImage = NULL
oWin = jWindow("Image viewer",560,460)
oPicture = jLabel("")
oGray = jButton("Grayscale","onGray")
oInvert = jButton("Invert","onInvert")
oFlip = jButton("Flip","onFlip")
oHalf = jButton("Half size","onHalf")
oReset = jButton("Reset","onReset")
oOpen = jButton("Open...","onOpen")
oStatus = jLabel(" ")

oWin.add([jBorder(
		jScroll(oPicture),
		jPad(jRow([oOpen,oGray,oInvert,oFlip,oHalf,oReset],6),6),
		jPad(oStatus,4),
		NULL,
		NULL
	),"Center"])
oOriginal = makePicture()
oImage = oOriginal
show()
jShow(oWin)
jAutoClose()
jMainLoop()

# a picture that is made with Java2D: a gradient from red to blue and a yellow circle
func makePicture
	oNew = (new BufferedImage).@New([240,160,1])
	oG = oNew.createGraphics()
	for nX = 0 to 239
		oG.setColor(jColor(255 - floor(nX * 255 / 239),0,floor(nX * 255 / 239)))
		oG.fillRect(nX,0,1,160)
	next
	oG.setColor(jColor(255,220,0))
	oG.fillOval(80,40,80,80)
	oG.dispose()
	return oNew

func show
	oPicture.setIcon(new ImageIcon(oImage))
	oStatus.setText(" " + oImage.getWidth() + " x " + oImage.getHeight())

func onGray aArgs
	oOp = (new ColorConvertOp).@New([jStatic("java.awt.color.ColorSpace","getInstance",[1003]),NULL])
	oImage = copyOf(oOp.filter(oImage,NULL))
	show()

func onInvert aArgs
	oOp = (new RescaleOp).@New([-1,255,NULL])
	oImage = copyOf(oOp.filter(oImage,NULL))
	show()

func onFlip aArgs
	nWidth = oImage.getWidth()
	nHeight = oImage.getHeight()
	oNew = (new BufferedImage).@New([nWidth,nHeight,1])
	oG = oNew.createGraphics()
	oG.drawImage([oImage,nWidth,0,-nWidth,nHeight,NULL])
	oG.dispose()
	oImage = oNew
	show()

func onHalf aArgs
	nWidth = floor(oImage.getWidth() / 2)
	nHeight = floor(oImage.getHeight() / 2)
	if nWidth < 1 or nHeight < 1		# a picture of one pixel cannot get smaller (a size of 0 is an error)
		return
	ok
	oNew = (new BufferedImage).@New([nWidth,nHeight,1])
	oG = oNew.createGraphics()
	oG.setRenderingHint(jGetStatic("java.awt.RenderingHints","KEY_INTERPOLATION"),jGetStatic("java.awt.RenderingHints","VALUE_INTERPOLATION_BILINEAR"))
	oG.drawImage([oImage,0,0,nWidth,nHeight,NULL])
	oG.dispose()
	oImage = oNew
	show()

func onReset aArgs
	oImage = oOriginal
	show()

func onOpen aArgs
	cName = jOpenFile("Open a picture")
	if cName != ""
		oRead = jStatic("javax.imageio.ImageIO","read",[jNew("java.io.File",[cName])])
		if not isnull(oRead)
			oOriginal = copyOf(oRead)
			oImage = oOriginal
			show()
		ok
	ok

# a copy of any image as an RGB image
func copyOf oSource
	nWidth = oSource.getWidth()
	nHeight = oSource.getHeight()
	oNew = (new BufferedImage).@New([nWidth,nHeight,1])
	oG = oNew.createGraphics()
	oG.drawImage([oSource,0,0,NULL])
	oG.dispose()
	return oNew

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the first pixel",oImage.getRGB([0,0]) & 16777215,16711680]
	oInvert.doClick()
	aChecks + ["Invert",oImage.getRGB([0,0]) & 16777215,65535]
	oReset.doClick()
	oFlip.doClick()
	aChecks + ["Flip",oImage.getRGB([239,0]) & 16777215,16711680]
	oReset.doClick()
	oHalf.doClick()
	aChecks + ["Half the size",oImage.getWidth(),120]
	oReset.doClick()
	oGray.doClick()
	nPixel = oImage.getRGB([0,0]) & 16777215
	aChecks + ["Grey has equal channels",floor(nPixel / 65536) = floor(nPixel / 256) % 256,1]
	return aChecks
