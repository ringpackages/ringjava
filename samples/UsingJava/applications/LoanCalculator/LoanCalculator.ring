# Loan calculator: the monthly payment, the total interest and the first year of the amortization table.
load "java.ring"

using {
	"javax.swing"
	"javax.swing.table"
	"java.awt"
}

oFrame = new JFrame("Loan calculator")
oFrame.setDefaultCloseOperation(2)
oAmount = new JTextField("20000")
oRate = new JTextField("6")
oYears = new JTextField("5")
oCalc = new JButton("Calculate")
oCalc.addActionListener("onCalculate")
oForm = new JPanel((new GridLayout).@New([4,2,6,6]))
oForm.add(new JLabel("Loan amount"))
oForm.add(oAmount)
oForm.add(new JLabel("Interest % / year"))
oForm.add(oRate)
oForm.add(new JLabel("Years"))
oForm.add(oYears)
oForm.add(new JLabel(""))
oForm.add(oCalc)
oPayment = new JLabel(" ")
oPayment.setFont((new Font).@New(["SansSerif",1,14]))
oInterest = new JLabel(" ")
oTotal = new JLabel(" ")
oSums = new JPanel((new GridLayout).@New([3,1,2,2]))
oSums.add(oPayment)
oSums.add(oInterest)
oSums.add(oTotal)
oTop = new JPanel((new GridLayout).@New([1,2,16,0]))
oTop.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[10,10,10,10]))
oTop.add(oForm)
oTop.add(oSums)
oModel = (new DefaultTableModel).@New([jArray("java.lang.String",["Month","Payment","Interest","Principal","Balance"]),0])
oTable = new JTable(oModel)
oFrame.add([oTop,"North"])
oFrame.add([new JScrollPane(oTable),"Center"])
oFrame.setSize([640,480])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
calculate()
jAutoClose()
jMainLoop()

# a number with two decimals
func money nValue
	nCents = floor(nValue * 100 + 0.5)
	cText = "" + floor(nCents / 100) + "."
	nRest = nCents % 100
	if nRest < 10
		cText += "0"
	ok
	return cText + floor(nRest)

# the monthly payment of a loan
func monthlyPayment nAmount, nYearlyRate, nYears
	nMonths = nYears * 12
	nMonthlyRate = nYearlyRate / 100 / 12
	if nMonthlyRate = 0
		return nAmount / nMonths
	ok
	return nAmount * nMonthlyRate / (1 - pow(1 + nMonthlyRate,-nMonths))

func onCalculate aArgs
	calculate()

func calculate
	nAmount = number(oAmount.getText(NULL))
	nRate = number(oRate.getText(NULL))
	nYears = number(oYears.getText(NULL))
	oModel.setRowCount(0)
	if nAmount <= 0 or nYears <= 0 or nRate < 0
		oPayment.setText("Check the input")
		oInterest.setText(" ")
		oTotal.setText(" ")
		return
	ok
	nPayment = monthlyPayment(nAmount,nRate,nYears)
	nMonths = floor(nYears * 12)
	nBalance = nAmount
	nTotalInterest = 0
	for nMonth = 1 to nMonths
		nInterestPart = nBalance * nRate / 100 / 12
		nPrincipal = nPayment - nInterestPart
		nBalance -= nPrincipal
		nTotalInterest += nInterestPart
		if nMonth <= 12
			oModel.addRow(jArray("java.lang.Object",["" + nMonth,money(nPayment),money(nInterestPart),money(nPrincipal),money(fabs(nBalance))]))
		ok
	next
	oPayment.setText("Monthly payment: " + money(nPayment))
	oInterest.setText("Total interest: " + money(nTotalInterest))
	oTotal.setText("Total paid: " + money(nAmount + nTotalInterest))

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["20000 at 6% for 5 years",oPayment.getText(),"Monthly payment: 386.66"]
	aChecks + ["total interest",oInterest.getText(),"Total interest: 3199.36"]
	aChecks + ["twelve rows",oModel.getRowCount(),12]
	aChecks + ["the first month: interest",oModel.getValueAt(0,2),"100.00"]
	oRate.setText("0")
	oAmount.setText("1200")
	oYears.setText("1")
	oCalc.doClick(NULL)
	aChecks + ["no interest",oPayment.getText(),"Monthly payment: 100.00"]
	oYears.setText("0")
	oCalc.doClick(NULL)
	aChecks + ["bad input",oPayment.getText(),"Check the input"]
	aChecks + ["and no rows",oModel.getRowCount(),0]
	aChecks + ["money rounds",money(2.005 + 0.001),"2.01"]
	return aChecks
