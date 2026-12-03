/*
	JavaLib - builders for Swing windows: a window, the usual controls, layouts and a drawing surface in one line each.

	load "java.ring"
	oWin = jWindow("Hello",360,200)
	oName = jField("",18,"")
	oWin.add([jBorder(jPad(jRow([jLabel("Name"),oName],6),10),
				NULL,jPad(jRow([jButton("Hello","onHello")],0),10),NULL,NULL),"Center"])
	jShow(oWin)
	jMainLoop()

	func onHello aArgs
		jMessage("Hello " + oName.getText(),"Hello")

	The objects are the ones of Swing (JFrame, JPanel, JButton ...), so every method of Swing can still be used on them. A handler is the name of a Ring
	function that gets the Java event in aArgs (the same as oButton.addActionListener("name")), or "" for none.

	Colours: a Java Color, [r,g,b], [r,g,b,a], "#rrggbb" or a name (red, green, blue, black, white, gray, yellow, orange, pink, cyan, magenta).
*/

# Load the Swing classes and switch the program to GUI mode (once)
func jvSwing
	if lJavaSwingReady
		return true
	ok
	lJavaSwingReady = true
	jImport("javax.swing")
	jImport("javax.swing.border")
	jImport("java.awt")
	jImport("java.awt.image")
	jImport("java.awt.event")
	if nJavaGuiKind = 0 and not lJavaGuiOff
		jGui()
	ok
	return true

# A colour from [r,g,b], [r,g,b,a], "#rrggbb", a name or a Java Color
func jvColor  j_xColor
	jvSwing()
	if islist(j_xColor)
		if len(j_xColor) = 4
			return (new Color).@New([j_xColor[1],j_xColor[2],j_xColor[3],j_xColor[4]])
		ok
		return jColor(j_xColor[1],j_xColor[2],j_xColor[3])
	ok
	if isstring(j_xColor)
		j_cName = lower(j_xColor)
		if left(j_cName,1) = "#"
			return jStatic("java.awt.Color","decode",[j_cName])
		ok
		j_aNames = [
			["red",[255,0,0]],
			["green",[0,160,0]],
			["blue",[0,0,255]],
			["black",[0,0,0]],
			["white",[255,255,255]],
			["gray",[128,128,128]],
			["yellow",[255,220,0]],
			["orange",[255,140,0]],
			["pink",[255,175,175]],
			["cyan",[0,200,220]],
			["magenta",[220,0,220]]
		]
		for j_aName in j_aNames
			if j_aName[1] = j_cName
				return jColor(j_aName[2][1],j_aName[2][2],j_aName[2][3])
			ok
		next
		raise("Java Error: unknown colour name: " + j_xColor)
	ok
	return j_xColor

# ---------------------------------------------------------------- windows

# A window (JFrame) of the given size, centred, that closes itself (not the program) when the user closes it. A size of 0 leaves it to jPack().
func jWindow  j_cTitle, j_nWidth, j_nHeight
	jvSwing()
	j_oFrame = new JFrame(j_cTitle)
	j_oFrame.setDefaultCloseOperation(2)
	if j_nWidth > 0 and j_nHeight > 0
		j_oFrame.setSize([j_nWidth,j_nHeight])
		j_oFrame.setLocationRelativeTo(NULL)
	ok
	return j_oFrame

# Fit the window to its contents and centre it
func jPack  j_oWindow
	j_oWindow.pack()
	j_oWindow.setLocationRelativeTo(NULL)
	return j_oWindow

# Show the window
func jShow  j_oWindow
	j_oWindow.setVisible(true)
	return j_oWindow

# ---------------------------------------------------------------- controls

# A label
func jLabel  j_cText
	jvSwing()
	return new JLabel(j_cText)

# A button; the handler is the name of a Ring function, or ""
func jButton  j_cText, j_cHandler
	jvSwing()
	j_oButton = new JButton(j_cText)
	if j_cHandler != ""
		j_oButton.addActionListener(j_cHandler)
	ok
	return j_oButton

# A text field with the given number of columns (the handler runs on Enter)
func jField  j_cText, j_nColumns, j_cHandler
	jvSwing()
	j_oField = (new JTextField).@New([j_cText,j_nColumns])
	if j_cHandler != ""
		j_oField.addActionListener(j_cHandler)
	ok
	return j_oField

