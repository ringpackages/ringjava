# A unit converter: lengths, weights and temperatures. A combo box chooses the kind, two combos the units.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.event"
}

# [name, [unit, factor to the base unit]...]; temperatures are a special case
aKinds = [
	["Length",[["meter",1],["kilometer",1000],["centimeter",0.01],["mile",1609.344],["foot",0.3048],["inch",0.0254]]],
	["Weight",[["kilogram",1],["gram",0.001],["pound",0.45359237],["ounce",0.028349523]]],
	["Temperature",[["Celsius",1],["Fahrenheit",1],["Kelvin",1]]]
]

oFrame = new JFrame("Unit converter")
oFrame.setDefaultCloseOperation(2)
oFrame.setLayout(new GridLayout)
oPanel = new JPanel((new GridLayout).@New([5,2,8,8]))
oPanel.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[12,12,12,12]))
oKind = new JComboBox
for aKind in aKinds
	oKind.addItem(aKind[1])
next
oFrom = new JComboBox
oTo = new JComboBox
oValue = new JTextField("1")
oResult = new JLabel("")
oResult.setFont((new Font).@New(["SansSerif",1,16]))
oPanel.add(new JLabel("Kind"))
oPanel.add(oKind)
oPanel.add(new JLabel("From"))
oPanel.add(oFrom)
oPanel.add(new JLabel("To"))
oPanel.add(oTo)
oPanel.add(new JLabel("Value"))
oPanel.add(oValue)
oPanel.add(new JLabel("Result"))
oPanel.add(oResult)
oFrame.add(oPanel)
oFrame.setSize([360,260])
oFrame.setLocationRelativeTo(NULL)

oKind.addActionListener("onKind")
oFrom.addActionListener("onConvert")
oTo.addActionListener("onConvert")
oValue.addActionListener("onConvert")
oValue.getDocument().addDocumentListener("onConvert")
oFrame.setVisible(true)
onKind(NULL)
jAutoClose()
jMainLoop()

func onKind aArgs
	nKind = oKind.getSelectedIndex() + 1
	oFrom.removeAllItems()
	oTo.removeAllItems()
	for aUnit in aKinds[nKind][2]
		oFrom.addItem(aUnit[1])
		oTo.addItem(aUnit[1])
	next
	oTo.setSelectedIndex(1)
	onConvert(NULL)

func onConvert aArgs
	nKind = oKind.getSelectedIndex() + 1
	nFrom = oFrom.getSelectedIndex() + 1
	nTo = oTo.getSelectedIndex() + 1
	if nFrom < 1 or nTo < 1
		return
	ok
	cText = trim(oValue.getText(NULL))
	if not isNumeric(cText)
		oResult.setText("-")
		return
	ok
	nValue = 0 + cText
	if nKind = 3
		nResult = convertTemperature(nValue,nFrom,nTo)
	else
		aUnits = aKinds[nKind][2]
		nResult = nValue * aUnits[nFrom][2] / aUnits[nTo][2]
	ok
	oResult.setText(nice(floor(nResult * 10000 + 0.5) / 10000))

# a number as text with up to four decimals and no zeros at the end
func nice nNumber
	decimals(4)
	cText = "" + nNumber
	if substr(cText,".")
		while right(cText,1) = "0"
			cText = left(cText,len(cText) - 1)
		end
		if right(cText,1) = "."
			cText = left(cText,len(cText) - 1)
		ok
	ok
	return cText

# a number as text: an optional minus, digits and at most one point
func isNumeric cText
	nPoints = 0
	if cText = ""
		return false
	ok
	for nI = 1 to len(cText)
		cChar = cText[nI]
		if cChar = "."
			nPoints++
		but not (isdigit(cChar) or (cChar = "-" and nI = 1 and len(cText) > 1))
			return false
		ok
	next
	return nPoints <= 1 and cText != "." and cText != "-"

# 1 = Celsius, 2 = Fahrenheit, 3 = Kelvin: through Celsius
func convertTemperature nValue,nFrom,nTo
	nCelsius = nValue
	if nFrom = 2
		nCelsius = (nValue - 32) * 5 / 9
	but nFrom = 3
		nCelsius = nValue - 273.15
	ok
	if nTo = 2
		return nCelsius * 9 / 5 + 32
	but nTo = 3
		return nCelsius + 273.15
	ok
	return nCelsius

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oValue.setText("100")
	aChecks + ["100 metres in kilometres",oResult.getText(),"0.1"]
	oValue.setText("x")
	aChecks + ["not a number",oResult.getText(),"-"]
	oKind.setSelectedIndex(2)
	oValue.setText("100")
	oTo.setSelectedIndex(1)
	aChecks + ["100 degrees Celsius in Fahrenheit",oResult.getText(),"212"]
	return aChecks
