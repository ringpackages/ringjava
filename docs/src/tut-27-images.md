---
title: "Images"
lead: Draw a picture in memory, change it with a Java2D operation, save it as a PNG file and read it back.
---

## What you will learn

- `BufferedImage` and `createGraphics()`,
- the colour of a pixel as a number,
- `RescaleOp`: one call changes the whole picture,
- `ImageIO.write` and `ImageIO.read`.

## The program

{{file:samples/UsingJava/tutorials/ch27_images.ring}}

{{output:samples/UsingJava/tutorials/ch27_images.ring}}

## How it works

Every call from Ring to Java has a cost, so a loop over thousands of pixels is slow. Use an operation of Java2D (`RescaleOp`, `ColorConvertOp`, `drawImage` with another size) for the whole picture, and a loop only for the few pixels you need. The application *ImageViewer* uses the same operations behind its buttons.

## Exercises

1. Make the picture gray with `ColorConvertOp`.
2. Draw a text with `drawString` and save the picture as a JPEG.
3. Make a thumbnail of half the size with `drawImage`.

## Next

[A JSON API](tut-28-json-api.html)
