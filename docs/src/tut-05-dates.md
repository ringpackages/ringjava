---
title: "Dates and times"
lead: The classes of java.time never change: every method gives a new object. Dates, times, formats, differences and the first Sunday of a month.
---

## What you will learn

- `LocalDate`, `LocalTime`, `LocalDateTime` and `Duration`,
- formatting and parsing with a pattern,
- the days between two dates,
- finding the first Sunday of a month.

## The program

{{file:samples/UsingJava/tutorials/ch05_dates.ring}}

{{output:samples/UsingJava/tutorials/ch05_dates.ring}}

## How it works

`LocalDate.of(2025, 1, 31)` makes a date. `plusMonths(1)` does not change it, it returns a new date (`2025-02-28`: the end of the month is respected). `DateTimeFormatter.ofPattern("dd/MM/yyyy")` formats and parses. `ChronoUnit.DAYS.between(a, b)` counts days. `TemporalAdjusters.firstInMonth(DayOfWeek.SUNDAY)` finds a weekday.

## Exercises

1. How many days until the end of this year?
2. On which weekday were you born?
3. Print the dates of every Monday in a month.

## Next

[Files and folders](tut-06-files.html)
