# A web server and a client in one program: the handlers are Ring functions
load "java.ring"

oServer = new JavaWebServer(0)                     # port 0: a free port
oServer.onGet("/","home")
oServer.onGet("/hello/:name","hello")
oServer.onPost("/add","addNumbers")
oServer.onGet("/people","people")
oServer.notFound("missing")

cBase = oServer.url()
? "server at " + left(cBase,17) + "..."

aAnswer = jHttpGet(cBase + "/")
? "" + aAnswer[1] + " " + aAnswer[2]

aAnswer = jHttpGet(cBase + "/hello/Ring")
? "" + aAnswer[1] + " " + aAnswer[2]

aAnswer = jHttpPost(cBase + "/add","a=20&b=22","application/x-www-form-urlencoded")
? "" + aAnswer[1] + " " + aAnswer[2]

aAnswer = jHttpGet(cBase + "/people")
? "" + aAnswer[1] + " " + aAnswer[2]

aAnswer = jHttpGet(cBase + "/nothing")
? "" + aAnswer[1] + " " + aAnswer[2]

oServer.close()

func home oRequest
	return "Welcome"

func hello oRequest
	return "Hello " + oRequest.param("name")

func addNumbers oRequest
	return "" + (0 + oRequest.form("a") + oRequest.form("b"))

func people oRequest
	return jWebJson([
		[ "people", [
			[["name","Ann"],["age",31]],
			[["name","Bob"],["age",25]]
		] ]
	])

func missing oRequest
	return [404,"text/plain","no page " + oRequest.path()]
