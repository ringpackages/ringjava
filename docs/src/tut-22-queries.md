---
title: "Queries"
lead: jQuery filters, sorts, groups and totals a list with one chain of calls.
---

## What you will learn

- `jQuery(list)` and the operators `filter`, `map`, `sortBy`, `thenBy`, `groupBy`,
- the code of an operator: Ring text where `x` is the item, or the name of a function,
- totals: `sum`, `average`, `first`, `reduce`, `join`,
- a Java collection as the source of a query.

## The program

{{file:samples/UsingJava/tutorials/ch22_queries.ring}}

{{output:samples/UsingJava/tutorials/ch22_queries.ring}}

## How it works

Each operator gives a new query and leaves the list as it was, so a chain reads from left to right. The code of an operator is compiled once from its text; `x` is the item (and `y` the next item in `reduce`). A Java collection is copied to a Ring list at the start of the chain, one call into Java, and the rest runs in Ring. The sorts are stable, so `sortBy("x[2]").thenByDesc("x[3]")` and a sort by two keys give the same rows. See [Queries](queries.html) for every operator.

## Exercises

1. List the cities with the number of people in each.
2. Print the three youngest names, oldest first.
3. Make a query on the lines of a text file that Java reads for you.

## Next

[Window builders](tut-23-builders.html)
