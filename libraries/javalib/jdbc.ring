/*
	JavaLib - Databases (JDBC)

	jMaven("com.h2database:h2:2.2.224")                    the driver (any JDBC driver: SQLite, H2, PostgreSQL, MySQL ...)
	oDb = jSqlConnect("jdbc:h2:mem:test")                   a connection (java.sql.Connection)
	jSqlExec(oDb,"create table t(id int, name varchar(40))",[])
	jSqlExec(oDb,"insert into t values (?,?)",[1,"Ring"])
	j_aLoop8 = jSqlQuery(oDb,"select * from t where id > ?",[0])
	for aRow in j_aLoop8
		? aRow[:name]                                       # the columns are read by name (lower case)
	next
	oDb.close()

	The full JDBC (PreparedStatement, ResultSet, DatabaseMetaData, transactions) is there too: they are the generated classes of java.sql.
*/

# Connect to a database. The driver is found among the jars of the class path (also the ones that jMaven or jClasspath added).
func jSqlConnect  j_cUrl
	return jFinish(java_do("sqlconnect",[j_cUrl]))

# Connect to a database with a user name and a password
func jSqlConnectAs  j_cUrl, j_cUser, j_cPassword
	return jFinish(java_do("sqlconnect",[j_cUrl,j_cUser,j_cPassword]))

# Run INSERT / UPDATE / DELETE / CREATE ...: the number of rows that changed. aParams: the values of the ? marks.
func jSqlExec  j_oDb, j_cSql, j_aParams
	return java_do("sqlexec",jvJoin([j_oDb.nHandle,j_cSql],j_aParams))

# Run a SELECT: a list of rows. A row is a list of [name, value] pairs: aRow[:name] (names in lower case). A null is "".
func jSqlQuery  j_oDb, j_cSql, j_aParams
	return java_do("sqlquery",jvJoin([j_oDb.nHandle,j_cSql],j_aParams))

# Run many statements separated by ; (a script): the number of statements
func jSqlScript  j_oDb, j_cScript
	return java_do("sqlscript",[j_oDb.nHandle,j_cScript])

# The value of the first column of the first row of a SELECT ("" when there is no row)
func jSqlValue  j_oDb, j_cSql, j_aParams
	j_aRows = jSqlQuery(j_oDb,j_cSql,j_aParams)
	if len(j_aRows) = 0
		return ""
	ok
	return j_aRows[1][1][2]
