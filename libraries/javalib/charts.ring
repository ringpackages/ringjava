# Charts on a JCanvas: bars, lines, scatter and pie. JChart draws the axes, the grid, the labels and the legend; you give the data.
#
#	oChart = new JChart(480,320)
#	oChart.title("Sales")
#	oChart.bars(["Jan","Feb","Mar"],[[ "2025",[12,18,9] ],[ "2026",[15,20,14] ]])
#	oWin.add([oChart.component(),"Center"])
#
# A series is [name, values]; for one series the list of values alone is enough.

# the colours of the series
func jvChartColor  j_nIndex
	j_aColors = ["#4e79a7","#f28e2b","#e15759","#76b7b2","#59a14f","#edc948","#b07aa1","#ff9da7","#9c755f","#bab0ac"]
	return j_aColors[1 + (j_nIndex - 1) % len(j_aColors)]

# A number as a short text: 12, 0.5, 1.25
func jvChartNumber  j_nValue
	if j_nValue = floor(j_nValue)
		return "" + floor(j_nValue)
	ok
	j_nRounded = floor(j_nValue * 100 + 0.5) / 100
	return "" + j_nRounded

# A nice scale for the values from nMin to nMax: [first tick, last tick, step], with about 5 steps (1, 2 or 5 times a power of ten)
func jvChartScale  j_nMin, j_nMax
	if j_nMax <= j_nMin
		j_nMax = j_nMin + 1
	ok
	j_nRange = j_nMax - j_nMin
	j_nPower = pow(10,floor(log10(j_nRange / 5)))
	j_nStep = j_nPower
	for j_nFactor in [1,2,5,10]
		j_nStep = j_nFactor * j_nPower
		if j_nRange / j_nStep <= 6
			exit
		ok
	next
	j_nFirst = floor(j_nMin / j_nStep) * j_nStep
	j_nLast = j_nFirst
	while j_nLast < j_nMax - j_nStep * 0.0001
		j_nLast += j_nStep
	end
	return [j_nFirst,j_nLast,j_nStep]

# The series as a list of [name, values]: a list of numbers is one series
func jvChartSeries  j_aSeries
	if len(j_aSeries) > 0 and isnumber(j_aSeries[1])
		return [["",j_aSeries]]
	ok
	return j_aSeries

func jvChartY  j_oChart, nValue, nFirst, nLast
	return j_oChart.ch_nBottom - (nValue - nFirst) / (nLast - nFirst) * (j_oChart.ch_nBottom - j_oChart.ch_nTop)

func jvChartXLabel  j_oChart, cText, nX
	j_oChart.ch_oCanvas.color("#333333")
	j_oChart.ch_oCanvas.text(cText,floor(nX - j_oChart.ch_oCanvas.textWidth(cText) / 2),j_oChart.ch_nBottom + 18)

func jvChartTitle  j_oChart
	if j_oChart.ch_cTitle != ""
		j_oChart.ch_oCanvas.color("#222222")
		j_oChart.ch_oCanvas.font("SansSerif",15,true)
		j_oChart.ch_oCanvas.text(j_oChart.ch_cTitle,floor(j_oChart.ch_nWidth / 2 - j_oChart.ch_oCanvas.textWidth(j_oChart.ch_cTitle) / 2),24)
	ok
	j_oChart.ch_oCanvas.font("SansSerif",12,false)

