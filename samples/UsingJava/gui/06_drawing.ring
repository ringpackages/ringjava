# Drawing with Java2D into an image and showing it in a label
load "../../../bin/load/java.ring"
using {
	"javax.swing"
	"java.awt"
	"java.awt.image"
}

jGui()

nW = 360
nH = 240
oImage = (new BufferedImage).@New([nW,nH,1])             # TYPE_INT_RGB
g = oImage.createGraphics()
g.setRenderingHint(jGetStatic("java.awt.RenderingHints","KEY_ANTIALIASING"),jGetStatic("java.awt.RenderingHints","VALUE_ANTIALIAS_ON"))
g.setColor(jColor(250,250,240))
g.fillRect(0,0,nW,nH)
for i = 0 to 11
	g.setColor(jColor(30 + i * 18,100,230 - i * 15))
	g.fillOval(20 + i * 22,30 + (i % 4) * 40,60,60)
next
g.setColor(jColor(40,40,40))
g.setFont((new Font).@New(["SansSerif",1,22]))
g.drawString("Java2D from Ring",90,200)
g.dispose()

oFrame = new JFrame("Drawing")
oFrame.setDefaultCloseOperation(2)
oFrame.add(new JLabel(new ImageIcon(oImage)))
oFrame.pack()
oFrame.setLocationRelativeTo(NULL)
oFrame.setVisible(true)

jAutoClose()
jMainLoop()
