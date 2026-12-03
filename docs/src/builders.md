---
title: Window builders
lead: A window, the usual controls, layouts, menus and a drawing surface in one line each (libraries/javalib/swing.ring).
---

The helpers return the objects of Swing (`JFrame`, `JPanel`, `JButton` ...), so every Swing method still works on them. They load the Swing classes and switch the program to GUI mode by themselves: a program that only uses the helpers needs no `using { }`.

```ring
load "java.ring"

oWin = jWindow("Hello",320,160)
oName = jField("",16,"")
oWin.add([jBorder(
		jPad(jRow([jLabel("Name"),oName],8),12),
		NULL,
		jPad(jButton("Hello","onHello"),8),
		NULL,
		NULL
	),"Center"])
jShow(oWin)
jMainLoop()

func onHello aArgs
	jMessage("Hello " + oName.getText(),"Hello")
```

A **handler** is the name of a Ring function that gets the Java event in `aArgs` (as in `oButton.addActionListener("name")`), or `""` for none.

## Windows and controls

| Function | Meaning |
| --- | --- |
| `jWindow(title, width, height)` | a `JFrame`, centred, that closes itself (not the program) when the user closes it; size `0` leaves the size to `jPack()` |
| `jPack(oWindow)`, `jShow(oWindow)` | fit the window to its contents; show it |
| `jLabel(text)` | a label |
| `jButton(text, handler)` | a button |
| `jField(text, columns, handler)` | a text field; the handler runs on Enter |
| `jTextArea(text, rows, columns)` | a text area (put it in `jScroll()`) |
| `jCheck(text, lOn, handler)` | a check box |
| `jCombo(items, handler)` | a drop-down list of texts; the handler runs when the choice changes |
| `jListBox(items)` | a list of texts |
| `jSlider(min, max, value, handler)` | a slider; the handler runs when the value changes |

## Layouts

| Function | Meaning |
| --- | --- |
| `jRow(items, gap)` | side by side |
| `jColumn(items, gap)` | one below the other, left aligned |
| `jGrid(rows, cols, items, gap)` | equal cells; `0` rows or columns means as many as needed |
| `jForm(pairs, gap)` | a list of `[label text, control]` in two columns |
| `jBorder(center, north, south, west, east)` | the five areas of a window; `NULL` for an area that is not used |
| `jPad(item, size)` | space around a control |
| `jTitled(item, title)` | a border with a title |
| `jScroll(item)` | scroll bars |

## Menus and dialogs

`jMenuBar(oWindow, menus)` makes the menu bar from a list of `[title, items]`. An item is `[text, handler]` or `[text, handler, shortcut]` (`"ctrl O"`), and `"-"` is a separator:

```ring
jMenuBar(oWin,[
	["File",[
		["Open","onOpen","ctrl O"],
		"-",
		["Exit","onExit"]
	]]
])
```

`jOpenFile(title)` and `jSaveFile(title)` give the path chosen by the user (or `""`), and `jChooseColor(title, colour)` a Java `Color` (or `NULL`). `jMessage`, `jConfirm` and `jInput` are in [Windows and events](gui.html).

## Colours

Wherever a colour is wanted you can give a Java `Color`, `[r,g,b]`, `[r,g,b,a]`, `"#rrggbb"` or a name: `red`, `green`, `blue`, `black`, `white`, `gray`, `yellow`, `orange`, `pink`, `cyan`, `magenta`.

## JCanvas: a surface to draw on

`new JCanvas(width, height)` is a picture (a `BufferedImage` with anti-aliasing) shown in a label. Draw with the methods below, call `update()` to show the result, and add `component()` to a window. Every method gives the canvas back, so calls can be chained: `oCanvas.color("red").fillRect(10,10,50,20)`.