# A text area inside a scroll pane: oArea = jTextArea("",8,30)  (the area is oScroll.getViewport().getView(), or use jTextAreaOf(oScroll))
func jTextArea  j_cText, j_nRows, j_nColumns
	jvSwing()
	return (new JTextArea).@New([j_cText,j_nRows,j_nColumns])

# A check box (lOn: selected at the start); the handler runs when it changes
func jCheck  j_cText, j_lOn, j_cHandler
	jvSwing()
	j_oCheck = new JCheckBox(j_cText)
	j_oCheck.setSelected(j_lOn)
	if j_cHandler != ""
		j_oCheck.addActionListener(j_cHandler)
	ok
	return j_oCheck

# A drop-down list of texts (the handler runs when the choice changes)
func jCombo  j_aItems, j_cHandler
	jvSwing()
	j_oModel = new DefaultComboBoxModel
	for j_cItem in j_aItems
		j_oModel.addElement(j_cItem)
	next
	j_oCombo = new JComboBox(j_oModel)
	if j_cHandler != ""
		j_oCombo.addActionListener(j_cHandler)
	ok
	return j_oCombo

# A list of texts: oList = jListBox(["a","b"]) ; oList.getSelectedValue() ; its model is oList.getModel()
func jListBox  j_aItems
	jvSwing()
	j_oModel = new DefaultListModel
	for j_cItem in j_aItems
		j_oModel.addElement(j_cItem)
	next
	return new JList(j_oModel)

# A slider (the handler runs when the value changes)
func jSlider  j_nMin, j_nMax, j_nValue, j_cHandler
	jvSwing()
	j_oSlider = (new JSlider).@New([j_nMin,j_nMax,j_nValue])
	if j_cHandler != ""
		j_oSlider.addChangeListener(j_cHandler)
	ok
	return j_oSlider

# ---------------------------------------------------------------- layouts

# The controls side by side, with a gap (in pixels) between them
func jRow  j_aItems, j_nGap
	jvSwing()
	j_oPanel = new JPanel
	j_oPanel.setLayout((new FlowLayout).@New([0,j_nGap,0]))
	for j_oItem in j_aItems
		j_oPanel.add(j_oItem)
	next
	return j_oPanel

# The controls one below the other (left aligned), with a gap between them
func jColumn  j_aItems, j_nGap
	jvSwing()
	j_oPanel = new JPanel
	j_oPanel.setLayout((new BoxLayout).@New([j_oPanel,1]))
	j_nAt = 0
	for j_oItem in j_aItems
		j_nAt++
		if j_nAt > 1 and j_nGap > 0
			j_oPanel.add(jStatic("javax.swing.Box","createVerticalStrut",[j_nGap]))
		ok
		j_oItem.setAlignmentX(0)
		j_oPanel.add(j_oItem)
	next
	return j_oPanel

# A grid of equal cells: jGrid(2,3,[...6 controls...],4) ; rows or columns 0 mean "as many as needed"
func jGrid  j_nRows, j_nCols, j_aItems, j_nGap
	jvSwing()
	j_oPanel = new JPanel
	j_oPanel.setLayout((new GridLayout).@New([j_nRows,j_nCols,j_nGap,j_nGap]))
	for j_oItem in j_aItems
		j_oPanel.add(j_oItem)
	next
	return j_oPanel

# A form: a list of [label text, control] pairs in two columns
func jForm  j_aPairs, j_nGap
	jvSwing()
	j_aCells = []
	for j_aPair in j_aPairs
		j_aCells + jLabel(j_aPair[1])
		j_aCells + j_aPair[2]
	next
	return jGrid(0,2,j_aCells,j_nGap)

# The five areas of a window: jBorder(center, north, south, west, east) (NULL or 0 for an area that is not used)
func jBorder  j_oCenter, j_oNorth, j_oSouth, j_oWest, j_oEast
	jvSwing()
	j_oPanel = new JPanel
	j_oPanel.setLayout(new BorderLayout)
	j_aAreas = [[j_oCenter,"Center"],[j_oNorth,"North"],[j_oSouth,"South"],[j_oWest,"West"],[j_oEast,"East"]]
	for j_aArea in j_aAreas
		if isobject(j_aArea[1])
			j_oPanel.add([j_aArea[1],j_aArea[2]])
		ok
	next
	return j_oPanel

