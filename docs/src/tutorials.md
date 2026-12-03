---
title: Tutorials
lead: Step-by-step lessons for people who are new to Java. Each one explains the ideas, then shows a small program you can run, with its real output and screenshots.
---

## How to use the tutorials

Every tutorial has a program in the folder `samples/UsingJava/tutorials`. Read the explanation, run the program, change it, and try the **exercises** at the end. The programs are tested together with the rest of the package, so the output you see here is the output you will get.

```bash
cd samples/UsingJava/tutorials
ring ch01_first_look.ring            # a console tutorial
ring ch16_window.ring                # a window
```

A window stays open until you close it. To close it automatically after a time, set `RINGJAVA_AUTOCLOSE` to a number of milliseconds first.

> [!NOTE] The lessons about databases, JSON and HTML (12 to 14) download a package from Maven Central the first time; after that they run from the cache in `~/.ringjava/maven`. Lesson 15 compiles a Java class, so it needs a JDK.

## The lessons

| Part | Lessons |
|---|---|
| The basics | [A first look](tut-01-first-look.html), [Text](tut-02-text.html), [Numbers](tut-03-numbers.html), [Collections and streams](tut-04-collections.html), [Dates and times](tut-05-dates.html), [Files and folders](tut-06-files.html), [When things go wrong](tut-07-errors.html) |
| Java calls Ring | [Ring code that Java runs](tut-08-callbacks.html), [Threads](tut-09-threads.html) |
| Services | [HTTP](tut-10-http.html), [Hashing and encryption](tut-11-security.html), [A database](tut-12-database.html) |
| Packages | [JSON with Jackson](tut-13-json.html), [HTML with jsoup](tut-14-html.html), [Your own Java class](tut-15-own-class.html) |
| Windows | [A first window](tut-16-window.html), [Controls](tut-17-controls.html), [Layouts](tut-18-layouts.html), [Menus and dialogs](tut-19-menus-dialogs.html), [Drawing and images](tut-20-painting.html), [Animation](tut-21-animation.html) |
| Helpers | [Queries](tut-22-queries.html), [Window builders](tut-23-builders.html), [JavaDatabase](tut-24-javadatabase.html), [A web server](tut-25-webserver.html), [A CSV report](tut-26-csv-report.html), [Images](tut-27-images.html), [A JSON API](tut-28-json-api.html) |

After the tutorials, [Applications](applications.html) shows twenty-four complete programs.
