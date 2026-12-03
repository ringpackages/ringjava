# A color wheel drawn pixel by pixel: the hue of a pixel is its angle around the center, the saturation is its distance from it.
# A call from Ring into Java costs some microseconds, so the picture is not drawn with one call for each pixel: Ring computes the color of every pixel
# (a text of 3 bytes for each pixel) and JCanvas.setPixels() gives the whole picture to Java in one call.
load "java.ring"

nSize = 300                    # the picture is nSize x nSize pixels
nRadius = nSize / 2
nPi = 3.14159265359
nComputeTime = 0
nDrawTime = 0

oWin = jWindow("Color wheel",nSize + 40,nSize + 110)
oCanvas = new JCanvas(nSize,nSize)
oStatus = jLabel(" ")
oDraw = jButton("Draw again","onDraw")
oWin.add([jBorder(oCanvas.component(),NULL,jPad(jColumn([oDraw,oStatus],6),8),NULL,NULL),"Center"])
jShow(oWin)
onDraw(NULL)
jAutoClose()
jMainLoop()

# The button: compute the color of every pixel, then draw them all in one call
func onDraw aArgs
	oCanvas.clear("white")
	nStart = java_now()
	cPixels = computeWheel()
	nComputeTime = java_now() - nStart
	nStart = java_now()
	oCanvas.setPixels(0,0,nSize,nSize,cPixels)
	oCanvas.update()
	nDrawTime = java_now() - nStart
	oStatus.setText("Computed in " + floor(nComputeTime) + " ms, drawn in " + floor(nDrawTime) + " ms")

# The colors of the pixels, row after row. A pixel outside of the wheel is white.
func computeWheel
	cPixels = ""
	cWhite = char(255) + char(255) + char(255)
	for nRow = 1 to nSize
		nY = nRow - nRadius
		nYSquared = nY * nY
		cLine = ""
		for nCol = 1 to nSize
			nX = nCol - nRadius
			nSaturation = sqrt(nX * nX + nYSquared) / nRadius
			if nSaturation <= 1
				nHue = (atan2(nX,nY) + nPi) / (2 * nPi)
				cLine += hsvToBytes(nHue,nSaturation)
			else
				cLine += cWhite
			ok
		next
		cPixels += cLine
	next
	return cPixels

# The color of a hue and a saturation (0 to 1) at full brightness, as the 3 bytes red, green, blue (a text, not a list: no list is made for each pixel)
func hsvToBytes nHue, nSaturation
	nSector = floor(nHue * 6)
	nFraction = nHue * 6 - nSector
	nP = floor((1 - nSaturation) * 255 + 0.5)
	nQ = floor((1 - nSaturation * nFraction) * 255 + 0.5)
	nT = floor((1 - nSaturation * (1 - nFraction)) * 255 + 0.5)
	switch nSector % 6
	on 0
		return char(255) + char(nT) + char(nP)
	on 1
		return char(nQ) + char(255) + char(nP)
	on 2
		return char(nP) + char(255) + char(nT)
	on 3
		return char(nP) + char(nQ) + char(255)
	on 4
		return char(nT) + char(nP) + char(255)
	off
	return char(255) + char(nP) + char(nQ)
