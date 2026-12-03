---
title: "HTML with jsoup"
lead: Another package: parse a page, select with CSS selectors, change it and write it again.
---

## What you will learn

- parsing HTML text,
- CSS selectors, the same as a browser's,
- reading text and attributes,
- changing the document.

## The program

{{file:samples/UsingJava/tutorials/ch14_html.ring}}

{{output:samples/UsingJava/tutorials/ch14_html.ring}}

## How it works

`Jsoup.parse(html)` gives a `Document`. `select("li.price")` returns the elements that match a CSS selector, and `text()`, `attr("href")` read them. `text("...")` changes an element, `remove()` deletes the selected ones, and `html()` writes the document again.

## Exercises

1. List all the links of a page.
2. Add a class to every row of a table.
3. Sum a column of prices.

## Next

[Your own Java class](tut-15-own-class.html)
