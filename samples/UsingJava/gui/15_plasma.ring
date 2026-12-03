# An animated plasma: a timer computes a new picture 25 times a second, and each picture goes to Java in one call (JCanvas.setPixels).
# Ring does the arithmetic; the palette (256 colors made once) turns a number into the 3 bytes of a color.
load "java.ring"

nWidth = 320                   # the picture is nWidth x nHeight pixels
nHeight = 240
nFrame = 0
lBusy = false
nPi = 3.14159265359
aPalette = []
aSine = []                     # the sine of a table index: the formula looks sines up instead of calling sin() for each pixel
aRowSine = []

oWin = jWindow("Plasma",nWidth + 40,nHeight + 90)
oCanvas = new JCanvas(nWidth,nHeight)
oStatus = jLabel(" ")
oWin.add([jBorder(oCanvas.component(),NULL,jPad(oStatus,8),NULL,NULL),"Center"])
makeTables()
jShow(oWin)
oTimer = jTimer(40,"onFrame")
oTimer.start()
jAutoClose()
jMainLoop()
oTimer.stop()

# The sine of the angle n (0 to 255 are the angles 0 to 2 pi), and 256 colors that go round the wheel
func makeTables
	aSine = list(256)
	for n = 1 to 256
		aSine[n] = floor(127.5 + 127.5 * sin((n - 1) * 2 * nPi / 256))
	next
	aPalette = list(256)
	for n = 0 to 255
		nHue = n / 256
		nSector = floor(nHue * 6)
		nFraction = nHue * 6 - nSector
		nQ = floor((1 - nFraction) * 255)
		nT = floor(nFraction * 255)
		switch nSector % 6
		on 0
			aPalette[n + 1] = char(255) + char(nT) + char(0)
		on 1
			aPalette[n + 1] = char(nQ) + char(255) + char(0)
		on 2
			aPalette[n + 1] = char(0) + char(255) + char(nT)
		on 3
			aPalette[n + 1] = char(0) + char(nQ) + char(255)
		on 4
			aPalette[n + 1] = char(nT) + char(0) + char(255)
		other
			aPalette[n + 1] = char(255) + char(0) + char(nQ)
		off
	next

# A frame that takes longer than the timer interval must not start another one inside itself (Java calls can run the next tick of the timer)
func onFrame aArgs
	if lBusy
		return
	ok
	lBusy = true
	nStart = java_now()
	nFrame++
	cPixels = ""
	nShift = nFrame * 3
	for nRow = 0 to nHeight - 1
		nRowValue = aSine[1 + (nRow * 3 + nShift) % 256] + aSine[1 + (nRow * 2 - nShift * 2 + 1024) % 256]
		cLine = ""
		for nCol = 0 to nWidth - 1
			nValue = nRowValue + aSine[1 + (nCol * 2 + nShift) % 256] + aSine[1 + ((nCol + nRow) * 2 + nShift) % 256]
			cLine += aPalette[1 + nValue % 256]
		next
		cPixels += cLine
	next
	nComputed = java_now()
	oCanvas.setPixels(0,0,nWidth,nHeight,cPixels)
	oCanvas.update()
	oStatus.setText("Frame " + nFrame + ": computed in " + floor(nComputed - nStart) + " ms, drawn in " + floor(java_now() - nComputed) + " ms")
	lBusy = false
