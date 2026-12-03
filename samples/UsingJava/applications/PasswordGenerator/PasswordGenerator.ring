# A password generator: SecureRandom picks the characters, a slider the length, check boxes the kinds of characters.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
	"java.awt.datatransfer"
	"java.security"
}

oRandom = new SecureRandom

oFrame = new JFrame("Password generator")
oFrame.setDefaultCloseOperation(2)
oPanel = new JPanel
oPanel.setLayout((new BoxLayout).@New([oPanel,1]))
oPanel.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[12,12,12,12]))

oPassword = new JTextField
oPassword.setFont((new Font).@New(["Monospaced",1,18]))
oPassword.setEditable(false)
oLength = (new JSlider).@New([6,40])
oLength.setValue(16)
oLengthLabel = new JLabel("Length: 16")
oLower = new JCheckBox("Lower case letters")
oUpper = new JCheckBox("Upper case letters")
oDigits = new JCheckBox("Digits")
oSymbols = new JCheckBox("Symbols")
oLower.setSelected(true)
oUpper.setSelected(true)
oDigits.setSelected(true)
oGenerate = new JButton("Generate")
oCopy = new JButton("Copy")
oButtons = new JPanel
oButtons.add(oGenerate)
oButtons.add(oCopy)
for oItem in [oPassword,oLengthLabel,oLength,oLower,oUpper,oDigits,oSymbols,oButtons]
	oPanel.add(oItem)
next
oFrame.add(oPanel)
oFrame.setSize([380,330])
oFrame.setLocationRelativeTo(NULL)

oLength.addChangeListener("onLength")
oGenerate.addActionListener("onGenerate")
oCopy.addActionListener("onCopy")
oFrame.setVisible(true)
onGenerate(NULL)
jAutoClose()
jMainLoop()

func onLength aArgs
	oLengthLabel.setText("Length: " + oLength.getValue())

func onGenerate aArgs
	cChars = ""
	if oLower.isSelected()
		cChars += "abcdefghijklmnopqrstuvwxyz"
	ok
	if oUpper.isSelected()
		cChars += "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	ok
	if oDigits.isSelected()
		cChars += "0123456789"
	ok
	if oSymbols.isSelected()
		cChars += "!@#$%^&*()-_=+[]{};:,.?"
	ok
	if cChars = ""
		oPassword.setText("choose some characters")
		return
	ok
	cPassword = ""
	for nI = 1 to oLength.getValue()
		cPassword += cChars[1 + oRandom.nextInt(len(cChars))]
	next
	oPassword.setText(cPassword)

func onCopy aArgs
	oClipboard = jStatic("java.awt.Toolkit","getDefaultToolkit",[]).getSystemClipboard()
	oClipboard.setContents(new StringSelection(oPassword.getText(NULL)),NULL)

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the length at the start",len(oPassword.getText(NULL)),16]
	oLength.setValue(8)
	onGenerate(NULL)
	aChecks + ["a shorter password",len(oPassword.getText(NULL)),8]
	oLower.setSelected(false)
	oUpper.setSelected(false)
	onGenerate(NULL)
	cText = oPassword.getText(NULL)
	nDigits = 0
	for nI = 1 to len(cText)
		if isdigit(cText[nI])
			nDigits++
		ok
	next
	aChecks + ["digits only",nDigits,8]
	oDigits.setSelected(false)
	onGenerate(NULL)
	aChecks + ["nothing chosen",oPassword.getText(NULL),"choose some characters"]
	return aChecks
