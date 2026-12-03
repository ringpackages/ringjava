---
title: Charts and drawing
lead: JChart draws bar, line, scatter and pie charts on a JCanvas, and the shapes of JCanvas draw anything else.
---

`JChart` makes a chart from lists: it draws the axes, the grid, the labels, the legend and the title. The chart is a `JCanvas` (see [Window builders](builders.html)), so you can draw more on it, save it as a picture, or put it in a window.

```ring
load "java.ring"

oChart = new JChart(520,320)
oChart.title("Sales by month").axisTitles("Month","Units")
oChart.bars(["Jan","Feb","Mar"],[ ["2025",[120,150,90]], ["2026",[140,170,130]] ])

oWin = jWindow("Sales",560,400)
oWin.add([oChart.component(),"Center"])
jShow(oWin)
jMainLoop()
```

A series is `[name, values]`. For one series the list of values is enough: `oChart.bars(["A","B","C"],[10,20,30])`. The scale of the axis is chosen for you (1, 2 or 5 times a power of ten, about five steps, with the zero when there are bars).

| Method | Chart |
| --- | --- |
| `bars(labels, series)` | one group of bars for each label, one bar of each series in a group (negative values go under the axis) |
| `lines(labels, series)` | the values of each series joined by a line, with a dot at each value |
| `scatter(series)` | each series is `[name, [ [x,y], [x,y], ... ]]`; both axes are numbers |
| `pie(labels, values)` | a slice for each label, as large as its value, and a legend with the shares |
| `title(text)`, `axisTitles(x, y)`, `showValues(true)` | the title, the titles of the axes, the value written over each bar and in the legend of a pie |
| `canvas()`, `component()`, `save(file)` | the `JCanvas` under the chart; the Swing control; save the picture |

The methods give the chart back, so `oChart.title("A").showValues(true).bars(...)` is one statement. The colors of the series are the ten colors of `jvChartColor`; a chart with more than one series has a legend under the title.

## More shapes on JCanvas

The shapes that a chart is made of are methods of `JCanvas` too:

| Method | Meaning |
| --- | --- |
| `arc(x,y,w,h,start,sweep)`, `fillArc(...)` | an arc and a slice of the oval in the rectangle; angles in degrees, 0 at 3 o'clock, positive is counter-clockwise |
| `roundRect(x,y,w,h,arc)`, `fillRoundRect(...)` | a rectangle with round corners |
| `polygon(points)`, `fillPolygon(points)`, `polyline(points)` | points are `[ [x1,y1], [x2,y2], ... ]`; a polyline is not closed |
| `textWidth(text)`, `textHeight()` | the size of a text in the current font, to center or align it |

## Drawing pixel by pixel

`setPixels` draws a picture that a formula makes (see [Window builders](builders.html)); `16_julia.ring` draws a Julia set while the mouse moves over a small Mandelbrot picture, 43,000 pixels in about 120 milliseconds of Ring and 3 of Java.

{{source:samples/UsingJava/gui/16_julia.ring}}

## Chart sample

`17_charts.ring` shows the four kinds of chart in a tabbed window.

{{source:samples/UsingJava/gui/17_charts.ring}}