| Method | Meaning |
| --- | --- |
| `color(c)`, `lineWidth(n)`, `font(name, size, lBold)` | the state of the drawing |
| `clear(c)` | fill the surface (the drawing colour is kept) |
| `line(x1,y1,x2,y2)`, `rect(x,y,w,h)`, `fillRect(...)`, `oval(...)`, `fillOval(...)` | shapes |
| `text(text, x, y)` | a text with its base line at `y` |
| `arc`, `fillArc`, `roundRect`, `fillRoundRect`, `polygon`, `fillPolygon`, `polyline`, `textWidth`, `textHeight` | more shapes and the size of a text (see [Charts and drawing](charts.html)) |
| `pixel(x, y)` | the colour of a point as a number (`0xRRGGBB`) |
| `setPixel(x, y, red, green, blue)` | one pixel (parts 0 to 255): a call into Java for each pixel, about 30 microseconds |
| `setPixels(x, y, w, h, rgb)` | a rectangle of pixels from one text of 3 bytes for each pixel, row after row, in **one call** (see below) |
| `getPixels(x, y, w, h)` | a rectangle of pixels as the same kind of text |
| `loadImage(file)`, `drawImage(picture, x, y, width, height)` | load a picture file (png, jpg, gif, bmp) once, then draw it scaled to a rectangle |
| `update()` | show what has been drawn |
| `save(file)` | save the picture; the extension is the format (`png`, `jpg`, `bmp`, `gif`) |
| `onPress(h)`, `onRelease(h)`, `onMove(h)`, `onDrag(h)` | mouse handlers: a Ring function `func name nX, nY` with the position in the picture |
| `component()`, `width()`, `height()`, `finish()` | the control; the size; release the drawing resources |

### Drawing pixel by pixel

For a picture that a formula makes (a fractal, a colour wheel, a plasma), let Ring compute the colour of every pixel and give them all to `setPixels` in **one call**. A call from Ring into Java costs some microseconds, so `setPixel` for each pixel is slow: about 30 microseconds each, which is 2.3 seconds for a picture of 320 x 240 pixels. One text of 3 bytes for each pixel (`char(red) + char(green) + char(blue)`, row after row) goes to Java as it is and is copied into the picture in a single step: about 8 milliseconds for the same picture, and most of that is the text itself.

```ring
cPixels = ""                                   # 3 bytes for each pixel, row after row
for nRow = 1 to nHeight
	for nCol = 1 to nWidth
		cPixels += char(nRed) + char(nGreen) + char(nBlue)       # the colour of the pixel nCol, nRow
	next
next
oCanvas.setPixels(0,0,nWidth,nHeight,cPixels)     # the whole picture, one call
oCanvas.update()
```

Make the colour of a pixel as a text, not as a list (a list for each pixel is the slowest part of a Ring program), and look up a table (`aPalette[n]` holds the 3 bytes of a colour) instead of computing the colour again. The plasma sample does this: 76,800 pixels, 24 pictures a second, 24 ms of Ring and 1 ms of Java for each picture.

## Samples

`samples/UsingJava/gui/11_builders.ring` is an order form built with `jForm`, `jColumn`, `jBorder` and a menu; `12_canvas.ring` is a small paint program with `JCanvas`.

{{source:samples/UsingJava/gui/11_builders.ring}}

{{source:samples/UsingJava/gui/12_canvas.ring}}

## Pictures made pixel by pixel

`13_color_wheel.ring`, `14_mandelbrot.ring` (click the picture to zoom in) and `15_plasma.ring` (an animation) draw with `setPixels`. The colour wheel (90,000 pixels) takes about 0.3 seconds of Ring and 10 milliseconds of Java; the Mandelbrot set (480 x 320, with the main cardioid skipped) about 0.6 seconds and 13 milliseconds.

{{source:samples/UsingJava/gui/13_color_wheel.ring}}

{{source:samples/UsingJava/gui/14_mandelbrot.ring}}

{{source:samples/UsingJava/gui/15_plasma.ring}}
