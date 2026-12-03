load "testlib.ring"
# JavaDatabase on two real databases: H2 and SQLite (the jars come from Maven Central, or from ~/.ringjava/maven when they are there)
lOk = true
try
	jMaven("com.h2database:h2:2.2.224")
	jMaven("org.xerial:sqlite-jdbc:3.45.1.0")
catch
	? "SKIP: the JDBC drivers are not available: " + left(cCatchError,80)
	lOk = false
done
if lOk
	cFile = jProperty("java.io.tmpdir") + "/ringjava_t22.db"
	remove(cFile)
	runModel("jdbc:h2:mem:t22","h2")
	runModel("jdbc:sqlite:" + cFile,"sqlite")
	remove(cFile)
ok
jtSummary()

func runModel cUrl, cKind
	oBase = new JavaDatabase(cUrl,[
		["Customers",[
			["Id","int",1],
			["Name","string",0,[["required",1],["maxlength",40]]],
			["Age","int",0],
			["City","string",0,[["index",1]]],
			["Score","double",0]
		]],
		["Orders",[
			["Id","int",1],
			["CustomerId","int",0,[["references","Customers"],["ondelete","cascade"]]],
			["Total","double",0]
		]],
		["Enrollments",[
			["StudentId","int",1],
			["CourseId","int",1],
			["Grade","string",0,[["default","none"]]]
		]]
	])
	cName = cKind + ": "
	jtCheck(cName + "dialect",oBase.dialect(),cKind)
	nAnn = oBase.insert("Customers",[["Name","Ann"],["Age",31],["City","Cairo"],["Score",8.5]])
	nBob = oBase.insert("Customers",[["Name","Bob"],["Age",25],["City","Giza"],["Score",7]])
	nCy = oBase.insert("Customers",[["Name","Cy O'Neil"],["Age",40],["City","Cairo"],["Score",9.25]])
	jtCheck(cName + "generated keys",[nAnn,nBob,nCy],[1,2,3])
	jtCheck(cName + "count",oBase.count("Customers"),3)
	aRow = oBase.byKey("Customers",nCy)
	jtCheck(cName + "byKey",jDbValue(aRow,"Name"),"Cy O'Neil")
	jtCheck(cName + "column names are lower case",aRow[2][1],"name")
	jtCheck(cName + "double column",jDbValue(aRow,"Score"),9.25)
	jtCheck(cName + "no row",oBase.byKey("Customers",99),"")
	jtCheck(cName + "all",len(oBase.all("Customers")),3)
	jtCheck(cName + "where with parameters",len(oBase.where("Customers","Age > {0} AND City = {1}",[18,"Cairo"])),2)
	jtCheck(cName + "a parameter can be used twice",len(oBase.where("Customers","Age = {0} OR Age = {0}",[25])),1)
	jtCheck(cName + "text with a quote is a parameter",len(oBase.where("Customers","Name = {0}",["Cy O'Neil"])),1)
	jtCheck(cName + "no injection",len(oBase.where("Customers","Name = {0}",["x' OR '1'='1"])),0)
	jtCheck(cName + "update",oBase.update("Customers",nAnn,[["Age",32],["City","Giza"]]),1)
	jtCheck(cName + "updated",jDbValue(oBase.byKey("Customers",nAnn),"Age"),32)

	# queries as data
	aRows = oBase.query("Customers",[
		["where",["and",["Age",">",20],["City","in",["Cairo","Giza"]]]],
		["orderby",[["Age","desc"]]],
		["skip",1],
		["take",1],
		["select",["Name","Age"]]
	])
	jtCheck(cName + "query: skip, take, select",[len(aRows),jDbValue(aRows[1],"Name"),len(aRows[1])],[1,"Ann",2])
	jtCheck(cName + "query: startswith",len(oBase.query("Customers",[["where",["Name","startswith","B"]]])),1)
	jtCheck(cName + "query: contains",len(oBase.query("Customers",[["where",["Name","contains","ob"]]])),1)
	jtCheck(cName + "query: contains takes % literally",len(oBase.query("Customers",[["where",["Name","contains","%"]]])),0)
	# the key that the database made comes from the statement itself (JDBC generated keys, not max(key)): every insert gives its own key, also after a delete
	nFirst = oBase.insert("Customers",[["Name","K1"],["Age",1],["City","X"],["Score",1.5]])
	nSecond = oBase.insert("Customers",[["Name","K2"],["Age",2],["City","X"],["Score",1.5]])
	jtCheck(cName + "the key of an insert is the one of its row",[jDbValue(oBase.byKey("Customers",nFirst),"Name"),jDbValue(oBase.byKey("Customers",nSecond),"Name")],["K1","K2"])
	oBase.remove("Customers",nSecond)
	nThird = oBase.insert("Customers",[["Name","K3"],["Age",3],["City","X"],["Score",1.5]])
	jtCheck(cName + "the key of an insert after a delete is the one of its row",jDbValue(oBase.byKey("Customers",nThird),"Name"),"K3")
	oBase.remove("Customers",nThird)
	oBase.remove("Customers",nFirst)
	jtCheck(cName + "query: contains takes ! literally",len(oBase.query("Customers",[["where",["Name","contains","!"]]])),0)
	jtCheck(cName + "query: contains takes a backslash literally",len(oBase.query("Customers",[["where",["Name","startswith",char(92)]]])),0)
	for aBad in [["take","1 or 1=1"],["skip","2; drop table Customers"],["take",1.5],["skip",-1]]
		cError = ""
		try
			oBase.query("Customers",[aBad])
		catch
			cError = cCatchError
		done
		jtCheck(cName + "query: " + aBad[1] + " must be a whole number",substr(cError,"whole numbers") > 0,1)
	next
	jtCheck(cName + "query: or and not",len(oBase.query("Customers",[["where",["not",["or",["Age","<",30],["City","=","Cairo"]]]]])),1)
	jtCheck(cName + "query: in with no values",len(oBase.query("Customers",[["where",["Id","in",[]]]])),0)
	jtCheck(cName + "aggregate sum",oBase.sum("Customers","Age",[]),97)
	jtCheck(cName + "aggregate max",oBase.max("Customers","Age",[]),40)
	jtCheck(cName + "aggregate min with a condition",oBase.min("Customers","Age",["City","=","Cairo"]),40)
	jtCheck(cName + "countWhere",oBase.countWhere("Customers",["City","=","Giza"]),2)
	jtCheck(cName + "groupCount",oBase.groupCount("Customers","City",[]),[["Cairo",1],["Giza",2]])
	jtCheck(cName + "scalar",oBase.scalar("select count(*) from Customers where Age > {0}",[30]),2)
	jtCheck(cName + "sqlRows",len(oBase.sqlRows("select City, count(*) as n from Customers group by City",[])),2)
	jtCheck(cName + "execute",oBase.execute("update Customers set Score = Score + {0} where City = {1}",[1,"Giza"]),2)

	# relations
	oBase.insert("Orders",[["CustomerId",nAnn],["Total",10.5]])
	oBase.insert("Orders",[["CustomerId",nAnn],["Total",20]])
	oBase.insert("Orders",[["CustomerId",nBob],["Total",5]])
	jtCheck(cName + "children",len(oBase.children("Customers",nAnn,"Orders")),2)
	jtCheck(cName + "parent",jDbValue(oBase.parent("Orders",3,"Customers"),"Name"),"Bob")
	jtCheck(cName + "parent of nothing",oBase.parent("Orders",99,"Customers"),"")

	# a composite key and a default
	jtCheck(cName + "composite key is returned",oBase.insert("Enrollments",[["StudentId",1],["CourseId",7]]),[1,7])
	jtCheck(cName + "default value",jDbValue(oBase.byKey("Enrollments",[1,7]),"Grade"),"none")
	jtCheck(cName + "remove with a composite key",oBase.remove("Enrollments",[1,7]),1)

	# transactions
	oBase.begin()
	oBase.insert("Customers",[["Name","Temp"]])
	oBase.rollback()
	jtCheck(cName + "rollback",oBase.count("Customers"),3)
	oBase.begin()
	oBase.insert("Customers",[["Name","Kept"]])
	oBase.commit()
	jtCheck(cName + "commit",oBase.count("Customers"),4)

	# delete cascades to the orders (H2); SQLite needs PRAGMA foreign_keys
	if cKind = "sqlite"
		oBase.execute("PRAGMA foreign_keys = ON",[])
	ok
	jtCheck(cName + "remove",oBase.remove("Customers",nAnn),1)
	jtCheck(cName + "cascade",len(oBase.children("Customers",nAnn,"Orders")),0)
	jtCheck(cName + "tables",len(oBase.tables()),3)

	# errors
	cError = ""
	try
		oBase.all("Customers; drop table Orders")
	catch
		cError = cCatchError
	done
	jtCheck(cName + "a name is checked",substr(cError,"not a name") > 0,true)
	cError = ""
	try
		oBase.query("Customers",[["where",["Age","like",1]]])
	catch
		cError = cCatchError
	done
	jtCheck(cName + "unknown operator",substr(cError,"unknown operator") > 0,true)
	cError = ""
	try
		oBase.where("Customers","Age > {1}",[1])
	catch
		cError = cCatchError
	done
	jtCheck(cName + "missing value",substr(cError,"only 1") > 0,true)
	cError = ""
	try
		oBase.byKey("Nothing",1)
	catch
		cError = cCatchError
	done
	jtCheck(cName + "table not in the model",substr(cError,"not in the model") > 0,true)
	cError = ""
	try
		oBase.byKey("Enrollments",1)
	catch
		cError = cCatchError
	done
	jtCheck(cName + "key with too few values",substr(cError,"2 key column") > 0,true)
	oBase.close()
