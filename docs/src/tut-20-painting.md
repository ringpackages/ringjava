---
title: "Drawing and images"
lead: Java2D on a BufferedImage: shapes, text, a gradient, pixels, a PNG file and a window that shows the picture.
---

## What you will learn

- `BufferedImage` and `Graphics2D`,
- shapes, colours, a gradient, text,
- saving and reading a PNG with `ImageIO`,
- showing the picture in a `JLabel`.

## The program

{{file:samples/UsingJava/tutorials/ch20_painting.ring}}{{output:samples/UsingJava/tutorials/ch20_painting.ring}}![The picture](img/shots/tut-ch20_painting.png "ch20_painting.ring")## How it works

The origin (0,0) is the top left corner. `jColor(r,g,b)` makes a colour. A `Polygon` takes two Java arrays (`jArray("int", ...)`). The picture is first drawn on an image in memory, so it can be saved, read back and shown in a window in the same program.

## Exercises

1. Draw a face.
2. Save the picture as a JPEG.
3. Read a file and draw a frame around it.

## Next

[Animation](tut-21-animation.html)
