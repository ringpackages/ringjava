# A stopwatch with laps: a Swing timer updates the time, System.nanoTime measures it.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

lRunning = false
nStart = 0
nBefore = 0

oFrame = new JFrame("Stopwatch")
oFrame.setDefaultCloseOperation(2)
oTime = new JLabel("00:00.0")
oTime.setHorizontalAlignment(0)
oTime.setFont((new Font).@New(["Monospaced",1,44]))
oStartStop = new JButton("Start")
oLap = new JButton("Lap")
oReset = new JButton("Reset")
oStartStop.addActionListener("onStartStop")
oLap.addActionListener("onLap")
oReset.addActionListener("onReset")
oButtons = new JPanel
oButtons.add(oStartStop)
oButtons.add(oLap)
oButtons.add(oReset)
oLaps = new DefaultListModel
oList = new JList(oLaps)
oFrame.add([oTime,"North"])
oFrame.add([new JScrollPane(oList),"Center"])
oFrame.add([oButtons,"South"])
oFrame.setSize([320,340])
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

oTimer = jTimer(100,"tick")
oTimer.start()
jAutoClose()
jMainLoop()
oTimer.stop()

func elapsed
	nTotal = nBefore
	if lRunning
		nTotal += (System.nanoTime() - nStart) / 1000000000
	ok
	return nTotal

func format nSeconds
	nTenths = floor(nSeconds * 10)
	nMinutes = floor(nTenths / 600)
	nWhole = floor((nTenths % 600) / 10)
	cMinutes = "" + nMinutes
	if nMinutes < 10
		cMinutes = "0" + cMinutes
	ok
	cSeconds = "" + nWhole
	if nWhole < 10
		cSeconds = "0" + cSeconds
	ok
	return cMinutes + ":" + cSeconds + "." + (nTenths % 10)

func tick aArgs
	oTime.setText(format(elapsed()))

func onStartStop aArgs
	if lRunning
		nBefore = elapsed()
		lRunning = false
		oStartStop.setText("Start")
	else
		nStart = System.nanoTime()
		lRunning = true
		oStartStop.setText("Stop")
	ok

func onLap aArgs
	if lRunning
		oLaps.addElement("Lap " + (oLaps.size() + 1) + "   " + format(elapsed()))
	ok

func onReset aArgs
	lRunning = false
	nBefore = 0
	oStartStop.setText("Start")
	oLaps.clear()
	oTime.setText("00:00.0")

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oStartStop.doClick(NULL)
	oLap.doClick(NULL)
	aChecks + ["a lap",oLaps.getSize(),1]
	oReset.doClick(NULL)
	aChecks + ["Reset clears the time",oTime.getText(),"00:00.0"]
	aChecks + ["Reset clears the laps",oLaps.getSize(),0]
	return aChecks
