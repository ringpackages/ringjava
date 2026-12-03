# BMI calculator with a history: metric or imperial units.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

oFrame = new JFrame("BMI calculator")
oFrame.setDefaultCloseOperation(2)
oUnits = jCombo(["Metric (kg, cm)","Imperial (lb, in)"],"onUnits")
oWeightLabel = new JLabel("Weight (kg)")
oHeightLabel = new JLabel("Height (cm)")
oWeight = new JTextField("")
oHeight = new JTextField("")
oCalc = new JButton("Calculate")
oClear = new JButton("Clear history")
oCalc.addActionListener("onCalculate")
oClear.addActionListener("onClear")
oForm = new JPanel((new GridLayout).@New([4,2,8,8]))
oForm.add(new JLabel("Units"))
oForm.add(oUnits)
oForm.add(oWeightLabel)
oForm.add(oWeight)
oForm.add(oHeightLabel)
oForm.add(oHeight)
oForm.add(oCalc)
oForm.add(oClear)
oBmi = new JLabel(" ")
oBmi.setFont((new Font).@New(["SansSerif",1,18]))
oCategory = new JLabel(" ")
oHistory = new DefaultListModel
oList = new JList(oHistory)
oResults = new JPanel((new GridLayout).@New([2,1,0,0]))
oResults.add(oBmi)
oResults.add(oCategory)
oTop = new JPanel(new BorderLayout)
oTop.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[10,10,10,10]))
oTop.add([oForm,"North"])
oTop.add([oResults,"Center"])
oFrame.add([oTop,"North"])
oFrame.add([new JScrollPane(oList),"Center"])
oFrame.setSize([360,420])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
jAutoClose()
jMainLoop()

# a number with one decimal: 22.9, and 31.0 not 31
func oneDecimal nValue
	nTenths = floor(nValue * 10 + 0.5)
	return "" + floor(nTenths / 10) + "." + floor(nTenths % 10)

func bmi nKilograms, nMeters
	return nKilograms / (nMeters * nMeters)

func category nBmi
	if nBmi < 18.5
		return "Underweight"
	but nBmi < 25
		return "Normal weight"
	but nBmi < 30
		return "Overweight"
	ok
	return "Obese"

func onUnits aArgs
	if oUnits.getSelectedIndex() = 0
		oWeightLabel.setText("Weight (kg)")
		oHeightLabel.setText("Height (cm)")
	else
		oWeightLabel.setText("Weight (lb)")
		oHeightLabel.setText("Height (in)")
	ok

func onClear aArgs
	oHistory.clear()

func onCalculate aArgs
	nWeight = number(oWeight.getText(NULL))
	nHeight = number(oHeight.getText(NULL))
	if nWeight <= 0 or nHeight <= 0
		oBmi.setText("Enter a weight and a height")
		oCategory.setText(" ")
		return
	but oUnits.getSelectedIndex() = 0
		nKilograms = nWeight
		nMeters = nHeight / 100
	else
		nKilograms = nWeight * 0.45359237
		nMeters = nHeight * 0.0254
	ok
	nValue = bmi(nKilograms,nMeters)
	oBmi.setText("BMI " + oneDecimal(nValue))
	oCategory.setText(category(nValue))
	oHistory.insertElementAt(oBmi.getText() + " - " + oCategory.getText(),0)

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oWeight.setText("70")
	oHeight.setText("175")
	oCalc.doClick(NULL)
	aChecks + ["70 kg, 175 cm",oBmi.getText(),"BMI 22.9"]
	aChecks + ["the category",oCategory.getText(),"Normal weight"]
	oUnits.setSelectedIndex(1)
	aChecks + ["imperial labels",oWeightLabel.getText(),"Weight (lb)"]
	oWeight.setText("220")
	oHeight.setText("70")
	oCalc.doClick(NULL)
	aChecks + ["220 lb, 70 in",oBmi.getText(),"BMI 31.6"]
	aChecks + ["obese",oCategory.getText(),"Obese"]
	aChecks + ["two lines in the history",oHistory.getSize(),2]
	aChecks + ["the newest line is first",left(oHistory.getElementAt(0),8),"BMI 31.6"]
	aChecks + ["underweight",category(17),"Underweight"]
	aChecks + ["overweight",category(27),"Overweight"]
	oWeight.setText("")
	oCalc.doClick(NULL)
	aChecks + ["empty input",oBmi.getText(),"Enter a weight and a height"]
	oClear.doClick(NULL)
	aChecks + ["clear history",oHistory.getSize(),0]
	return aChecks
