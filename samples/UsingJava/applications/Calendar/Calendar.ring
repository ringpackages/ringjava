# A calendar with date facts: a month grid of buttons; the facts come from the Java date classes (java.time).
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

aMonths = ["January","February","March","April","May","June","July","August","September","October","November","December"]
aDays = ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"]

oToday = jStatic("java.time.LocalDate","now",[])
nYear = oToday.getYear()
nMonth = oToday.getMonthValue()
nDay = oToday.getDayOfMonth()
aDayButtons = []

oFrame = new JFrame("Calendar")
oFrame.setDefaultCloseOperation(2)
oPrev = new JButton("<")
oNext = new JButton(">")
oPrev.addActionListener("onPrev")
oNext.addActionListener("onNext")
oTitle = new JLabel("")
oTitle.setHorizontalAlignment(0)
oHead = new JPanel(new BorderLayout)
oHead.add([oPrev,"West"])
oHead.add([oTitle,"Center"])
oHead.add([oNext,"East"])
oGrid = new JPanel((new GridLayout).@New([7,7,2,2]))
for cName in ["Mo","Tu","We","Th","Fr","Sa","Su"]
	oLabel = new JLabel(cName)
	oLabel.setHorizontalAlignment(0)
	oGrid.add(oLabel)
next
for nCell = 1 to 42
	oButton = new JButton("")
	oButton.setMargin((new Insets).@New([2,2,2,2]))
	oButton.addActionListener("onDay")
	aDayButtons + oButton
	oGrid.add(oButton)
next
oLeft = new JPanel(new BorderLayout)
oLeft.add([oHead,"North"])
oLeft.add([oGrid,"Center"])
oLeft.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[8,8,8,8]))
oFacts = new JLabel("")
oFacts.setVerticalAlignment(1)
oFacts.setPreferredSize((new Dimension).@New([230,260]))
oFrame.add([oLeft,"Center"])
oFrame.add([oFacts,"East"])
oFrame.setSize([560,300])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
showMonth()
jAutoClose()
jMainLoop()

func dateOf nY, nM, nD
	return jStatic("java.time.LocalDate","of",[nY,nM,nD])

# the lines of facts about a date
func factsOf nY, nM, nD
	oDate = dateOf(nY,nM,nD)
	nDayOfYear = oDate.getDayOfYear()
	nYearLength = oDate.lengthOfYear()
	oField = jGetStatic("java.time.temporal.IsoFields","WEEK_OF_WEEK_BASED_YEAR")
	cLeap = "no"
	if oDate.isLeapYear()
		cLeap = "yes"
	ok
	cText = "<html><b>" + aDays[oDate.getDayOfWeek().getValue()] + ", " + aMonths[nM] + " " + nD + ", " + nY + "</b><br><br>"
	cText += "Day of the year: " + nDayOfYear + "<br>"
	cText += "ISO week: " + oDate.callMethod("get",[oField]) + "<br>"
	cText += "Days left in the year: " + (nYearLength - nDayOfYear) + "<br>"
	cText += "Leap year: " + cLeap + "<br>"
	cText += "Days in the month: " + oDate.lengthOfMonth() + "<br>"
	cText += "Quarter: " + (floor((nM - 1) / 3) + 1) + "</html>"
	return cText

func showMonth
	oFirst = dateOf(nYear,nMonth,1)
	nStart = oFirst.getDayOfWeek().getValue()         # 1 = Monday
	nLength = oFirst.lengthOfMonth()
	if nDay > nLength
		nDay = nLength
	ok
	for nCell = 1 to 42
		nShown = nCell - nStart + 1
		if nShown >= 1 and nShown <= nLength
			aDayButtons[nCell].setText("" + nShown)
			aDayButtons[nCell].setEnabled(true)
			if nShown = nDay
				aDayButtons[nCell].setBackground(jColor(150,190,255))
			else
				aDayButtons[nCell].setBackground(jColor(255,255,255))
			ok
		else
			aDayButtons[nCell].setText("")
			aDayButtons[nCell].setEnabled(false)
			aDayButtons[nCell].setBackground(jColor(238,238,238))
		ok
	next
	oTitle.setText(aMonths[nMonth] + " " + nYear)
	oFacts.setText(factsOf(nYear,nMonth,nDay))

func moveMonth nStep
	nMonth += nStep
	if nMonth < 1
		nMonth = 12
		nYear--
	but nMonth > 12
		nMonth = 1
		nYear++
	ok
	showMonth()

func onPrev aArgs
	moveMonth(-1)

func onNext aArgs
	moveMonth(1)

func onDay aArgs
	cText = aArgs[1].getActionCommand()
	if cText != ""
		nDay = 0 + cText
		showMonth()
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	nYear = 2024
	nMonth = 2
	nDay = 29
	showMonth()
	aChecks + ["the title",oTitle.getText(),"February 2024"]
	aChecks + ["Feb 1 2024 is a Thursday: the 4th cell",aDayButtons[4].getText(),"1"]
	aChecks + ["the 29th is the last day",aDayButtons[32].getText(),"29"]
	aChecks + ["the facts: weekday",substr(oFacts.getText(),"Thursday, February 29, 2024") > 0,true]
	aChecks + ["the facts: day of the year",substr(oFacts.getText(),"Day of the year: 60") > 0,true]
	aChecks + ["the facts: leap year",substr(oFacts.getText(),"Leap year: yes") > 0,true]
	aChecks + ["the facts: ISO week",substr(oFacts.getText(),"ISO week: 9") > 0,true]
	oNext.doClick(NULL)
	aChecks + ["next month",oTitle.getText(),"March 2024"]
	oPrev.doClick(NULL)
	oPrev.doClick(NULL)
	oPrev.doClick(NULL)
	oPrev.doClick(NULL)
	aChecks + ["back over the new year",oTitle.getText(),"November 2023"]
	aDayButtons[10].doClick(NULL)
	aChecks + ["a day is chosen",nDay,8]
	return aChecks
