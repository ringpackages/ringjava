# The Mandelbrot set: each pixel is a point c of the complex plane, and its color is the number of steps that z = z * z + c takes to leave the circle of
# radius 2 (black for a point that never does). Click the picture to zoom in on that point; the button goes back to the whole set.
# The colors are computed in Ring, then JCanvas.setPixels() draws the whole picture in one call.
load "java.ring"

nWidth = 480                   # the picture is nWidth x nHeight pixels
nHeight = 320
nCenterX = -0.7                # the point at the center of the picture and the width of the part of the plane that it shows
nCenterY = 0
nSpan = 3.4
nMaxSteps = 80                 # a point that has not left the circle after this many steps is in the set
aPalette = []                  # the 3 bytes (red, green, blue) of each number of steps

oWin = jWindow("Mandelbrot",nWidth + 40,nHeight + 120)
oCanvas = new JCanvas(nWidth,nHeight)
oStatus = jLabel(" ")
oReset = jButton("Whole set","onReset")
oWin.add([jBorder(oCanvas.component(),NULL,jPad(jColumn([oReset,oStatus],6),8),NULL,NULL),"Center"])
oCanvas.onPress("onClick")
makePalette()
jShow(oWin)
draw()
jAutoClose()
jMainLoop()

func onReset aArgs
	nCenterX = -0.7
	nCenterY = 0
	nSpan = 3.4
	draw()

# A click: the point under the mouse becomes the center, and the picture shows a third of the width
func onClick nX, nY
	nCenterX = nCenterX + (nX - nWidth / 2) * nSpan / nWidth
	nCenterY = nCenterY - (nY - nHeight / 2) * nSpan / nWidth
	nSpan = nSpan / 3
	draw()

func draw
	nMaxSteps = 80 + floor(30 * log(3.4 / nSpan))      # a deeper view needs more steps
	makePalette()
	nStart = java_now()
	cPixels = computeMandelbrot()
	nComputeTime = java_now() - nStart
	nStart = java_now()
	oCanvas.setPixels(0,0,nWidth,nHeight,cPixels)
	oCanvas.update()
	nDrawTime = java_now() - nStart
	oStatus.setText("Computed in " + floor(nComputeTime) + " ms, drawn in " + floor(nDrawTime) + " ms (width " + nSpan + ")")

# The colors of the pixels, row after row
func computeMandelbrot
	cPixels = ""
	nStep = nSpan / nWidth
	nLeft = nCenterX - nSpan / 2
	nTop = nCenterY + nStep * nHeight / 2
	cBlack = char(0) + char(0) + char(0)
	for nRow = 1 to nHeight
		nY = nTop - (nRow - 0.5) * nStep
		nYSquared = nY * nY
		cLine = ""
		for nCol = 1 to nWidth
			nX = nLeft + (nCol - 0.5) * nStep
			# the main cardioid and the disc on its left are in the set: they need no steps (most of the work of the picture would be there)
			nQ = (nX - 0.25) * (nX - 0.25) + nYSquared
			if nQ * (nQ + (nX - 0.25)) < 0.25 * nYSquared or (nX + 1) * (nX + 1) + nYSquared < 0.0625
				nSteps = nMaxSteps
			else
				nSteps = escapeSteps(nX,nY)
			ok
			if nSteps >= nMaxSteps
				cLine += cBlack
			else
				cLine += aPalette[nSteps + 1]
			ok
		next
		cPixels += cLine
	next
	return cPixels

# The number of steps of z = z * z + c before z leaves the circle of radius 2 (nMaxSteps when it does not)
func escapeSteps nCr, nCi
	nZr = 0
	nZi = 0
	for nStep = 0 to nMaxSteps - 1
		nZr2 = nZr * nZr
		nZi2 = nZi * nZi
		if nZr2 + nZi2 > 4
			return nStep
		ok
		nZi = 2 * nZr * nZi + nCi
		nZr = nZr2 - nZi2 + nCr
	next
	return nMaxSteps

# The colors for 0 to nMaxSteps - 1 steps: the hue goes round the color wheel as the number of steps grows
func makePalette
	aPalette = []
	for nSteps = 0 to nMaxSteps - 1
		nHue = (0.6 + nSteps * 0.035) % 1
		aPalette + hsvToBytes(nHue,0.85)
	next

# The color of a hue and a saturation (0 to 1) at full brightness, as the 3 bytes red, green, blue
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
