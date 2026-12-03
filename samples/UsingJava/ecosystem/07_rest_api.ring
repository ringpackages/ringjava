# A small REST API: JavaDatabase keeps the notes (H2, in memory) and JavaWebServer answers the requests; the program also calls its own API.
# The first run downloads the H2 jar (about 2.5 MB) to ~/.ringjava/maven.
load "java.ring"

jMaven("com.h2database:h2:2.2.224")

oDatabase = new JavaDatabase("jdbc:h2:mem:notes",[
	["Notes",[ ["Id","int",1], ["Title","string",0,[["required",1]]], ["Done","int",0,[["default",0]]] ]]
])

oServer = new JavaWebServer(0)
oServer.onGet("/notes","listNotes")
oServer.onGet("/notes/:id","showNote")
oServer.onPost("/notes","addNote")
oServer.onPut("/notes/:id","finishNote")
oServer.onDelete("/notes/:id","deleteNote")
cBase = oServer.url()

? jHttpPost(cBase + "/notes","Write the documentation","text/plain")[2]
? jHttpPost(cBase + "/notes","Test on Linux","text/plain")[2]
? jHttpPost(cBase + "/notes","Publish the package","text/plain")[2]
? jHttpSend("PUT",cBase + "/notes/2","","")[2]
? jHttpSend("DELETE",cBase + "/notes/3","","")[2]
? jHttpGet(cBase + "/notes")[2]
? jHttpGet(cBase + "/notes/1")[2]
? jHttpGet(cBase + "/notes/9")[1]

oServer.close()
oDatabase.close()

func noteJson aRow
	return [["id",jDbValue(aRow,"id")],["title",jDbValue(aRow,"title")],["done",jDbValue(aRow,"done")]]

func listNotes oRequest
	aNotes = []
	for aRow in oDatabase.query("Notes",[["orderby",[["Id","asc"]]]])
		aNotes + noteJson(aRow)
	next
	return jWebJson(aNotes)

func showNote oRequest
	aRow = oDatabase.byKey("Notes",0 + oRequest.param("id"))
	if len(aRow) = 0
		return [404,"text/plain","no such note"]
	ok
	return jWebJson(noteJson(aRow))

func addNote oRequest
	nId = oDatabase.insert("Notes",[["Title",oRequest.body()]])
	return [201,"text/plain","created note " + nId]

func finishNote oRequest
	oDatabase.update("Notes",0 + oRequest.param("id"),[["Done",1]])
	return "finished"

func deleteNote oRequest
	oDatabase.remove("Notes",0 + oRequest.param("id"))
	return "deleted"