# Space (in pixels) around a control
func jPad  j_oItem, j_nSize
	jvSwing()
	j_oPanel = new JPanel
	j_oPanel.setLayout(new BorderLayout)
	j_oPanel.setBorder((new EmptyBorder).@New([j_nSize,j_nSize,j_nSize,j_nSize]))
	j_oPanel.add([j_oItem,"Center"])
	return j_oPanel

# A control with a border and a title
func jTitled  j_oItem, j_cTitle
	jvSwing()
	j_oPanel = new JPanel
	j_oPanel.setLayout(new BorderLayout)
	j_oPanel.setBorder(jStatic("javax.swing.BorderFactory","createTitledBorder",[j_cTitle]))
	j_oPanel.add([j_oItem,"Center"])
	return j_oPanel

# A control with scroll bars
func jScroll  j_oItem
	jvSwing()
	return new JScrollPane(j_oItem)

# The window gets a menu bar: [["File",[["Open","onOpen","ctrl O"],"-",["Exit","onExit"]]],["Help",[["About","onAbout"]]]]
# An item is [text, handler, shortcut (optional)]; "-" is a separator.
func jMenuBar  j_oWindow, j_aMenus
	jvSwing()
	j_oBar = new JMenuBar
	for j_aMenu in j_aMenus
		j_oMenu = new JMenu(j_aMenu[1])
		for j_aItem in j_aMenu[2]
			if isstring(j_aItem)
				j_oMenu.addSeparator()
			else
				j_oMenuItem = new JMenuItem(j_aItem[1])
				if len(j_aItem) > 1 and j_aItem[2] != ""
					j_oMenuItem.addActionListener(j_aItem[2])
				ok
				if len(j_aItem) > 2
					j_oMenuItem.setAccelerator(jStatic("javax.swing.KeyStroke","getKeyStroke",[j_aItem[3]]))
				ok
				j_oMenu.add(j_oMenuItem)
			ok
		next
		j_oBar.add(j_oMenu)
	next
	j_oWindow.setJMenuBar(j_oBar)
	return j_oBar

# ---------------------------------------------------------------- dialogs

# A file chosen by the user to open: the path, or "" when the box was cancelled
func jOpenFile  j_cTitle
	jvSwing()
	j_oChooser = new JFileChooser
	j_oChooser.setDialogTitle(j_cTitle)
	if j_oChooser.showOpenDialog(NULL) = 0
		return j_oChooser.getSelectedFile().getAbsolutePath()
	ok
	return ""

# A file chosen by the user to save: the path, or "" when the box was cancelled
func jSaveFile  j_cTitle
	jvSwing()
	j_oChooser = new JFileChooser
	j_oChooser.setDialogTitle(j_cTitle)
	if j_oChooser.showSaveDialog(NULL) = 0
		return j_oChooser.getSelectedFile().getAbsolutePath()
	ok
	return ""

# A colour chosen by the user: a Java Color, or NULL when the box was cancelled
func jChooseColor  j_cTitle, j_xStart
	jvSwing()
	return jStatic("javax.swing.JColorChooser","showDialog",[jNull(),j_cTitle,jvColor(j_xStart)])

# ---------------------------------------------------------------- the drawing surface

# What a mouse handler of a canvas runs: the Ring function cFunc(nX,nY) when the Java method is one of cWanted
func jvCanvasMouse  j_cFunc, j_cWanted
	if substr("," + j_cWanted + ",","," + cJavaMethod + ",") = 0
		return false
	ok
	j_oEvent = aJavaArgs[1]
	call j_cFunc(j_oEvent.getX(),j_oEvent.getY())
	return true

# The x (nIndex 1) or y (nIndex 2) of each point of a list of points, as a list of whole numbers
func jvCanvasCoordinates  j_aPoints, j_nIndex
	j_aValues = []
	for j_aPoint in j_aPoints
		j_aValues + floor(j_aPoint[j_nIndex] + 0.5)
	next
	return j_aValues

