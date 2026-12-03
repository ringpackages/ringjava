# A color mixer: three sliders make a color; the page shows the color, its hex code and the name of the nearest basic color.
load "java.ring"

using {
	"javax.swing"
	"java.awt"
}

oFrame = new JFrame("Color mixer")
oFrame.setDefaultCloseOperation(2)
oFrame.setSize([380,300])
oFrame.setLocationRelativeTo(NULL)

oSwatch = new JPanel
oSwatch.setPreferredSize(Dimension_(380,90))
oControls = new JPanel((new GridLayout).@New([3,2,6,6]))
oControls.setBorder(jStatic("javax.swing.BorderFactory","createEmptyBorder",[10,10,10,10]))
aSliders = []
aLabels = []
for cName in ["Red","Green","Blue"]
	oLabel = new JLabel(cName + ": 0")
	oSlider = (new JSlider).@New([0,255])
	oSlider.setValue(120)
	oSlider.addChangeListener("onMix")
	aLabels + oLabel
	aSliders + oSlider
	oControls.add(oLabel)
	oControls.add(oSlider)
next
oHex = new JLabel(" ")
oHex.setHorizontalAlignment(0)
oHex.setFont((new Font).@New(["Monospaced",1,22]))
oFrame.add([oSwatch,"North"])
oFrame.add([oControls,"Center"])
oFrame.add([oHex,"South"])
oFrame.setVisible(true)
onMix(NULL)
jAutoClose()
jMainLoop()

func Dimension_ nW,nH
	return (new Dimension).@New([nW,nH])

func onMix aArgs
	nR = aSliders[1].getValue()
	nG = aSliders[2].getValue()
	nB = aSliders[3].getValue()
	oSwatch.setBackground(jColor(nR,nG,nB))
	aLabels[1].setText("Red: " + nR)
	aLabels[2].setText("Green: " + nG)
	aLabels[3].setText("Blue: " + nB)
	oHex.setText("#" + hex2(nR) + hex2(nG) + hex2(nB) + "   " + nearest(nR,nG,nB))

func hex2 nValue
	return upper(right(Integer.toHexString(256 + nValue),2))

# the nearest of the basic colors, by the distance between the numbers
func nearest nR,nG,nB
	aBasic = [["black",0,0,0],["white",255,255,255],["red",255,0,0],["green",0,160,0],["blue",0,0,255],["yellow",255,255,0],["cyan",0,255,255],["magenta",255,0,255],["gray",128,128,128],["orange",255,165,0]]
	nBest = 0
	nDistance = 999999
	for nI = 1 to len(aBasic)
		nD = pow(nR - aBasic[nI][2],2) + pow(nG - aBasic[nI][3],2) + pow(nB - aBasic[nI][4],2)
		if nD < nDistance
			nDistance = nD
			nBest = nI
		ok
	next
	return aBasic[nBest][1]

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aSliders[1].setValue(255)
	aSliders[2].setValue(0)
	aSliders[3].setValue(0)
	aChecks + ["red slider gives red",oHex.getText(),"#FF0000   red"]
	aSliders[1].setValue(255)
	aSliders[2].setValue(255)
	aSliders[3].setValue(255)
	aChecks + ["all sliders give white",oHex.getText(),"#FFFFFF   white"]
	aChecks + ["the label follows the slider",aLabels[1].getText(),"Red: 255"]
	return aChecks
