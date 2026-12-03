# Countdown timer with a progress bar: a Swing timer ticks every second.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

nTotal = 0		# seconds when the countdown started
nLeft = 0		# seconds left
lRunning = false

oFrame = new JFrame("Countdown")
oFrame.setDefaultCloseOperation(2)
oMinutes = new JSpinner((new SpinnerNumberModel).@New([1,0,99,1]))
oSeconds = new JSpinner((new SpinnerNumberModel).@New([0,0,59,1]))
oBar = new JPanel
oBar.add(new JLabel("Minutes"))
oBar.add(oMinutes)
oBar.add(new JLabel("Seconds"))
oBar.add(oSeconds)
oDisplay = new JLabel("01:00")
oDisplay.setFont((new Font).@New(["Monospaced",1,44]))
oDisplay.setHorizontalAlignment(0)
oProgress = (new JProgressBar).@New([0,100])
oStart = new JButton("Start")
oReset = new JButton("Reset")
oStart.addActionListener("onStart")
oReset.addActionListener("onReset")
oButtons = new JPanel
oButtons.add(oStart)
oButtons.add(oReset)
oFrame.add([oBar,"North"])
oFrame.add([oDisplay,"Center"])
oSouth = new JPanel(new BorderLayout)
oSouth.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[6,10,6,10]))
oSouth.add([oProgress,"North"])
oSouth.add([oButtons,"Center"])
oFrame.add([oSouth,"South"])
oFrame.setSize([360,280])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)
oTimer = jTimer(1000,"onTick")
jAutoClose()
jMainLoop()
oTimer.stop()

func twoDigits n
	cText = "" + floor(n)
	if len(cText) < 2
		cText = "0" + cText
	ok
	return cText

func showTime
	oDisplay.setText(twoDigits(floor(nLeft / 60)) + ":" + twoDigits(nLeft % 60))
	if nTotal > 0
		oProgress.setValue(floor((nTotal - nLeft) * 100 / nTotal))
	else
		oProgress.setValue(0)
	ok

func chosenSeconds
	return floor(0 + oMinutes.getValue()) * 60 + floor(0 + oSeconds.getValue())

func onStart aArgs
	startStop()

func startStop
	if lRunning
		lRunning = false
		oTimer.stop()
		oStart.setText("Start")
	else
		if nLeft = 0
			nTotal = chosenSeconds()
			nLeft = nTotal
		ok
		if nLeft > 0
			lRunning = true
			oTimer.start()
			oStart.setText("Pause")
		ok
	ok
	showTime()

func onReset aArgs
	resetTimer()

func resetTimer
	lRunning = false
	oTimer.stop()
	oStart.setText("Start")
	nTotal = chosenSeconds()
	nLeft = nTotal
	showTime()

func onTick aArgs
	tick()

func tick
	if nLeft > 0
		nLeft--
	ok
	showTime()
	if nLeft = 0
		lRunning = false
		oTimer.stop()
		oStart.setText("Start")
		oDisplay.setText("00:00 - time is up!")
	ok

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oTimer.stop()
	oMinutes.setValue(0)
	oSeconds.setValue(4)
	oReset.doClick(NULL)
	aChecks + ["the chosen time",oDisplay.getText(),"00:04"]
	oStart.doClick(NULL)
	aChecks + ["the button says pause",oStart.getText(),"Pause"]
	tick()
	aChecks + ["one second passed",oDisplay.getText(),"00:03"]
	aChecks + ["the bar",oProgress.getValue(),25]
	oStart.doClick(NULL)
	aChecks + ["paused",oStart.getText(),"Start"]
	oStart.doClick(NULL)
	tick()
	tick()
	tick()
	aChecks + ["time is up",left(oDisplay.getText(),5),"00:00"]
	aChecks + ["the bar is full",oProgress.getValue(),100]
	oMinutes.setValue(2)
	oSeconds.setValue(5)
	oReset.doClick(NULL)
	aChecks + ["reset to 2:05",oDisplay.getText(),"02:05"]
	oTimer.stop()
	return aChecks
