# Temperature converter: type in any box and the other two follow.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

lUpdating = false

oFrame = new JFrame("Temperature converter")
oFrame.setDefaultCloseOperation(2)
oCelsius = new JTextField("")
oFahrenheit = new JTextField("")
oKelvin = new JTextField("")
oForm = new JPanel((new GridLayout).@New([3,2,8,8]))
oForm.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[14,14,14,14]))
oForm.add(new JLabel("Celsius"))
oForm.add(oCelsius)
oForm.add(new JLabel("Fahrenheit"))
oForm.add(oFahrenheit)
oForm.add(new JLabel("Kelvin"))
oForm.add(oKelvin)
oCelsius.addKeyListener(jCallback("fromCelsius()"))
oFahrenheit.addKeyListener(jCallback("fromFahrenheit()"))
oKelvin.addKeyListener(jCallback("fromKelvin()"))
oFrame.add([oForm,"Center"])
oFrame.setSize([340,190])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oCelsius.setText("20")
fromCelsius()
jAutoClose()
jMainLoop()

func isValidNumber cText
	cText = trim(cText)
	if cText = "" or cText = "-" or cText = "."
		return false
	ok
	cDigits = substr(substr(cText,"-",""),".","")
	for x = 1 to len(cDigits)
		if not isdigit(cDigits[x])
			return false
		ok
	next
	return true

# a number with at most two decimals: 68 not 68.00
func formatNumber nValue
	cText = string(floor(nValue * 100 + 0.5) / 100)
	if substr(cText,".")
		while right(cText,1) = "0"
			cText = left(cText,len(cText) - 1)
		end
		if right(cText,1) = "."
			cText = left(cText,len(cText) - 1)
		ok
	ok
	return cText

func show oBox, nValue
	oBox.setText(formatNumber(nValue))

func fromCelsius
	if not isValidNumber(oCelsius.getText(NULL))
		return
	ok
	nValue = number(oCelsius.getText(NULL))
	show(oFahrenheit,nValue * 9 / 5 + 32)
	show(oKelvin,nValue + 273.15)

func fromFahrenheit
	if not isValidNumber(oFahrenheit.getText(NULL))
		return
	ok
	nValue = (number(oFahrenheit.getText(NULL)) - 32) * 5 / 9
	show(oCelsius,nValue)
	show(oKelvin,nValue + 273.15)

func fromKelvin
	if not isValidNumber(oKelvin.getText(NULL))
		return
	ok
	nValue = number(oKelvin.getText(NULL)) - 273.15
	show(oCelsius,nValue)
	show(oFahrenheit,nValue * 9 / 5 + 32)

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["20 C in F",oFahrenheit.getText(NULL),"68"]
	aChecks + ["20 C in K",oKelvin.getText(NULL),"293.15"]
	oFahrenheit.setText("212")
	fromFahrenheit()
	aChecks + ["212 F in C",oCelsius.getText(NULL),"100"]
	aChecks + ["212 F in K",oKelvin.getText(NULL),"373.15"]
	oKelvin.setText("0")
	fromKelvin()
	aChecks + ["0 K in C",oCelsius.getText(NULL),"-273.15"]
	oCelsius.setText("-")
	fromCelsius()
	aChecks + ["half a number changes nothing",oKelvin.getText(NULL),"0"]
	aChecks + ["valid number",isValidNumber("-12.5"),true]
	aChecks + ["invalid number",isValidNumber("12a"),false]
	return aChecks
