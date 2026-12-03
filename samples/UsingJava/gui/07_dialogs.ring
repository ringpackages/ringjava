# Dialogs: a message box, a question and an input box. They are modal: the Ring program waits in them, and its timers and events still run.
load "java.ring"
using {
	"javax.swing"
}

# a timer closes the dialogs by itself when RINGJAVA_AUTOCLOSE is set (the automatic run of the samples)
oTimer = NULL
if sysget("RINGJAVA_AUTOCLOSE") != ""
	oTimer = jTimer(700,"closeDialogs")
	oTimer.start()
ok

jMessage("Hello from a Java dialog","Message")
? "message closed"

lYes = jConfirm("Do you like Ring and Java together?","Question")
? "answer: " + lYes

cName = jInput("What is your name?","Input")
? "name: '" + cName + "'"

if oTimer != NULL
	oTimer.stop()
ok

func closeDialogs aArgs
	aWindows = jStatic("java.awt.Window","getWindows",[]).toList()
	for oWindow in aWindows
		if oWindow.isShowing()
			oWindow.dispose()
		ok
	next
