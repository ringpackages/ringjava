# A Julia set: the same formula as the Mandelbrot set, z = z * z + c, but c is fixed for the whole picture and z starts at the pixel.
# Press and drag the mouse over the small Mandelbrot picture (left) to choose c: the Julia set of that point is drawn on the right, in one setPixels() call.
load "java.ring"

nWidth = 240                   # the size of each of the two pictures
nHeight = 180
nMaxSteps = 40
nCr = -0.8                     # the point c
nCi = 0.156
lBusy = false
aPalette = []

oWin = jWindow("Julia set",nWidth * 2 + 50,nHeight + 100)
oMap = new JCanvas(nWidth,nHeight)           # the Mandelbrot set: the places where c can be chosen
oJulia = new JCanvas(nWidth,nHeight)
oStatus = jLabel(" ")
oWin.add([jBorder(jRow([oMap.component(),oJulia.component()],10),NULL,jPad(oStatus,8),NULL,NULL),"Center"])
oMap.onPress("onChoose")
oMap.onDrag("onChoose")
makePalette()
oMap.setPixels(0,0,nWidth,nHeight,computeMap())
oMap.update()
jShow(oWin)
drawJulia()
jAutoClose()
jMainLoop()

# The mouse over the small picture: the point under it is c (x from -2.2 to 1, y from 1.2 to -1.2)
func onChoose nX, nY
	if lBusy or nX < 0 or nY < 0 or nX >= nWidth or nY >= nHeight
		return
	ok
	nCr = -2.2 + nX * 3.2 / nWidth
	nCi = 1.2 - nY * 2.4 / nHeight
	drawJulia()

func drawJulia
	lBusy = true
	nStart = java_now()
	cPixels = computeJulia()
	nComputeTime = java_now() - nStart
	nStart = java_now()
	oJulia.setPixels(0,0,nWidth,nHeight,cPixels)
	oJulia.update()
	oStatus.setText("c = " + floor(nCr * 1000) / 1000 + " + " + floor(nCi * 1000) / 1000 + "i: computed in " + floor(nComputeTime) + " ms, drawn in " + floor(java_now() - nStart) + " ms")
	lBusy = false

# The colors of the Julia set of c, row after row: z starts at the point of the pixel (x from -1.6 to 1.6, y from 1.2 to -1.2)
func computeJulia
	cPixels = ""
	cBlack = char(0) + char(0) + char(0)
	nStepX = 3.2 / nWidth
	nStepY = 2.4 / nHeight
	for nRow = 1 to nHeight
		nY = 1.2 - (nRow - 0.5) * nStepY
		cLine = ""
		for nCol = 1 to nWidth
			nZr = -1.6 + (nCol - 0.5) * nStepX
			nZi = nY
			nStep = 0
			while nStep < nMaxSteps
				nZr2 = nZr * nZr
				nZi2 = nZi * nZi
				if nZr2 + nZi2 > 4
					exit
				ok
				nZi = 2 * nZr * nZi + nCi
				nZr = nZr2 - nZi2 + nCr
				nStep++
			end
			if nStep >= nMaxSteps
				cLine += cBlack
			else
				cLine += aPalette[nStep + 1]
			ok
		next
		cPixels += cLine
	next
	return cPixels

# The small Mandelbrot picture (the same colors, fewer steps)
func computeMap
	cPixels = ""
	cBlack = char(0) + char(0) + char(0)
	nStepX = 3.2 / nWidth
	nStepY = 2.4 / nHeight
	for nRow = 1 to nHeight
		nY = 1.2 - (nRow - 0.5) * nStepY
		cLine = ""
		for nCol = 1 to nWidth
			nX = -2.2 + (nCol - 0.5) * nStepX
			nZr = 0
			nZi = 0
			nStep = 0
			while nStep < nMaxSteps
				nZr2 = nZr * nZr
				nZi2 = nZi * nZi
				if nZr2 + nZi2 > 4
					exit
				ok
				nZi = 2 * nZr * nZi + nY
				nZr = nZr2 - nZi2 + nX
				nStep++
			end
			if nStep >= nMaxSteps
				cLine += cBlack
			else
				cLine += aPalette[nStep + 1]
			ok
		next
		cPixels += cLine
	next
	return cPixels

func makePalette
	aPalette = []
	for nSteps = 0 to nMaxSteps - 1
		nHue = (0.6 + nSteps * 0.035) % 1
		nSector = floor(nHue * 6)
		nFraction = nHue * 6 - nSector
		nP = 38
		nQ = floor((1 - 0.85 * nFraction) * 255 + 0.5)
		nT = floor((1 - 0.85 * (1 - nFraction)) * 255 + 0.5)
		switch nSector % 6
		on 0
			aPalette + (char(255) + char(nT) + char(nP))
		on 1
			aPalette + (char(nQ) + char(255) + char(nP))
		on 2
			aPalette + (char(nP) + char(255) + char(nT))
		on 3
			aPalette + (char(nP) + char(nQ) + char(255))
		on 4
			aPalette + (char(nT) + char(nP) + char(255))
		other
			aPalette + (char(255) + char(nP) + char(nQ))
		off
	next
