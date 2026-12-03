---
title: "JavaDatabase"
lead: Tables and rows without SQL: a model as data, keys made by the database, conditions with parameters, relations and a transaction.
---

## What you will learn

- the model of a database as data,
- `insert`, `byKey`, `where`, `query`, `update`, `remove`,
- `{0}` marks that become real parameters,
- relations (`children`, `parent`) and `begin`/`rollback`.

## The program

{{file:samples/UsingJava/tutorials/ch24_javadatabase.ring}}

{{output:samples/UsingJava/tutorials/ch24_javadatabase.ring}}

## How it works

`JavaDatabase` makes the tables that do not exist from the model, and every method builds a statement with parameters, so a value in a condition is never joined into the SQL text. The names of tables and columns are checked. Avoid the reserved words of SQL for a column (`Year`, `Order`, `Group`, `User`): the database refuses them. The same program works on SQLite or PostgreSQL by changing the URL and the jar. See [Databases](jdbc.html).

## Exercises

1. Add a `Reviews` table that references `Books`.
2. Print the number of books of each author with `groupCount`.
3. Use a SQLite file instead of H2.

## Next

[A web server](tut-25-webserver.html)