func jvChartFrame  j_oChart, aSeries, nFirst, nLast, nStep
	j_oChart.ch_oCanvas.clear("white")
	jvChartTitle(j_oChart)
	j_oChart.ch_nTop = 40
	if len(aSeries) > 1
		j_oChart.ch_nTop = 58
	ok
	j_oChart.ch_nBottom = j_oChart.ch_nHeight - 34
	if j_oChart.ch_cXTitle != ""
		j_oChart.ch_nBottom -= 16
	ok
	nLabelWidth = jvChartMax(j_oChart.ch_oCanvas.textWidth(jvChartNumber(nFirst)),j_oChart.ch_oCanvas.textWidth(jvChartNumber(nLast)))
	j_oChart.ch_nLeft = nLabelWidth + 18
	if j_oChart.ch_cYTitle != ""
		j_oChart.ch_nLeft += 16
	ok
	j_oChart.ch_nRight = j_oChart.ch_nWidth - 16
	nTick = nFirst
	while nTick <= nLast + nStep * 0.001
		nY = floor(jvChartY(j_oChart,nTick,nFirst,nLast))
		j_oChart.ch_oCanvas.color("#e4e4e4")
		j_oChart.ch_oCanvas.line(j_oChart.ch_nLeft,nY,j_oChart.ch_nRight,nY)
		j_oChart.ch_oCanvas.color("#666666")
		cText = jvChartNumber(nTick)
		j_oChart.ch_oCanvas.text(cText,j_oChart.ch_nLeft - 6 - j_oChart.ch_oCanvas.textWidth(cText),nY + 4)
		nTick += nStep
	end
	j_oChart.ch_oCanvas.color("#666666")
	j_oChart.ch_oCanvas.line(j_oChart.ch_nLeft,j_oChart.ch_nTop,j_oChart.ch_nLeft,j_oChart.ch_nBottom)
	j_oChart.ch_oCanvas.line(j_oChart.ch_nLeft,j_oChart.ch_nBottom,j_oChart.ch_nRight,j_oChart.ch_nBottom)
	if nFirst < 0 and nLast > 0
		j_oChart.ch_oCanvas.line(j_oChart.ch_nLeft,floor(jvChartY(j_oChart,0,nFirst,nLast)),j_oChart.ch_nRight,floor(jvChartY(j_oChart,0,nFirst,nLast)))
	ok
	if j_oChart.ch_cXTitle != ""
		j_oChart.ch_oCanvas.color("#333333")
		j_oChart.ch_oCanvas.text(j_oChart.ch_cXTitle,floor((j_oChart.ch_nLeft + j_oChart.ch_nRight) / 2 - j_oChart.ch_oCanvas.textWidth(j_oChart.ch_cXTitle) / 2),j_oChart.ch_nHeight - 8)
	ok
	if j_oChart.ch_cYTitle != ""
		j_oChart.ch_oCanvas.color("#333333")
		j_oChart.ch_oCanvas.text(j_oChart.ch_cYTitle,4,floor(j_oChart.ch_nTop - 10))
	ok
	if len(aSeries) > 1
		nX = j_oChart.ch_nLeft
		for nNo = 1 to len(aSeries)
			j_oChart.ch_oCanvas.color(jvChartColor(nNo))
			j_oChart.ch_oCanvas.fillRect(nX,36,12,12)
			j_oChart.ch_oCanvas.color("#333333")
			j_oChart.ch_oCanvas.text(aSeries[nNo][1],nX + 17,47)
			nX += 17 + j_oChart.ch_oCanvas.textWidth(aSeries[nNo][1]) + 18
		next
	ok

func jvChartMin  nA, nB
	if nA < nB
		return nA
	ok
	return nB

func jvChartMax  nA, nB
	if nA > nB
		return nA
	ok
	return nB

