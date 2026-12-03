# An analog clock: a Swing timer draws the hands every second on a JCanvas.
load "java.ring"

using {
	"javax.swing"
}

C_CENTER = 150
C_PI = 3.14159265358979

oCanvas = new JCanvas(300,300)
oDigital = new JLabel("")
oDigital.setHorizontalAlignment(0)
oFrame = new JFrame("Analog clock")
oFrame.setDefaultCloseOperation(2)
oFrame.add([oCanvas.component(),"Center"])
oFrame.add([oDigital,"South"])
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oTimer = jTimer(1000,"tick")
tick(NULL)
oTimer.start()
jAutoClose()
jMainLoop()
oTimer.stop()

# the end of a hand: nAngle in degrees (0 = 12 o'clock, clockwise)
func handX nAngle, nLength
	return floor(C_CENTER + nLength * sin(nAngle * C_PI / 180) + 0.5)

func handY nAngle, nLength
	return floor(C_CENTER - nLength * cos(nAngle * C_PI / 180) + 0.5)

func drawClock nHour, nMinute, nSecond
	oCanvas.clear("white")
	oCanvas.color(jColor(244,241,232))
	oCanvas.fillOval(C_CENTER - 140,C_CENTER - 140,280,280)
	oCanvas.color("black")
	oCanvas.lineWidth(2)
	oCanvas.oval(C_CENTER - 140,C_CENTER - 140,280,280)
	for nMark = 0 to 59
		nAngle = nMark * 6
		if nMark % 5 = 0
			oCanvas.lineWidth(3)
			oCanvas.color("black")
			oCanvas.line(handX(nAngle,122),handY(nAngle,122),handX(nAngle,136),handY(nAngle,136))
		else
			oCanvas.lineWidth(1)
			oCanvas.color("gray")
			oCanvas.line(handX(nAngle,130),handY(nAngle,130),handX(nAngle,136),handY(nAngle,136))
		ok
	next
	nHourAngle = (nHour % 12) * 30 + nMinute * 0.5
	nMinuteAngle = nMinute * 6 + nSecond * 0.1
	nSecondAngle = nSecond * 6
	oCanvas.lineWidth(6)
	oCanvas.color("black")
	oCanvas.line(C_CENTER,C_CENTER,handX(nHourAngle,70),handY(nHourAngle,70))
	oCanvas.lineWidth(4)
	oCanvas.color("blue")
	oCanvas.line(C_CENTER,C_CENTER,handX(nMinuteAngle,105),handY(nMinuteAngle,105))
	oCanvas.lineWidth(2)
	oCanvas.color("red")
	oCanvas.line(C_CENTER,C_CENTER,handX(nSecondAngle,120),handY(nSecondAngle,120))
	oCanvas.color("black")
	oCanvas.fillOval(C_CENTER - 6,C_CENTER - 6,12,12)
	oCanvas.update()

func twoDigits n
	cText = "" + floor(n)
	if len(cText) < 2
		cText = "0" + cText
	ok
	return cText

func tick aArgs
	oNow = jStatic("java.time.LocalTime","now",[])
	showTime(oNow.getHour(),oNow.getMinute(),oNow.getSecond())

func showTime nHour, nMinute, nSecond
	drawClock(nHour,nMinute,nSecond)
	oDigital.setText(twoDigits(nHour) + ":" + twoDigits(nMinute) + ":" + twoDigits(nSecond))

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["hand at 3 o'clock x",handX(90,100),250]
	aChecks + ["hand at 3 o'clock y",handY(90,100),150]
	aChecks + ["hand at 12 o'clock y",handY(0,100),50]
	aChecks + ["two digits",twoDigits(7),"07"]
	showTime(3,15,30)
	aChecks + ["digital time",oDigital.getText(),"03:15:30"]
	return aChecks