# A surface to draw on with lines, rectangles, ovals and text. Draw, then call update() to show the picture; add component() to a window.
#
#	oCanvas = new JCanvas(400,300)
#	oCanvas.clear("white")
#	oCanvas.color("red")
#	oCanvas.fillOval(20,20,100,60)
#	oCanvas.update()
#	oWin.add([oCanvas.component(),"Center"])
#	oCanvas.onPress("onDraw")        # func onDraw nX, nY
class JCanvas

	cv_nWidth = 0
	cv_nHeight = 0
	cv_oImage = NULL
	cv_oGraphics = NULL
	cv_oLabel = NULL

	# A drawing surface of nW x nH pixels, white, with a black pen
	func init  nW, nH
		jvSwing()
		cv_nWidth = nW
		cv_nHeight = nH
		cv_oImage = (new BufferedImage).@New([nW,nH,1])
		cv_oGraphics = cv_oImage.createGraphics()
		cv_oGraphics.setRenderingHint(jGetStatic("java.awt.RenderingHints","KEY_ANTIALIASING"),jGetStatic("java.awt.RenderingHints","VALUE_ANTIALIAS_ON"))
		cv_oLabel = new JLabel(new ImageIcon(cv_oImage))
		clear("white")
		color("black")

	# The Swing control that shows the picture
	func component
		return cv_oLabel

	# The width of the picture in pixels
	func width
		return cv_nWidth

	# The height of the picture in pixels
	func height
		return cv_nHeight

	# The colour of the next shapes
	func color  xColor
		cv_oGraphics.setColor(jvColor(xColor))
		return self

	# Fill the whole surface with a colour (the drawing colour is not changed)
	func clear  xColor
		oSaved = cv_oGraphics.getColor()
		cv_oGraphics.setColor(jvColor(xColor))
		cv_oGraphics.fillRect(0,0,cv_nWidth,cv_nHeight)
		cv_oGraphics.setColor(oSaved)
		return self

	# The width of the lines
	func lineWidth  nWidthOfLine
		cv_oGraphics.setStroke((new BasicStroke).@New([nWidthOfLine]))
		return self

	# The font of the next texts: oCanvas.font("SansSerif",18,true)
	func font  cName, nSize, lBold
		nStyle = 0
		if lBold
			nStyle = 1
		ok
		cv_oGraphics.setFont((new Font).@New([cName,nStyle,nSize]))
		return self

	# A line from (nX1,nY1) to (nX2,nY2)
	func line  nX1, nY1, nX2, nY2
		cv_oGraphics.drawLine(nX1,nY1,nX2,nY2)
		return self

	# The outline of a rectangle
	func rect  nX, nY, nW, nH
		cv_oGraphics.drawRect(nX,nY,nW,nH)
		return self

	# A filled rectangle
	func fillRect  nX, nY, nW, nH
		cv_oGraphics.fillRect(nX,nY,nW,nH)
		return self

	# The outline of an oval in the rectangle
	func oval  nX, nY, nW, nH
		cv_oGraphics.drawOval(nX,nY,nW,nH)
		return self

	# A filled oval in the rectangle
	func fillOval  nX, nY, nW, nH
		cv_oGraphics.fillOval(nX,nY,nW,nH)
		return self

	# The outline of an arc of the oval in the rectangle: the start angle in degrees (0 is at 3 o'clock, positive is counter-clockwise) and the sweep
	func arc  nX, nY, nW, nH, nStart, nSweep
		cv_oGraphics.drawArc(nX,nY,nW,nH,nStart,nSweep)
		return self

	# A filled slice of the oval in the rectangle (a piece of a pie): the angles as in arc()
	func fillArc  nX, nY, nW, nH, nStart, nSweep
		cv_oGraphics.fillArc(nX,nY,nW,nH,nStart,nSweep)
		return self

	# The outline of a rectangle with round corners (nArc is the diameter of the corners)
	func roundRect  nX, nY, nW, nH, nArc
		cv_oGraphics.drawRoundRect(nX,nY,nW,nH,nArc,nArc)
		return self

	# A filled rectangle with round corners
	func fillRoundRect  nX, nY, nW, nH, nArc
		cv_oGraphics.fillRoundRect(nX,nY,nW,nH,nArc,nArc)
		return self

	# The outline of a polygon: a list of points [ [x1,y1], [x2,y2], ... ] (the last point is joined to the first one)
	func polygon  aPoints
		cv_oGraphics.drawPolygon([jArray("int",jvCanvasCoordinates(aPoints,1)),jArray("int",jvCanvasCoordinates(aPoints,2)),len(aPoints)])
		return self

	# A filled polygon
	func fillPolygon  aPoints
		cv_oGraphics.fillPolygon([jArray("int",jvCanvasCoordinates(aPoints,1)),jArray("int",jvCanvasCoordinates(aPoints,2)),len(aPoints)])
		return self

	# The lines that join the points one after the other (the last point is not joined to the first one)
	func polyline  aPoints
		cv_oGraphics.drawPolyline(jArray("int",jvCanvasCoordinates(aPoints,1)),jArray("int",jvCanvasCoordinates(aPoints,2)),len(aPoints))
		return self

	# The width of a text in pixels, in the current font
	func textWidth  cText
		return cv_oGraphics.getFontMetrics().stringWidth(cText)

	# The height of a line of text in pixels, in the current font
	func textHeight
		return cv_oGraphics.getFontMetrics().getHeight()

	# A text with its base line at nY
	func text  cText, nX, nY
		cv_oGraphics.drawString(cText,nX,nY)
		return self

	# The colour of a point as a number (0xRRGGBB)
	func pixel  nX, nY
		return cv_oImage.getRGB([nX,nY]) & 16777215

	# One pixel from its red, green and blue parts (0 to 255). For many pixels use setPixels(): every call into Java costs some microseconds
	func setPixel  nX, nY, nRed, nGreen, nBlue
		cv_oImage.setRGB([nX,nY,nRed * 65536 + nGreen * 256 + nBlue])
		return self

	# A rectangle of pixels in one call, from one text of 3 bytes for each pixel (char(red) + char(green) + char(blue)), row after row:
	# for a picture that a formula makes (a fractal, a colour wheel). 70,000 pixels take about a millisecond, setPixel() for each pixel takes seconds
	func setPixels  nX, nY, nW, nH, cRgb
		jStatic("ringjava.Pixels","set",[cv_oImage,nX,nY,nW,nH,cRgb])
		return self

	# A rectangle of pixels as one text of 3 bytes for each pixel (see setPixels)
	func getPixels  nX, nY, nW, nH
		return jStatic("ringjava.Pixels","get",[cv_oImage,nX,nY,nW,nH])

	# Load a picture file (png, jpg, gif, bmp) to draw with drawImage: oPicture = oCanvas.loadImage("wall.jpg")
	func loadImage  cFile
		return jStatic("javax.imageio.ImageIO","read",[jNew("java.io.File",[cFile])])

	# Draw a loaded picture, scaled to the rectangle: oCanvas.drawImage(oPicture,x,y,width,height)
	func drawImage  oPicture, nX, nY, nW, nH
		cv_oGraphics.drawImage([oPicture,nX,nY,nW,nH,NULL])
		return self

	# Show what has been drawn
	func update
		cv_oLabel.repaint()
		return self

	# Save the picture: oCanvas.save("picture.png")  (the format is the extension: png, jpg, bmp, gif). An error when the picture could not be written
	func save  cFile
		nDot = 0
		for nAt = len(cFile) to 1 step -1
			if cFile[nAt] = "." and nDot = 0
				nDot = nAt
			ok
			if cFile[nAt] = "/" or cFile[nAt] = "\"
				exit
			ok
		next
		cFormat = "png"
		if nDot > 0
			cFormat = lower(substr(cFile,nDot + 1))
		ok
		if not jStatic("javax.imageio.ImageIO","write",[cv_oImage,cFormat,jNew("java.io.File",[cFile])])
			raise("Java Error: the picture can not be saved as " + cFormat + " (use png, jpg, bmp or gif): " + cFile)
		ok
		return self

	# Handlers of the mouse: a Ring function with the position in the picture, func onPress nX, nY
	func onPress  cHandler
		cv_oLabel.addMouseListener(jCallback('jvCanvasMouse("' + cHandler + '","mousePressed")'))
		return self

	# The Ring function cHandler(nX, nY) runs when a mouse button is released
	func onRelease  cHandler
		cv_oLabel.addMouseListener(jCallback('jvCanvasMouse("' + cHandler + '","mouseReleased")'))
		return self

	# The Ring function cHandler(nX, nY) runs when the mouse moves
	func onMove  cHandler
		cv_oLabel.addMouseMotionListener(jCallback('jvCanvasMouse("' + cHandler + '","mouseMoved")'))
		return self

	# The Ring function cHandler(nX, nY) runs when the mouse moves with a button down
	func onDrag  cHandler
		cv_oLabel.addMouseMotionListener(jCallback('jvCanvasMouse("' + cHandler + '","mouseDragged")'))
		return self

	# Release the drawing resources (call it when the canvas is not used any more)
	func finish
		cv_oGraphics.dispose()
		return self
