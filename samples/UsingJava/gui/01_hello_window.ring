# A window with a label and a button (Swing). The button's listener is a Ring function.
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"java.awt"
}

jGui()                                      # the calls of Ring run on the event thread of Swing

nClicks = 0

oFrame = new JFrame("Hello from Ring")
oFrame.setDefaultCloseOperation(2)          # DISPOSE_ON_CLOSE: jMainLoop() ends when the window is closed
oFrame.setSize([320,160])
oFrame.setLocationRelativeTo(NULL)

oLabel  = new JLabel("Press the button")
oLabel.setHorizontalAlignment(0)            # CENTER
oButton = new JButton("Click me")
oButton.addActionListener(jCallback("onClick"))

oFrame.add([oLabel,"Center"])
oFrame.add([oButton,"South"])
oFrame.setVisible(true)

jAutoClose()
jMainLoop()
? "clicks: " + nClicks

func onClick aArgs
	nClicks++
	oLabel.setText("Clicked " + nClicks + " time(s)")
