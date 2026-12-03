# A database from Ring: the H2 database (a jar from Maven Central) through JDBC. The first run downloads the jar (about 2.5 MB) to ~/.ringjava/maven.
load "../../../bin/load/java.ring"

jMaven("com.h2database:h2:2.2.224")
oDb = jSqlConnect("jdbc:h2:mem:demo")

jSqlScript(oDb,"
	create table language (id int primary key, name varchar(40), released int);
	insert into language values (1, 'Ring', 2016);
	insert into language values (2, 'Java', 1995);
	insert into language values (3, 'C', 1972)
")

? "Languages older than 2000:"
for aRow in jSqlQuery(oDb,"select * from language where released < ? order by released",[2000])
	? "  " + aRow[:id] + "  " + aRow[:name] + "  " + aRow[:released]
next

jSqlExec(oDb,"update language set released = ? where name = ?",[2015,"Ring"])
? "Ring since " + jSqlValue(oDb,"select released from language where name = ?",["Ring"])
? "rows: " + jSqlValue(oDb,"select count(*) from language",[])
oDb.close()
