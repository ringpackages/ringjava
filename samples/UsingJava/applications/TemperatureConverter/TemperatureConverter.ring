# Temperature converter: type in any box and the other two follow.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

lUpdating = false
aLast = ["","",""]		# the text that each box had when it was last converted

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

func show oBox, nBox, nValue
	oBox.setText(formatNumber(nValue))
	aLast[nBox] = oBox.getText()

# a key that does not change the text (Tab, Shift, the arrows) must not convert again: the other boxes are rounded and would overwrite what was typed
func changed nBox, cText
	if aLast[nBox] = cText
		return false
	ok
	aLast[nBox] = cText
	return true

func fromCelsius
	if not changed(1,oCelsius.getText()) or not isValidNumber(oCelsius.getText())
		return
	ok
	nValue = number(oCelsius.getText())
	show(oFahrenheit,2,nValue * 9 / 5 + 32)
	show(oKelvin,3,nValue + 273.15)

func fromFahrenheit
	if not changed(2,oFahrenheit.getText()) or not isValidNumber(oFahrenheit.getText())
		return
	ok
	nValue = (number(oFahrenheit.getText()) - 32) * 5 / 9
	show(oCelsius,1,nValue)
	show(oKelvin,3,nValue + 273.15)

func fromKelvin
	if not changed(3,oKelvin.getText()) or not isValidNumber(oKelvin.getText())
		return
	ok
	nValue = number(oKelvin.getText()) - 273.15
	show(oCelsius,1,nValue)
	show(oFahrenheit,2,nValue * 9 / 5 + 32)

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["20 C in F",oFahrenheit.getText(),"68"]
	aChecks + ["20 C in K",oKelvin.getText(),"293.15"]
	oFahrenheit.setText("212")
	fromFahrenheit()
	aChecks + ["212 F in C",oCelsius.getText(),"100"]
	aChecks + ["212 F in K",oKelvin.getText(),"373.15"]
	oKelvin.setText("0")
	fromKelvin()
	aChecks + ["0 K in C",oCelsius.getText(),"-273.15"]
	oCelsius.setText("-")
	fromCelsius()
	aChecks + ["half a number changes nothing",oKelvin.getText(),"0"]
	aChecks + ["valid number",isValidNumber("-12.5"),true]
	aChecks + ["invalid number",isValidNumber("12a"),false]
	return aChecks
