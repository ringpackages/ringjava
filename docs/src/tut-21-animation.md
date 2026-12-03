---
title: "Animation"
lead: A timer calls a Ring function that draws the next picture.
---

## What you will learn

- `jTimer(ms, "function")`,
- drawing a frame on an image and repainting a label,
- keeping the state of the animation in global variables.

## The program

{{file:samples/UsingJava/tutorials/ch21_animation.ring}}

![A frame of the animation](img/shots/tut-ch21_animation.png "ch21_animation.ring")

## How it works

The timer runs the function every few milliseconds on the Ring thread. The function changes the variables, draws on the image and calls `repaint`. The applications in the next chapter use the same idea.

## Exercises

1. Make the ball faster when you click.
2. Add a second ball.
3. Stop the timer with a button.

## Next

[Applications](applications.html)
