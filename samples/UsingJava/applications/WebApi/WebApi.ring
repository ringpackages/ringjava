# A small web application: a to-do list with a web page and a JSON API, on JavaWebServer.
#   ring WebApi.ring            then open http://localhost:5080/
#   GET /api/todos   POST /api/todos (the text is the body)   DELETE /api/todos?id=1
#   ring WebApi.ring --selftest  starts the server on a free port and calls it with jHttpGet and the others
load "java.ring"

aTodos = []		# [id, text]
nNextId = 1

cAddress = "http://localhost:5080"
if jvSelfTestAsked()
	cAddress = "http://127.0.0.1:0"
ok
oServer = new JavaWebServer(cAddress)
oServer.onGet("/","page")
oServer.onGet("/api/todos","listTodos")
oServer.onPost("/api/todos","addTodo")
oServer.onDelete("/api/todos","deleteTodo")
cUrl = oServer.url()
jAutoClose()            # with --selftest: runs selfTest() and ends the program
? "Serving " + cUrl + "  (Ctrl+C to stop)"
oServer.run()

# ---------------------------------------------------------------- handlers

func page oRequest
	cHtml = "<html><body><h1>To-do list</h1><ul>"
	for aTodo in aTodos
		cHtml += "<li>" + aTodo[2] + " <a href='/api/todos?id=" + aTodo[1] + "'>(json)</a></li>"
	next
	cHtml += "</ul><p>POST /api/todos adds one, DELETE /api/todos?id=N removes one.</p></body></html>"
	return cHtml

func listTodos oRequest
	aList = []
	for aTodo in aTodos
		aList + [["id",aTodo[1]],["text",aTodo[2]]]
	next
	return jWebJson(aList)

func addTodo oRequest
	cText = trim(oRequest.body())
	if cText = ""
		return [400,"text/plain","The text of the to-do is empty"]
	ok
	aTodos + [nNextId,cText]
	nNextId++
	return [201,"text/plain","added " + (nNextId - 1)]

func deleteTodo oRequest
	nId = number(oRequest.query("id"))
	for nIndex = 1 to len(aTodos)
		if aTodos[nIndex][1] = nId
			del(aTodos,nIndex)
			return [200,"text/plain","deleted " + nId]
		ok
	next
	return [404,"text/plain","There is no to-do " + nId]

# ---------------------------------------------------------------- self test: the program is its own client

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aResult = jHttpGet(cUrl + "/api/todos")
	aChecks + ["empty list",aResult[2],"[]"]
	aResult = jHttpPost(cUrl + "/api/todos","write Ring code","text/plain")
	aChecks + ["created",aResult[1],201]
	jHttpPost(cUrl + "/api/todos","call Java","text/plain")
	aResult = jHttpPost(cUrl + "/api/todos","   ","text/plain")
	aChecks + ["empty text is a 400",aResult[1],400]
	aResult = jHttpGet(cUrl + "/api/todos")
	aChecks + ["the JSON list",aResult[2],'[{"id":1,"text":"write Ring code"},{"id":2,"text":"call Java"}]']
	aResult = jHttpSend("DELETE",cUrl + "/api/todos?id=1","","")
	aChecks + ["deleted",aResult[2],"deleted 1"]
	aResult = jHttpSend("DELETE",cUrl + "/api/todos?id=9","","")
	aChecks + ["missing is a 404",aResult[1],404]
	aResult = jHttpGet(cUrl + "/")
	aChecks + ["the web page lists the to-do",substr(aResult[2],"call Java") > 0,true]
	oServer.close()
	return aChecks
