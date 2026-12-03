# Epoch (Unix) time converter: both directions, UTC and local time. The dates come from java.time.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

C_FORMAT = "yyyy-MM-dd HH:mm:ss"

oFrame = new JFrame("Epoch time converter")
oFrame.setDefaultCloseOperation(2)
oEpoch = new JTextField("")
oUtc = new JTextField("")
oLocal = new JTextField("")
oLocal.setEditable(false)
oToDate = new JButton("Convert")
oToEpoch = new JButton("To epoch")
oNow = new JButton("Now")
oToDate.addActionListener("onToDate")
oToEpoch.addActionListener("onToEpoch")
oNow.addActionListener("onNow")
oForm = new JPanel((new GridLayout).@New([4,3,8,8]))
oForm.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[12,12,4,12]))
oForm.add(new JLabel("Epoch (seconds)"))
oForm.add(oEpoch)
oForm.add(oToDate)
oForm.add(new JLabel("UTC date"))
oForm.add(oUtc)
oForm.add(oToEpoch)
oForm.add(new JLabel("Local time"))
oForm.add(oLocal)
oForm.add(new JLabel(""))
oForm.add(new JLabel(""))
oForm.add(oNow)
oForm.add(new JLabel(""))
oMessage = new JLabel(" ")
oMessage.setForeground(jColor(178,34,34))
oFrame.add([oForm,"Center"])
oFrame.add([oMessage,"South"])
oFrame.setSize([560,230])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
jAutoClose()
jMainLoop()

func formatter
	return jStatic("java.time.format.DateTimeFormatter","ofPattern",[C_FORMAT])

# the epoch (seconds) of a UTC date text; raises an error for invalid text
func epochOf cDateText
	oDate = jStatic("java.time.LocalDateTime","parse",[cDateText,formatter()])
	return oDate.toEpochSecond(jGetStatic("java.time.ZoneOffset","UTC"))

# [UTC text, local text] of an epoch
func datesOf nEpoch
	oInstant = jStatic("java.time.Instant","ofEpochSecond",[nEpoch])
	oUtcDate = jStatic("java.time.LocalDateTime","ofInstant",[oInstant,jGetStatic("java.time.ZoneOffset","UTC")])
	oLocalDate = jStatic("java.time.LocalDateTime","ofInstant",[oInstant,jStatic("java.time.ZoneId","systemDefault",[])])
	return [oUtcDate.format(formatter()),oLocalDate.format(formatter())]

func onToDate aArgs
	epochToDate()

func onToEpoch aArgs
	dateToEpoch()

func onNow aArgs
	showNow()

func epochToDate
	oMessage.setText(" ")
	cEpoch = trim(oEpoch.getText(NULL))
	if cEpoch = "" or not isdigit(substr(cEpoch,"-","")[1])
		oMessage.setText("Invalid epoch value")
		return
	ok
	try
		aDates = datesOf(floor(number(cEpoch)))
		oUtc.setText(aDates[1])
		oLocal.setText(aDates[2])
	catch
		oMessage.setText("Invalid epoch value")
	done

func dateToEpoch
	oMessage.setText(" ")
	try
		nEpoch = epochOf(trim(oUtc.getText(NULL)))
		oEpoch.setText("" + floor(nEpoch))
		epochToDate()
	catch
		oMessage.setText("Invalid date (use yyyy-MM-dd HH:mm:ss)")
	done

func showNow
	oEpoch.setText("" + floor(jStatic("java.time.Instant","now",[]).getEpochSecond()))
	epochToDate()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oEpoch.setText("0")
	oToDate.doClick(NULL)
	aChecks + ["the epoch 0",oUtc.getText(NULL),"1970-01-01 00:00:00"]
	aChecks + ["its local text has the format",len(oLocal.getText(NULL)),19]
	oEpoch.setText("1700000000")
	oToDate.doClick(NULL)
	aChecks + ["1.7 billion",oUtc.getText(NULL),"2023-11-14 22:13:20"]
	oEpoch.setText("")
	oUtc.setText("2000-01-01 00:00:00")
	oToEpoch.doClick(NULL)
	aChecks + ["the year 2000",oEpoch.getText(NULL),"946684800"]
	oUtc.setText("yesterday")
	oToEpoch.doClick(NULL)
	aChecks + ["a bad date",left(oMessage.getText(),12),"Invalid date"]
	oEpoch.setText("abc")
	oToDate.doClick(NULL)
	aChecks + ["a bad epoch",oMessage.getText(),"Invalid epoch value"]
	oNow.doClick(NULL)
	aChecks + ["now is after 2023",number(oEpoch.getText(NULL)) > 1700000000,true]
	return aChecks
