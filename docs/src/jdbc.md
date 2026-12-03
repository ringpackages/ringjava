---
title: Databases (JDBC)
lead: The whole of java.sql is generated (Connection, PreparedStatement, ResultSet, DatabaseMetaData), and a few functions make the common work short.
---

The whole of `java.sql` is generated (`Connection`, `PreparedStatement`, `ResultSet`, `DatabaseMetaData`), and a few functions make the common work short. A driver is a jar:
`jMaven("com.h2database:h2:2.2.224")`, `"org.xerial:sqlite-jdbc:3.45.1.0"`, `"org.postgresql:postgresql:42.7.3"`, `"com.mysql:mysql-connector-j:8.3.0"`.

```ring
load "java.ring"
jMaven("com.h2database:h2:2.2.224")
oDb = jSqlConnect("jdbc:h2:mem:demo")
jSqlExec(oDb,"create table t(id int, name varchar(40))",[])
jSqlExec(oDb,"insert into t values (?,?)",[1,"Ring"])
for aRow in jSqlQuery(oDb,"select * from t where id > ?",[0])
	? aRow[:name]
next
oDb.close()
```

| Function | Meaning |
| --- | --- |
| `jSqlConnect(cUrl)`, `jSqlConnectAs(cUrl,cUser,cPassword)` | a `java.sql.Connection` |
| `jSqlExec(oDb,cSql,aParams)` | INSERT, UPDATE, DELETE, CREATE: the number of rows that changed |
| `jSqlQuery(oDb,cSql,aParams)` | a SELECT: a list of rows; a row is a list of `[name, value]` pairs, so `aRow[:name]` works (names in lower case) |
| `jSqlValue(oDb,cSql,aParams)` | the first column of the first row |
| `jSqlScript(oDb,cScript)` | several statements separated by `;` |

`aParams` are the values of the `?` marks (integers, doubles, texts, Java objects). A database null is an empty text; numbers are Ring numbers; dates and other types are texts.

**Why not `DriverManager.getConnection`?** `DriverManager` only sees the drivers of the class loader of the caller, and the jars that a Ring program adds are loaded later. `jSqlConnect` finds the driver itself
(`ServiceLoader`) on the class path of the program. The objects of the driver (the connection, the statements) are wrapped in the Ring class of the widest public interface they implement
(`Connection`, `ResultSet`), so `oDb.prepareStatement(...)` works. Methods of `java.sql` follow the usual rules: `executeQuery(NULL)` for the version without a statement text,
`@next()` for `ResultSet.next`.

`t13_jdbc.ring` tests the functions with a driver that has no database (`tests/data/fakedb.jar`).
