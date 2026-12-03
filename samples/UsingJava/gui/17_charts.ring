# JChart: a bar chart, a line chart, a scatter plot and a pie, one on each tab. The data are lists; JChart draws the axes, the grid and the legend.
load "java.ring"

aMonths = ["Jan","Feb","Mar","Apr","May","Jun"]

oBars = new JChart(520,320)
oBars.title("Sales by month").axisTitles("Month","Units").showValues(true)
oBars.bars(aMonths,[ ["2025",[120,150,90,180,210,160]], ["2026",[140,170,130,200,190,240]] ])

oLines = new JChart(520,320)
oLines.title("Temperature").axisTitles("Month","Degrees")
oLines.lines(aMonths,[ ["Cairo",[14,16,19,24,28,31]], ["London",[5,5,8,11,15,18]], ["Moscow",[-6,-5,0,8,15,19]] ])

aPoints = []
for n = 1 to 40
	aPoints + [n / 4,sin(n / 4) * 3 + n / 5]
next
oScatter = new JChart(520,320)
oScatter.title("A sine wave and a slope")
oScatter.scatter([ ["sin(x) * 3 + x / 5",aPoints] ])

oPie = new JChart(520,320)
oPie.title("Where the time goes").showValues(true)
oPie.pie(["Work","Sleep","Meals","Travel","Free"],[8,7,2,1.5,5.5])

oWin = jWindow("Charts",560,400)
oTabs = new JTabbedPane
oTabs.addTab(["Bars",oBars.component()])
oTabs.addTab(["Lines",oLines.component()])
oTabs.addTab(["Scatter",oScatter.component()])
oTabs.addTab(["Pie",oPie.component()])
oWin.add([oTabs,"Center"])
jShow(oWin)
jAutoClose()
jMainLoop()
