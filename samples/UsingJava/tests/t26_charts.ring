load "testlib.ring"

# the shapes of JCanvas
oC = new JCanvas(100,100)
oC.color("red").fillArc(10,10,80,80,90,-90)
jtCheck("fillArc: inside the quarter",oC.pixel(60,30),16711680)
jtCheck("fillArc: outside the quarter",oC.pixel(30,60),16777215)
oC.color("blue").fillPolygon([[10,90],[50,60],[90,90]])
jtCheck("fillPolygon: inside",oC.pixel(50,80),255)
jtCheck("fillPolygon: outside",oC.pixel(5,65),16777215)
oC.clear("white")
oC.color("black").polyline([[0,0],[99,0],[99,99]])
jtCheck("polyline: first line",oC.pixel(50,0),0)
jtCheck("polyline: second line",oC.pixel(99,50),0)
jtCheck("polyline: not closed",oC.pixel(50,50),16777215)
oC.clear("white")
oC.color("black").polygon([[10,10],[90,10],[90,90],[10,90]])
jtCheck("polygon: closed",oC.pixel(10,50),0)
oC.clear("white")
oC.color("green").fillRoundRect(10,10,60,40,20)
jtCheck("fillRoundRect: the middle",oC.pixel(40,30),40960)
jtCheck("fillRoundRect: the corner is cut",oC.pixel(10,10),16777215)
oC.clear("white")
oC.color("black").roundRect(10,10,60,40,20)
jtCheck("roundRect: the top edge",oC.pixel(40,10),0)
oC.clear("white")
oC.color("black").arc(10,10,80,80,0,360)
jtCheck("arc: the right point is drawn",oC.pixel(90,50) != 16777215,1)
jtCheck("arc: the center is empty",oC.pixel(50,50),16777215)
jtCheck("textWidth grows with the text",oC.textWidth("Hello world") > oC.textWidth("Hi"),1)
jtCheck("textHeight",oC.textHeight() > 5,1)

# the scale of an axis
jtCheck("scale 0 to 25",jvChartScale(0,25),[0,25,5])
jtCheck("scale 0 to 240",jvChartScale(0,240),[0,250,50])
jtCheck("scale 0 to 1",jvChartScale(0,1),[0,1,0.2])
jtCheck("scale with negatives",jvChartScale(-6,31),[-10,40,10])
jtCheck("scale of a single value",jvChartScale(5,5)[2] > 5,1)
jtCheck("number: whole",jvChartNumber(12),"12")
jtCheck("number: fraction",jvChartNumber(1.256),"1.26")
jtCheck("series: a list of numbers is one series",len(jvChartSeries([1,2,3])),1)
jtCheck("series: a list of series stays",len(jvChartSeries([["a",[1]],["b",[2]]])),2)

# the charts: the pixels of each color
jtCheck("a chart is white at the start",(new JChart(50,40)).canvas().pixel(3,3),16777215)
oBars = new JChart(300,200)
oBars.title("Bars")
oBars.bars(["A","B","C"],[10,20,30])
nBlue = countColor(oBars,"#4e79a7")
jtCheck("bars: there are blue bars",nBlue > 1500,1)
oSame = new JChart(300,200)
oSame.title("Bars")
oSame.bars(["A","B","C"],[20,40,60])
jtCheck("bars: the same shape for the same proportions",fabs(countColor(oSame,"#4e79a7") - nBlue) < nBlue / 20,1)
oTwo = new JChart(300,200)
oTwo.bars(["A","B"],[["x",[5,6]],["y",[7,8]]])
jtCheck("bars: two series have two colors",countColor(oTwo,"#4e79a7") > 500 and countColor(oTwo,"#f28e2b") > 500,1)
oLine = new JChart(300,200)
oLine.lines(["a","b","c"],[["s",[1,3,2]]])
jtCheck("lines: the line is drawn",countColor(oLine,"#4e79a7") > 200,1)
oDots = new JChart(300,200)
oDots.scatter([["p",[[1,1],[2,3],[3,2]]]])
jtCheck("scatter: three dots",countColor(oDots,"#4e79a7") > 40 and countColor(oDots,"#4e79a7") < 400,1)
oPie = new JChart(400,240)
oPie.pie(["a","b","c"],[25,50,25])
nA = countColor(oPie,"#4e79a7")
nB = countColor(oPie,"#f28e2b")
nC = countColor(oPie,"#e15759")
jtCheck("pie: the middle slice is twice as large",fabs(nB / (nA + nC) - 1) < 0.08,1)
jtCheck("pie: equal slices are equal",fabs(nA - nC) < nA / 10,1)
cFile = currentdir() + "/_chart.png"
oPie.save(cFile)
jtCheck("save",fexists(cFile),1)
remove(cFile)
jtSummary()

# how many pixels of the chart have the color
func countColor oChart, cColor
	nWanted = 0 + dec(substr(cColor,"#",""))
	cBytes = oChart.canvas().getPixels(0,0,oChart.canvas().width(),oChart.canvas().height())
	nCount = 0
	nWantR = floor(nWanted / 65536)
	nWantG = floor(nWanted / 256) % 256
	nWantB = nWanted % 256
	for nAt = 1 to len(cBytes) step 3
		if ascii(cBytes[nAt]) = nWantR and ascii(cBytes[nAt + 1]) = nWantG and ascii(cBytes[nAt + 2]) = nWantB
			nCount++
		ok
	next
	return nCount
