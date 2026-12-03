# SQLite in a file, with the sqlite-jdbc driver from Maven Central (it carries the native SQLite library inside its jar)
load "../../../bin/load/java.ring"

jMaven("org.xerial:sqlite-jdbc:3.45.1.0")
cFile = currentdir() + "/demo.db"
oDb = jSqlConnect("jdbc:sqlite:" + cFile)

jSqlExec(oDb,"create table if not exists note (id integer primary key, title text, stars real)",[])
jSqlExec(oDb,"delete from note",[])
jSqlExec(oDb,"insert into note (title, stars) values (?, ?)",["First note",4.5])
jSqlExec(oDb,"insert into note (title, stars) values (?, ?)",["Second note",3])
for aRow in jSqlQuery(oDb,"select * from note order by id",[])
	? "" + aRow[:id] + " " + aRow[:title] + " " + aRow[:stars]
next
? "average: " + jSqlValue(oDb,"select avg(stars) from note",[])
oDb.close()
remove(cFile)
