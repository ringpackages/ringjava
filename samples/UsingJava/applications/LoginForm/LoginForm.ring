# Login form: validation, a SHA-256 hash of the password and a limit of three attempts.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

# the "database": user name -> SHA-256 hash of the password
aUsers = []
nAttempts = 0

oFrame = new JFrame("Sign in")
oFrame.setDefaultCloseOperation(2)
oUser = new JTextField("")
oPassword = new JPasswordField("")
oShow = new JCheckBox("Show password")
oSignIn = new JButton("Sign in")
oRegister = new JButton("Register")
oMessage = new JLabel(" ")
oShow.addActionListener("onShow")
oSignIn.addActionListener("onSignIn")
oRegister.addActionListener("onRegister")
oForm = new JPanel((new GridLayout).@New([4,2,8,8]))
oForm.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[14,14,4,14]))
oForm.add(new JLabel("User name"))
oForm.add(oUser)
oForm.add(new JLabel("Password"))
oForm.add(oPassword)
oForm.add(new JLabel(""))
oForm.add(oShow)
oForm.add(oSignIn)
oForm.add(oRegister)
oMessage.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[4,14,10,14]))
oFrame.add([oForm,"Center"])
oFrame.add([oMessage,"South"])
oFrame.getRootPane().setDefaultButton(oSignIn)
oFrame.setSize([380,240])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
register("admin","secret")
jAutoClose()
jMainLoop()

# the SHA-256 hash of a text, in hexadecimal
func hashOf cPassword
	oDigest = jStatic("java.security.MessageDigest","getInstance",["SHA-256"])
	oBytes = oDigest.digest(cPassword)
	cHex = ""
	for nPos = 1 to len(oBytes)          # a byte[] arrives as a Ring text of raw bytes
		nByte = ascii(oBytes[nPos])
		cPair = lower(hex(nByte))
		if len(cPair) < 2
			cPair = "0" + cPair
		ok
		cHex += cPair
	next
	return cHex

func register cName, cPassword
	for aUser in aUsers
		if aUser[1] = lower(cName)
			return false
		ok
	next
	aUsers + [lower(cName),hashOf(cPassword)]
	return true

func checkLogin cName, cPassword
	for aUser in aUsers
		if aUser[1] = lower(cName) and aUser[2] = hashOf(cPassword)
			return true
		ok
	next
	return false

func onShow aArgs
	if oShow.isSelected()
		oPassword.setEchoChar(0)
	else
		oPassword.setEchoChar(jChar("*"))
	ok

func passwordText
	return oPassword.getText(NULL)

# true when the fields are filled; an empty field gets a red border
func validate
	lValid = true
	for aField in [[oUser,trim(oUser.getText(NULL))],[oPassword,passwordText()]]
		if aField[2] = ""
			aField[1].setBorder(jStatic("javax.swing.BorderFactory","createLineBorder",[jColor(220,0,0)]))
			lValid = false
		else
			aField[1].setBorder(jStatic("javax.swing.BorderFactory","createLineBorder",[jColor(150,150,150)]))
		ok
	next
	return lValid

func onSignIn aArgs
	signIn()

func signIn
	if not validate()
		oMessage.setForeground(jColor(178,34,34))
		oMessage.setText("Please fill in both fields")
		return
	ok
	nAttempts++
	if checkLogin(oUser.getText(NULL),passwordText())
		oMessage.setForeground(jColor(0,100,0))
		oMessage.setText("Welcome, " + oUser.getText(NULL) + "!")
		nAttempts = 0
	else
		oMessage.setForeground(jColor(178,34,34))
		oMessage.setText("Wrong user name or password (attempt " + nAttempts + " of 3)")
		if nAttempts >= 3
			oSignIn.setEnabled(false)
			oMessage.setText("Too many attempts: sign in is disabled")
		ok
	ok

func onRegister aArgs
	if validate()
		if register(oUser.getText(NULL),passwordText())
			oMessage.setForeground(jColor(0,100,0))
			oMessage.setText("User " + oUser.getText(NULL) + " created")
		else
			oMessage.setForeground(jColor(178,34,34))
			oMessage.setText("That user name is taken")
		ok
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["the SHA-256 of abc",hashOf("abc"),"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"]
	aChecks + ["the admin exists",checkLogin("ADMIN","secret"),true]
	aChecks + ["a wrong password",checkLogin("admin","nope"),false]
	oSignIn.doClick(NULL)
	aChecks + ["empty fields",oMessage.getText(),"Please fill in both fields"]
	oUser.setText("admin")
	oPassword.setText("secret")
	oSignIn.doClick(NULL)
	aChecks + ["a good login",oMessage.getText(),"Welcome, admin!"]
	oPassword.setText("bad")
	oSignIn.doClick(NULL)
	aChecks + ["a bad login",left(oMessage.getText(),5),"Wrong"]
	oSignIn.doClick(NULL)
	oSignIn.doClick(NULL)
	aChecks + ["three attempts lock it",oSignIn.isEnabled(),false]
	oUser.setText("Ann")
	oPassword.setText("pw")
	oRegister.doClick(NULL)
	aChecks + ["register",oMessage.getText(),"User Ann created"]
	oRegister.doClick(NULL)
	aChecks + ["a name that is taken",oMessage.getText(),"That user name is taken"]
	aChecks + ["the new user can sign in",checkLogin("ann","pw"),true]
	return aChecks
