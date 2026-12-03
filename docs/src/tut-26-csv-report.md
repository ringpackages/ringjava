---
title: "A CSV report"
lead: Java reads and writes the files, jQuery groups and totals the rows.
---

## What you will learn

- writing and reading a text file with `java.nio.file.Files`,
- turning lines into rows (a list of lists),
- `sum`, `sortByDesc`, `first` and `groupBy` of `jQuery` on the rows,
- writing a report and cleaning up.

## The program

{{file:samples/UsingJava/tutorials/ch26_csv_report.ring}}

{{output:samples/UsingJava/tutorials/ch26_csv_report.ring}}

## How it works

`Files.readAllLines` gives a Java list that `toList()` turns into a Ring list of texts. Each line is split at the commas and the numbers are converted with `0 + text`. After that everything is Ring: `groupBy("x[1]")` gives `[region, rows]` pairs and the `map` that follows totals each group with a second `jQuery`. Java writes the report again with `Files.writeString`.

## Exercises

1. Add the average price of each product.
2. Write the report as a CSV file too.
3. Read a file that has a header line you did not expect and show a clear error.

## Next

[Images](tut-27-images.html)
