---
title: "A database"
lead: JDBC with H2: the jar comes from Maven Central. Queries, parameters, transactions and metadata.
---

## What you will learn

- `jMaven` to download a package,
- `jSqlConnect`, `jSqlScript`, `jSqlQuery`, `jSqlValue`, `jSqlExec`,
- parameters (`?`) instead of text joined into SQL,
- a transaction that rolls back.

## The program

{{file:samples/UsingJava/tutorials/ch12_database.ring}}

{{output:samples/UsingJava/tutorials/ch12_database.ring}}

## How it works

`jMaven("com.h2database:h2:2.2.224")` downloads the jar and its dependencies the first time and puts them on the class path. A query gives a list of rows, each row a list of `[name, value]` pairs, so `aRow[:name]` finds a column. The values always go to the `?` marks: joining them into the SQL text is how SQL injection happens. In a transaction a failing statement undoes all the changes.

## Exercises

1. Add a table of customers and join it with the products.
2. Print the names of the columns of a table from its metadata.
3. Show that a rollback restores the old rows.

## Next

[JSON with Jackson](tut-13-json.html)
