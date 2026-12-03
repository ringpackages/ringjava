# A clock: a Swing timer calls a Ring function every second
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"java.awt"
	"java.time"
	"java.time.format"
}

jGui()

oFrame = new JFrame("Clock")
oFrame.setDefaultCloseOperation(2)
oLabel = new JLabel("--:--:--")
oLabel.setHorizontalAlignment(0)
oLabel.setFont((new Font).@New(["Monospaced",1,48]))
oFrame.add(oLabel)
oFrame.setSize([320,120])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oFormat = jStatic("java.time.format.DateTimeFormatter","ofPattern",["HH:mm:ss"])
tick(NULL)
oTimer = jTimer(1000,"tick")
oTimer.start()

jAutoClose()
jMainLoop()
oTimer.stop()

func tick aArgs
	oLabel.setText(jStatic("java.time.LocalTime","now",[]).format(oFormat))
