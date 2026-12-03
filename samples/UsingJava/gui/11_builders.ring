# A window built with the helpers of RingJava: no layout code, no classes to import
load "java.ring"

oWin = jWindow("Order",420,300)

oName = jField("",16,"")
oSize = jCombo(["Small","Medium","Large"],"onChange")
oExtra = jCheck("Extra cheese",false,"onChange")
oQuantity = jSlider(1,10,1,"onChange")
oSummary = jLabel("")

oForm = jForm([
	["Name",oName],
	["Size",oSize],
	["",oExtra],
	["Quantity",oQuantity]
],8)

oButtons = jRow([
	jButton("Order","onOrder"),
	jButton("Clear","onClear")
],8)

oWin.add([jBorder(
		jPad(jColumn([oForm,oSummary],12),12),
		NULL,
		jPad(oButtons,8),
		NULL,
		NULL
	),"Center"])

jMenuBar(oWin,[
	["File",[
		["Order","onOrder","ctrl O"],
		"-",
		["Close","onClose"]
	]]
])

onChange([])
jShow(oWin)
jAutoClose()
jMainLoop()

func onChange aArgs
	aPrices = [8,10,12]
	nPrice = aPrices[oSize.getSelectedIndex() + 1]
	if oExtra.isSelected()
		nPrice += 2
	ok
	nCount = oQuantity.getValue()
	oSummary.setText(string(nCount) + " x " + oSize.getSelectedItem() + " = " + string(nPrice * nCount))

func onOrder aArgs
	if oName.getText(NULL) = ""
		jMessage("Please type a name","Order")
		return
	ok
	jMessage("Thank you " + oName.getText(NULL) + ": " + oSummary.getText(),"Order")

func onClear aArgs
	oName.setText("")
	oQuantity.setValue(1)
	oExtra.setSelected(false)
	oSize.setSelectedIndex(0)

func onClose aArgs
	jStopLoop()
