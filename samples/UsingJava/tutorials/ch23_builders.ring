# Tutorial 23: window builders - a form in a few lines
load "java.ring"

oWin = jWindow("Greeting",380,200)
oName = jField("",16,"onGreet")
oLanguage = jCombo(["English","Arabic","French"],"onGreet")
oLoud = jCheck("Loud",false,"onGreet")
oOutput = jLabel(" ")

oForm = jForm([
	["Name",oName],
	["Language",oLanguage],
	["",oLoud]
],8)

oWin.add([jBorder(
		jPad(jColumn([oForm,oOutput],12),12),
		NULL,
		jPad(jRow([jButton("Greet","onGreet"),jButton("Close","onClose")],8),8),
		NULL,
		NULL
	),"Center"])

jMenuBar(oWin,[
	["File",[
		["Greet","onGreet","ctrl G"],
		"-",
		["Close","onClose"]
	]]
])

jShow(oWin)
jAutoClose()
jMainLoop()

func onGreet aArgs
	aWords = ["Hello","Marhaba","Bonjour"]
	cWord = aWords[oLanguage.getSelectedIndex() + 1]
	cText = cWord + " " + oName.getText(NULL)
	if oLoud.isSelected()
		cText = upper(cText) + "!"
	ok
	oOutput.setText(cText)

func onClose aArgs
	jStopLoop()
