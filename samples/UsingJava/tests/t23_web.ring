load "testlib.ring"
# JavaWebServer (the web server of the JDK) with jHttpGet and jHttpPost on the same program: the handlers run while the client waits

aSeen = []
oServer = new JavaWebServer(0)
oServer.onGet("/","home")
oServer.onGet("/hello","hello")
oServer.onGet("/user/:id","user")
oServer.onGet("/user/:id/post/:post","userPost")
oServer.onPost("/echo","echo")
oServer.onPost("/form","formPost")
oServer.onPut("/thing","thingPut")
oServer.onDelete("/thing","thingDelete")
oServer.onGet("/json","jsonApi")
oServer.onGet("/boom","boom")
oServer.onGet("/header","headerApi")
oServer.onGet("/empty","emptyApi")
oServer.notFound("missing")
cBase = oServer.url()

jtCheck("the address",left(cBase,17),"http://127.0.0.1:")

aAnswer = jHttpGet(cBase + "/")
jtCheck("text is html with status 200",aAnswer,[200,"<h1>Home</h1>"])
jtCheck("query string",jHttpGet(cBase + "/hello?name=Ring&n=2")[2],"Hello Ring 2")
jtCheck("query values are decoded",jHttpGet(cBase + "/hello?name=a%20b%26c")[2],"Hello a b&c ")
jtCheck("route parameter",jHttpGet(cBase + "/user/42")[2],"user 42")
jtCheck("two parameters",jHttpGet(cBase + "/user/7/post/abc")[2],"7/abc")
jtCheck("the path is matched whole",jHttpGet(cBase + "/user/7/post")[1],404)
jtCheck("post body",jHttpPost(cBase + "/echo","text from the client","text/plain"),[201,"you sent: text from the client"])
jtCheck("unicode body",jHttpPost(cBase + "/echo","héllo","text/plain")[2],"you sent: h" + char(195) + char(169) + "llo")
jtCheck("form fields",jHttpPost(cBase + "/form","a=1&b=two+words&c=%C3%A9","application/x-www-form-urlencoded")[2],"1|two words|" + char(195) + char(169))
jtCheck("put",jHttpSend("PUT",cBase + "/thing","new","text/plain"),[200,"put new"])
jtCheck("delete",jHttpSend("DELETE",cBase + "/thing","",""),[200,"deleted"])
jtCheck("json response",jHttpGet(cBase + "/json"),[200,'{"name":"Ann","tags":["a","b"],"n":3,"empty":[]}'])
jtCheck("a method that has no route",jHttpPost(cBase + "/hello","x","text/plain")[1],404)
jtCheck("not found handler",jHttpGet(cBase + "/nothing"),[404,"no page /nothing"])
jtCheck("an error in a handler is a 500",jHttpGet(cBase + "/boom")[1],500)
jtCheck("the answer does not tell the error",jHttpGet(cBase + "/boom")[2],"Internal Server Error")
oServer.showErrors(true)
jtCheck("showErrors(true) sends the text of the error",substr(jHttpGet(cBase + "/boom")[2],"Error (") > 0,true)
oServer.showErrors(false)
jtCheck("showErrors(false) again",jHttpGet(cBase + "/boom")[2],"Internal Server Error")
jtCheck("a response header",jHttpGet(cBase + "/header")[2],"ok")
jtCheck("no content",jHttpGet(cBase + "/empty"),[204,""])
jtCheck("requests counted",oServer.requests() >= 18,true)

# JSON text
jtCheck("json object",jJsonText([["a",1],["b","x"]]),'{"a":1,"b":"x"}')
jtCheck("json nested",jJsonText([["a",[1,2,[["k","v"]]]]]),'{"a":[1,2,{"k":"v"}]}')
jtCheck("json escapes",jJsonText("a" + char(34) + "b" + char(92) + nl),'"a' + char(92) + '"b' + char(92) + char(92) + char(92) + 'n"')
jtCheck("json empty list",jJsonText([]),"[]")


# a handler that is a client too: the request of the handler must not mix with the request that waits
oServer.onGet("/proxy","proxyApi")
jtCheck("a handler that calls jHttpGet",jHttpGet(cBase + "/proxy")[2],"via Hello in 2")
jtCheck("the same twice",jHttpGet(cBase + "/proxy")[2],"via Hello in 2")

# JSON: a list of rows is an array when jJsonArray says so; the control characters are escaped
jtCheck("rows that look like an object",jJsonText([["Ann","Cairo"],["Bob","Giza"]]),'{"Ann":"Cairo","Bob":"Giza"}')
jtCheck("jJsonArray makes an array of rows",jJsonText(jJsonArray([["Ann","Cairo"],["Bob","Giza"]])),'[["Ann","Cairo"],["Bob","Giza"]]')
jtCheck("jJsonArray inside an object",jJsonText([["rows",jJsonArray([["a","b"]])]]),'{"rows":[["a","b"]]}')
jtCheck("a list with one pair and one number is an array",jJsonText([["a",1],5]),'[["a",1],5]')
jtCheck("control characters",jJsonText("a" + char(8) + "b" + char(1) + "c"),'"a' + char(92) + 'u0008b' + char(92) + 'u0001c"')
oServer.close()
jtSummary()

func home oRequest
	return "<h1>Home</h1>"

func hello oRequest
	return "Hello " + oRequest.query("name") + " " + oRequest.query("n")

func user oRequest
	return "user " + oRequest.param("id")

func userPost oRequest
	return oRequest.param("id") + "/" + oRequest.param("post")

func echo oRequest
	return [201,"text/plain","you sent: " + oRequest.body()]

func formPost oRequest
	return oRequest.form("a") + "|" + oRequest.form("b") + "|" + oRequest.form("c")

func thingPut oRequest
	return "put " + oRequest.body()

func thingDelete oRequest
	return "deleted"

func jsonApi oRequest
	return jWebJson([["name","Ann"],["tags",["a","b"]],["n",3],["empty",[]]])

func boom oRequest
	return 1 / 0 + len(oRequest.nothing)

func headerApi oRequest
	oRequest.setHeader("X-Test","1")
	return "ok"

func emptyApi oRequest
	return [204,"text/plain",""]

func missing oRequest
	return [404,"text/plain","no page " + oRequest.path()]

func proxyApi oRequest
	return "via " + jHttpGet(cBase + "/hello?name=in&n=2")[2]
