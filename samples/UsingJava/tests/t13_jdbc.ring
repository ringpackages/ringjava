load "testlib.ring"
using {
	"java.sql"
}
# JDBC helpers with a driver that has no database (data/fakedb.jar): the driver is found on the class path, values are sent and rows come back
jClasspath(currentdir() + "/data/fakedb.jar")

oDb = jSqlConnectAs("jdbc:fake:test","mahmoud","secret")
jtCheck("connection object",jInstanceOf(oDb,"java.sql.Connection"),true)
jtRaises('jSqlConnect("jdbc:other:x")',"No JDBC driver accepts")

# a statement that changes rows
jtCheck("exec count",jSqlExec(oDb,"insert into t values (?,?)",[1,"Ring"]),1)

# rows are lists of [name, value] pairs: aRow[:name]
aRows = jSqlQuery(oDb,"select * from people",[])
jtCheck("row count",len(aRows),3)
jtCheck("integer column",aRows[1][:id],1)
jtCheck("text column",aRows[2][:name],"Java")
jtCheck("double column",aRows[2][:score],9.25)
jtCheck("null is an empty text",aRows[1][:note],"")
jtCheck("text note",aRows[2][:note],"fast")
jtCheck("column names are in lower case",aRows[3][1][1],"id")

# values go to the ? marks (an integer, a text, a double)
aRow = jSqlQuery(oDb,"select ?,?,?",[42,"text",2.5])[1]
jtCheck("integer parameter",aRow[:p1],42)
jtCheck("text parameter",aRow[:p2],"text")
jtCheck("double parameter",aRow[:p3],2.5)
jtCheck("first value",jSqlValue(oDb,"select ?",[7]),7)

# a script
jtCheck("script statements",jSqlScript(oDb,"create table a(x int); insert into a values (';'); insert into a values (2)"),3)

# the whole JDBC through the generated classes
oStmt = oDb.prepareStatement("select * from people")
oRs = oStmt.executeQuery(NULL)
nRows = 0
while oRs.@next()
	nRows++
end
jtCheck("ResultSet loop",nRows,3)
oRs.close()
oDb.close()
jtSummary()
