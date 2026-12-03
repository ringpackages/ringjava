# A contacts book in a database (H2) with JavaDatabase: a console menu.
#   ring Contacts.ring            ring Contacts.ring --selftest
load "java.ring"

jMaven("com.h2database:h2:2.2.224")
aSchema = [["Contacts",[["Id","int",1],["Name","string",0],["Phone","string",0],["City","string",0]]]]
cUrl = "jdbc:h2:./contacts"
if jvSelfTestAsked()
	cUrl = "jdbc:h2:mem:contacts"
ok
oDb = new JavaDatabase(cUrl,aSchema)
jAutoClose()            # with --selftest: runs selfTest() and ends the program

while true
	? nl + "1 add  2 list  3 find by city  4 delete  0 quit"
	cChoice = trim(ask("> "))
	switch cChoice
	on "1"
		cName = trim(ask("Name: "))
		cPhone = trim(ask("Phone: "))
		cCity = trim(ask("City: "))
		oDb.insert("Contacts",[["Name",cName],["Phone",cPhone],["City",cCity]])
	on "2"
		showRows(oDb.all("Contacts"))
	on "3"
		showRows(oDb.where("Contacts","City = {0}",[trim(ask("City: "))]))
	on "4"
		oDb.remove("Contacts",number(ask("Id: ")))
	on "0"
		exit
	on ""
		exit            # the end of the input
	off
end
oDb.close()

# show a prompt and read a line
func ask cPrompt
	see cPrompt
	give cLine
	return cLine

func showRows aRows
	for aRow in aRows
		? "" + jDbValue(aRow,"Id") + "  " + jDbValue(aRow,"Name") + "  " + jDbValue(aRow,"Phone") + "  " + jDbValue(aRow,"City")
	next
	? "" + len(aRows) + " contact(s)"

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oDb.insert("Contacts",[["Name","Ann"],["Phone","111"],["City","Cairo"]])
	nBob = oDb.insert("Contacts",[["Name","Bob"],["Phone","222"],["City","Giza"]])
	oDb.insert("Contacts",[["Name","Cy"],["Phone","333"],["City","Cairo"]])
	aChecks + ["three contacts",oDb.count("Contacts"),3]
	aChecks + ["find by city",len(oDb.where("Contacts","City = {0}",["Cairo"])),2]
	oDb.update("Contacts",nBob,[["City","Cairo"]])
	aChecks + ["after the update",len(oDb.where("Contacts","City = {0}",["Cairo"])),3]
	oDb.remove("Contacts",nBob)
	aChecks + ["after the delete",oDb.count("Contacts"),2]
	return aChecks