class JChart

	ch_oCanvas = NULL
	ch_nWidth = 0
	ch_nHeight = 0
	ch_cTitle = ""
	ch_cXTitle = ""
	ch_cYTitle = ""
	ch_lValues = false
	ch_nLeft = 0
	ch_nTop = 0
	ch_nRight = 0
	ch_nBottom = 0

	# A chart of nW x nH pixels, white, without a title
	func init  nW, nH
		ch_nWidth = nW
		ch_nHeight = nH
		ch_oCanvas = new JCanvas(nW,nH)
		return self

	# The title above the chart
	func title  cText
		ch_cTitle = cText
		return self

	# The titles of the axes (bars, lines and scatter)
	func axisTitles  cX, cY
		ch_cXTitle = cX
		ch_cYTitle = cY
		return self

	# Write the value over each bar and each pie slice (true), or not (false, the default)
	func showValues  lShow
		ch_lValues = lShow
		return self

	# The drawing surface (a JCanvas) for more drawing, saving or the mouse
	func canvas
		return ch_oCanvas

	# The Swing control: add it to a window
	func component
		return ch_oCanvas.component()

	# Save the picture (png, jpg, bmp, gif)
	func save  cFile
		ch_oCanvas.save(cFile)
		return self

	# Bars: one group for each label, one bar of each series in a group. oChart.bars(["A","B"],[3,5]) or oChart.bars(aLabels,[[name,values],...])
	func bars  aLabels, aSeriesList
		aSeries = jvChartSeries(aSeriesList)
		nMin = 0
		nMax = 0
		for aOne in aSeries
			for nValue in aOne[2]
				nMin = jvChartMin(nMin,nValue)
				nMax = jvChartMax(nMax,nValue)
			next
		next
		aScale = jvChartScale(nMin,nMax)
		jvChartFrame(self,aSeries,aScale[1],aScale[2],aScale[3])
		nCount = len(aLabels)
		nGroup = (ch_nRight - ch_nLeft) / nCount
		nBar = nGroup * 0.7 / len(aSeries)
		nZero = jvChartY(self,0,aScale[1],aScale[2])
		for nGroupNo = 1 to nCount
			nX = ch_nLeft + (nGroupNo - 1) * nGroup + nGroup * 0.15
			for nSeriesNo = 1 to len(aSeries)
				nValue = aSeries[nSeriesNo][2][nGroupNo]
				nY = jvChartY(self,nValue,aScale[1],aScale[2])
				ch_oCanvas.color(jvChartColor(nSeriesNo))
				ch_oCanvas.fillRect(floor(nX + (nSeriesNo - 1) * nBar),floor(jvChartMin(nY,nZero)),jvChartMax(1,floor(nBar) - 1),floor(fabs(nZero - nY)))
				if ch_lValues
					ch_oCanvas.color("#333333")
					cText = jvChartNumber(nValue)
					ch_oCanvas.text(cText,floor(nX + (nSeriesNo - 1) * nBar + nBar / 2 - ch_oCanvas.textWidth(cText) / 2),floor(jvChartMin(nY,nZero)) - 3)
				ok
			next
			jvChartXLabel(self,aLabels[nGroupNo],ch_nLeft + (nGroupNo - 0.5) * nGroup)
		next
		ch_oCanvas.update()
		return self

	# Lines: the values of each series joined, over the labels. The same data as bars()
	func lines  aLabels, aSeriesList
		aSeries = jvChartSeries(aSeriesList)
		nMin = 0
		nMax = 0
		nFirst = true
		for aOne in aSeries
			for nValue in aOne[2]
				if nFirst
					nMin = nValue
					nMax = nValue
					nFirst = false
				ok
				nMin = jvChartMin(nMin,nValue)
				nMax = jvChartMax(nMax,nValue)
			next
		next
		aScale = jvChartScale(nMin,nMax)
		jvChartFrame(self,aSeries,aScale[1],aScale[2],aScale[3])
		nCount = len(aLabels)
		nGroup = (ch_nRight - ch_nLeft) / nCount
		ch_oCanvas.lineWidth(2)
		for nSeriesNo = 1 to len(aSeries)
			aPoints = []
			for nGroupNo = 1 to nCount
				aPoints + [ch_nLeft + (nGroupNo - 0.5) * nGroup,jvChartY(self,aSeries[nSeriesNo][2][nGroupNo],aScale[1],aScale[2])]
			next
			ch_oCanvas.color(jvChartColor(nSeriesNo))
			ch_oCanvas.polyline(aPoints)
			for aPoint in aPoints
				ch_oCanvas.fillOval(floor(aPoint[1]) - 3,floor(aPoint[2]) - 3,7,7)
			next
		next
		ch_oCanvas.lineWidth(1)
		for nGroupNo = 1 to nCount
			jvChartXLabel(self,aLabels[nGroupNo],ch_nLeft + (nGroupNo - 0.5) * nGroup)
		next
		ch_oCanvas.update()
		return self

	# Scatter: each series is [name, [ [x,y], [x,y], ... ]]; both axes are numbers
	func scatter  aSeriesList
		aSeries = aSeriesList
		nXMin = aSeries[1][2][1][1]
		nXMax = nXMin
		nYMin = aSeries[1][2][1][2]
		nYMax = nYMin
		for aOne in aSeries
			for aPoint in aOne[2]
				nXMin = jvChartMin(nXMin,aPoint[1])
				nXMax = jvChartMax(nXMax,aPoint[1])
				nYMin = jvChartMin(nYMin,aPoint[2])
				nYMax = jvChartMax(nYMax,aPoint[2])
			next
		next
		aXScale = jvChartScale(nXMin,nXMax)
		aYScale = jvChartScale(nYMin,nYMax)
		jvChartFrame(self,aSeries,aYScale[1],aYScale[2],aYScale[3])
		nWide = ch_nRight - ch_nLeft
		ch_oCanvas.color("#666666")
		nTick = aXScale[1]
		while nTick <= aXScale[2] + aXScale[3] * 0.001
			nX = ch_nLeft + (nTick - aXScale[1]) / (aXScale[2] - aXScale[1]) * nWide
			ch_oCanvas.line(floor(nX),ch_nBottom,floor(nX),ch_nBottom + 4)
			jvChartXLabel(self,jvChartNumber(nTick),nX)
			nTick += aXScale[3]
		end
		for nSeriesNo = 1 to len(aSeries)
			ch_oCanvas.color(jvChartColor(nSeriesNo))
			for aPoint in aSeries[nSeriesNo][2]
				nX = ch_nLeft + (aPoint[1] - aXScale[1]) / (aXScale[2] - aXScale[1]) * nWide
				ch_oCanvas.fillOval(floor(nX) - 3,floor(jvChartY(self,aPoint[2],aYScale[1],aYScale[2])) - 3,7,7)
			next
		next
		ch_oCanvas.update()
		return self

	# A pie: one slice for each label, as large as its value; the legend shows the share of each slice
	func pie  aLabels, aValues
		ch_oCanvas.clear("white")
		nTotal = 0
		for nValue in aValues
			nTotal += nValue
		next
		jvChartTitle(self)
		nSize = jvChartMin(ch_nWidth * 0.55,ch_nHeight - 70)
		nX = 20
		nY = 44
		nDone = 0
		nFrom = 0
		for nNo = 1 to len(aValues)
			nDone += aValues[nNo]
			nTo = floor(nDone * 360 / nTotal + 0.5)
			ch_oCanvas.color(jvChartColor(nNo))
			ch_oCanvas.fillArc(nX,nY,floor(nSize),floor(nSize),90 - nFrom,nFrom - nTo)
			nFrom = nTo
		next
		ch_oCanvas.color("white")
		ch_oCanvas.lineWidth(2)
		nAngle = 90
		nCenterX = nX + nSize / 2
		nCenterY = nY + nSize / 2
		for nNo = 1 to len(aValues)
			nRadians = nAngle * 3.14159265359 / 180
			ch_oCanvas.line(floor(nCenterX),floor(nCenterY),floor(nCenterX + cos(nRadians) * nSize / 2),floor(nCenterY - sin(nRadians) * nSize / 2))
			nAngle -= aValues[nNo] * 360 / nTotal
		next
		ch_oCanvas.lineWidth(1)
		nLegendX = floor(nX + nSize + 24)
		nLegendY = 60
		for nNo = 1 to len(aValues)
			ch_oCanvas.color(jvChartColor(nNo))
			ch_oCanvas.fillRect(nLegendX,nLegendY - 10,12,12)
			ch_oCanvas.color("#333333")
			cText = aLabels[nNo] + "  " + floor(aValues[nNo] * 100 / nTotal + 0.5) + "%"
			if ch_lValues
				cText = aLabels[nNo] + "  " + jvChartNumber(aValues[nNo]) + " (" + floor(aValues[nNo] * 100 / nTotal + 0.5) + "%)"
			ok
			ch_oCanvas.text(cText,nLegendX + 18,nLegendY)
			nLegendY += 20
		next
		ch_oCanvas.update()
		return self
