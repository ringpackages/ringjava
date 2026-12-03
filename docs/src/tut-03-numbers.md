---
title: "Numbers"
lead: Ring numbers are doubles. Java has int, long, double, BigDecimal and BigInteger. This lesson shows how they meet.
---

## What you will learn

- how a Ring number goes where Java wants `int`, `long` or `double`,
- the limits of the types and `jLong` for a Java `long`,
- parsing and formatting numbers,
- exact money with `BigDecimal`, and `BigInteger` without a limit.

## The program

{{file:samples/UsingJava/tutorials/ch03_numbers.ring}}

{{output:samples/UsingJava/tutorials/ch03_numbers.ring}}

## How it works

A Ring number is a double. The bridge converts it to the type that the Java method wants, if it fits. A double is exact for whole numbers up to 9,007,199,254,740,992; for a larger Java `long` use `jLong(text)`.

Never keep money in a double: `0.1 + 0.2` is not `0.3`. `BigDecimal` holds decimal numbers exactly, and `BigInteger` has no upper limit (30 factorial fits). `String.format("%,.2f", x)` and `DecimalFormat` write numbers for people.

## Exercises

1. Print 50 factorial with `BigInteger`.
2. Show that `0.1 + 0.2` differs from `0.3` in Ring and is equal with `BigDecimal`.
3. Print `Integer.MAX_VALUE + 1` as a `long`.

## Next

[Collections and streams](tut-04-collections.html)
