# Julian day converter: dates and Julian day numbers in both directions.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

oFrame = new JFrame("Julian day")
oFrame.setDefaultCloseOperation(2)
oToday = jStatic("java.time.LocalDate","now",[])
oYear = new JSpinner((new SpinnerNumberModel).@New([oToday.getYear(),-4713,9999,1]))
oMonth = new JSpinner((new SpinnerNumberModel).@New([oToday.getMonthValue(),1,12,1]))
oDay = new JSpinner((new SpinnerNumberModel).@New([oToday.getDayOfMonth(),1,31,1]))
oJulian = new JTextField("")
oToDate = new JButton("To date")
oToDate.addActionListener("onToDate")
oInfo = new JLabel(" ")
oInfo.setVerticalAlignment(1)
oDatePanel = new JPanel
oDatePanel.add(new JLabel("Date (year, month, day)"))
oDatePanel.add(oYear)
oDatePanel.add(oMonth)
oDatePanel.add(oDay)
oJulianPanel = new JPanel
oJulianPanel.add(new JLabel("Julian day"))
oJulian.setColumns(12)
oJulianPanel.add(oJulian)
oJulianPanel.add(oToDate)
oTop = new JPanel((new GridLayout).@New([2,1,0,0]))
oTop.add(oDatePanel)
oTop.add(oJulianPanel)
oFrame.add([oTop,"North"])
oFrame.add([oInfo,"Center"])
oFrame.setSize([480,260])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
for oSpinner in [oYear,oMonth,oDay]
	oSpinner.addChangeListener("onDate")
next
fromDate()
jAutoClose()
jMainLoop()

# Julian day number of a calendar date (at noon)
func julianDay nYear, nMonth, nDay
	nA = floor((14 - nMonth) / 12)
	nY = nYear + 4800 - nA
	nM = nMonth + 12 * nA - 3
	return nDay + floor((153 * nM + 2) / 5) + 365 * nY + floor(nY / 4) - floor(nY / 100) + floor(nY / 400) - 32045

# the calendar date of a Julian day number: [year, month, day]
func calendarDate nJulian
	nA = nJulian + 32044
	nB = floor((4 * nA + 3) / 146097)
	nC = nA - floor(146097 * nB / 4)
	nD = floor((4 * nC + 3) / 1461)
	nE = nC - floor(1461 * nD / 4)
	nM = floor((5 * nE + 2) / 153)
	nDay = nE - floor((153 * nM + 2) / 5) + 1
	nMonth = nM + 3 - 12 * floor(nM / 10)
	nYear = 100 * nB + nD - 4800 + floor(nM / 10)
	return [nYear,nMonth,nDay]

func onDate aArgs
	fromDate()

func onToDate aArgs
	fromJulian()

func fromDate
	nYear = floor(0 + oYear.getValue())
	nMonth = floor(0 + oMonth.getValue())
	nDay = floor(0 + oDay.getValue())
	try
		oDate = jStatic("java.time.LocalDate","of",[nYear,nMonth,nDay])
	catch
		oInfo.setText(" This date does not exist")
		return
	done
	nJulian = julianDay(nYear,nMonth,nDay)
	oJulian.setText("" + nJulian)
	oInfo.setText("<html>&nbsp;" + oDate.getDayOfWeek().toString() + "<br>&nbsp;Modified Julian day: " + (nJulian - 2400001) + "<br>&nbsp;Day of the year: " + oDate.getDayOfYear() + "</html>")

# a Julian day the spinners can show: digits only, from day 0 (year -4713) to the last day of year 9999
func isJulianDay cText
	if cText = "" or len(cText) > 8
		return false
	ok
	for nPos = 1 to len(cText)
		if not isdigit(cText[nPos])
			return false
		ok
	next
	return number(cText) <= julianDay(9999,12,31)

func fromJulian
	cText = trim(oJulian.getText())
	if not isJulianDay(cText)
		oInfo.setText(" Enter a whole number from 0 to " + julianDay(9999,12,31))
		return
	ok
	nJulian = number(cText)
	aDate = calendarDate(nJulian)
	oYear.setValue(aDate[1])
	oMonth.setValue(aDate[2])
	oDay.setValue(aDate[3])

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["2000-01-01 is 2451545",julianDay(2000,1,1),2451545]
	aChecks + ["and back",calendarDate(2451545)[1] * 10000 + calendarDate(2451545)[2] * 100 + calendarDate(2451545)[3],20000101]
	oYear.setValue(2024)
	oMonth.setValue(2)
	oDay.setValue(29)
	fromDate()
	aChecks + ["the text field follows the date",oJulian.getText(),"2460370"]
	aChecks + ["the weekday",substr(oInfo.getText(),"THURSDAY") > 0,true]
	aChecks + ["day of the year",substr(oInfo.getText(),"Day of the year: 60") > 0,true]
	oJulian.setText("2451545")
	oToDate.doClick()
	aChecks + ["to date: year",floor(0 + oYear.getValue()),2000]
	aChecks + ["to date: month",floor(0 + oMonth.getValue()),1]
	aChecks + ["to date: day",floor(0 + oDay.getValue()),1]
	oMonth.setValue(2)
	oDay.setValue(30)
	fromDate()
	aChecks + ["a date that does not exist",trim(oInfo.getText()),"This date does not exist"]
	for cText in ["abc","","-5","2451545.7","99999999999","1e30","12 34"]
		oJulian.setText(cText)
		oToDate.doClick()
		aChecks + ["not a Julian day: " + cText,left(trim(oInfo.getText()),14),"Enter a whole "]
	next
	aChecks + ["the date is not changed",floor(0 + oYear.getValue()),2000]
	oJulian.setText("0")
	oToDate.doClick()
	aChecks + ["day 0 is year -4713",floor(0 + oYear.getValue()),-4713]
	return aChecks
