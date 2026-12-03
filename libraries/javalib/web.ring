/*
	JavaLib - a web server for Ring programs (the jdk.httpserver of the JDK) and a few helpers for HTTP and JSON. The requests are handled by Ring functions.

	load "java.ring"
	oServer = new JavaWebServer("http://localhost:8080")
	oServer.onGet("/","home")
	oServer.onGet("/api/user/:id","userApi")
	oServer.onPost("/api/echo","echoApi")
	oServer.run()                                  # serve until stop() is called

	func home oRequest
		return "<h1>Hello from Ring</h1><p>You asked for " + oRequest.path() + "</p>"
	func userApi oRequest
		return jWebJson([["id",oRequest.param("id")],["name","Ann"]])
	func echoApi oRequest
		return [201,"text/plain","you sent: " + oRequest.body()]

	A handler gets a JavaRequest (method(), path(), queryString(), query("name"), param("name") for the :name parts of the route, body(), header("name"),
	form("name"), setHeader(name, value), exchange() = the com.sun.net.httpserver.HttpExchange) and returns a text (200, text/html),
	[status, contentType, text] or jWebJson(value). notFound("handler") answers the paths that no route has.

	The server runs on its own Java threads and the handlers run on the Ring thread, when the program pumps the requests: run() does it until stop(),
	serveOne(ms) handles one request (use it in your own loop, for example next to a window), and jWaitUntil("function",ms) or jSleep(ms)
	serve the requests while a program waits. A Ring program that is also the client has to wait this way (jHttpGet does).
*/

# ---------------------------------------------------------------- JSON

# The JSON text of a Ring value: a number, a text, a list of [name, value] pairs (an object) or any other list (an array). A list of rows that each are
# [text, value] looks like an object: make it an array with jJsonArray(rows).
func jJsonText  j_xValue
	if isnumber(j_xValue)
		return string(j_xValue)
	but isstring(j_xValue)
		return jvJsonString(j_xValue)
	but islist(j_xValue)
		if jvJsonIsObject(j_xValue)
			j_cOut = "{"
			j_nAt = 0
			for j_aPair in j_xValue
				j_nAt++
				if j_nAt > 1
					j_cOut += ","
				ok
				j_cOut += jvJsonString(j_aPair[1]) + ":" + jJsonText(j_aPair[2])
			next
			return j_cOut + "}"
		ok
		return jvJsonItems(j_xValue)
	but isobject(j_xValue) and isattribute(j_xValue,"jsItems")
		return jvJsonItems(j_xValue.jsItems)
	but isobject(j_xValue)
		return jvJsonString(j_xValue.toString())
	ok
	return "null"

# A list that is always written as a JSON array, also when its items are [text, value] pairs: jJsonArray(aRows)
func jJsonArray  j_aItems
	return new JavaJsonArray(j_aItems)

# true for a list of [name, value] pairs: every item has two values and the first is a text
func jvJsonIsObject  j_aList
	if len(j_aList) = 0
		return false
	ok
	for j_xItem in j_aList
		if not (islist(j_xItem) and len(j_xItem) = 2 and isstring(j_xItem[1]))
			return false
		ok
	next
	return true

func jvJsonItems  j_aItems
	j_cOut = "["
	j_nAt = 0
	for j_xItem in j_aItems
		j_nAt++
		if j_nAt > 1
			j_cOut += ","
		ok
		j_cOut += jJsonText(j_xItem)
	next
	return j_cOut + "]"

func jvJsonString  j_cText
	j_cText = substr(j_cText,"\","\\")
	j_cText = substr(j_cText,'"','\"')
	j_cText = substr(j_cText,nl,"\n")
	j_cText = substr(j_cText,char(13),"\r")
	j_cText = substr(j_cText,char(9),"\t")
	# the other control characters (0 to 31) are written as \u00XX
	for j_nCode = 0 to 31
		if j_nCode != 9 and j_nCode != 10 and j_nCode != 13 and substr(j_cText,char(j_nCode)) > 0
			j_cText = substr(j_cText,char(j_nCode),"\u00" + right("0" + hex(j_nCode),2))
		ok
	next
	return '"' + j_cText + '"'

# The response of a handler as JSON
func jWebJson  j_xValue
	return [200,"application/json",jJsonText(j_xValue)]

# ---------------------------------------------------------------- HTTP client

# The status and the body of a GET request: [200, "text"]. The callbacks of other threads run while it waits (a server of this program works).
func jHttpGet  j_cUrl
	return jvHttp(j_cUrl,"GET","","")

# A POST request with a body: [status, "text"]
func jHttpPost  j_cUrl, j_cBody, j_cContentType
	return jvHttp(j_cUrl,"POST",j_cBody,j_cContentType)

# A request of any method (PUT, DELETE ...): [status, "text"]
func jHttpSend  j_cMethod, j_cUrl, j_cBody, j_cContentType
	return jvHttp(j_cUrl,upper(j_cMethod),j_cBody,j_cContentType)

func jvHttp  j_cUrl, j_cMethod, j_cBody, j_cContentType
	jvWebInit()
	if isstring(oJavaHttpClient)
		oJavaHttpClient = jStatic("java.net.http.HttpClient","newHttpClient",[])
	ok
	j_oBuilder = jStatic("java.net.http.HttpRequest","newBuilder",[jStatic("java.net.URI","create",[j_cUrl])])
	if j_cContentType != ""
		j_oBuilder.header("Content-Type",j_cContentType)
	ok
	if j_cBody = "" and (j_cMethod = "GET" or j_cMethod = "DELETE")
		j_oPublisher = jStatic("java.net.http.HttpRequest$BodyPublishers","noBody",[])
	else
		j_oPublisher = jStatic("java.net.http.HttpRequest$BodyPublishers","ofString",[j_cBody])
	ok
	j_oBuilder.method(j_cMethod,j_oPublisher)
	# the future is local: a handler that runs while this call waits can make requests of its own
	j_oFuture = oJavaHttpClient.sendAsync([j_oBuilder.build(),jStatic("java.net.http.HttpResponse$BodyHandlers","ofString",[])])
	j_nEnd = java_now() + 30000
	while not j_oFuture.isDone()
		if java_now() > j_nEnd
			raise("Java Error: no answer from " + j_cUrl + " in 30 seconds")
		ok
		java_pump(10)
	end
	j_oResponse = j_oFuture.join()
	return [j_oResponse.statusCode(),j_oResponse.body()]

# The classes of the JDK that the web helpers use (once)
func jvWebInit
	if lJavaWebReady
		return true
	ok
	lJavaWebReady = true
	for j_cPackage in ["java.lang","java.io","java.util","java.net","java.net.http","com.sun.net.httpserver"]
		jImport(j_cPackage)
	next
	return true

# ---------------------------------------------------------------- the request of a handler
# [[name, value], ...] of a text a=1&b=two%20words (the names and values are decoded)
func jvWebPairs  j_cText
	j_aOut = []
	if j_cText = ""
		return j_aOut
	ok
	for j_cPart in str2list(substr(j_cText,"&",nl))
		j_nEqual = substr(j_cPart,"=")
		if j_nEqual > 0
			j_aOut + [jvWebDecode(left(j_cPart,j_nEqual - 1)),jvWebDecode(substr(j_cPart,j_nEqual + 1))]
		but j_cPart != ""
			j_aOut + [jvWebDecode(j_cPart),""]
		ok
	next
	return j_aOut

func jvWebDecode  j_cText
	return jStatic("java.net.URLDecoder","decode",[j_cText,"UTF-8"])

func jvWebFind  j_aPairs, j_cName
	for j_aPair in j_aPairs
		if j_aPair[1] = j_cName
			return j_aPair[2]
		ok
	next
	return ""

# What the callback of the JDK server runs on the Ring thread: the request goes to the server with the number nServer
func jvWebDispatch  j_nServer
	jvWebHandle(j_nServer,aJavaArgs[1])
	return 0



# Does the pattern of a route match the path? The parts :name give the list of [name, value]; false when it does not match
func jvWebMatch  j_cPattern, j_cPath
	j_aPattern = str2list(substr(j_cPattern,"/",nl))
	j_aPath = str2list(substr(j_cPath,"/",nl))
	if len(j_aPattern) != len(j_aPath)
		return false
	ok
	j_aFound = []
	for j_nAt = 1 to len(j_aPattern)
		if left(j_aPattern[j_nAt],1) = ":" and len(j_aPattern[j_nAt]) > 1
			j_aFound + [substr(j_aPattern[j_nAt],2),jvWebDecode(j_aPath[j_nAt])]
		but j_aPattern[j_nAt] != j_aPath[j_nAt]
			return false
		ok
	next
	return j_aFound

# The request of the JDK on the Ring thread: find the route of the server, run the handler, send the answer.
# The state of the servers is in the list aJavaWebServers ([routes, the handler for what no route has, the number of requests, the server of the JDK, the callback, show the errors])
# and not in the objects, because Ring copies an object when it is put in a list.
func jvWebHandle  j_nServer, j_oExchange
	aJavaWebServers[j_nServer][3] = aJavaWebServers[j_nServer][3] + 1
	j_oRequest = new JavaRequest(j_oExchange)
	j_cMethod = j_oRequest.method()
	j_cPath = j_oRequest.path()
	j_cFound = ""
	for j_aRoute in aJavaWebServers[j_nServer][1]
		if j_aRoute[1] = j_cMethod
			j_xMatch = jvWebMatch(j_aRoute[2],j_cPath)
			if islist(j_xMatch)
				j_cFound = j_aRoute[3]
				j_oRequest.rq_aParams = j_xMatch
				exit
			ok
		ok
	next
	if j_cFound = ""
		j_cFound = aJavaWebServers[j_nServer][2]
	ok
	j_xResponse = [404,"text/plain","Not found: " + j_cMethod + " " + j_cPath]
	if j_cFound != ""
		try
			j_xResponse = call j_cFound(j_oRequest)
		catch
			# the error goes to the console of the server; the client gets the text of it only when showErrors(true) was called (file names and lines are not for the client)
			? "[RingJava] error in the handler " + j_cFound + " for " + j_cMethod + " " + j_cPath + ": " + cCatchError
			j_xResponse = [500,"text/plain","Internal Server Error"]
			if aJavaWebServers[j_nServer][6]
				j_xResponse = [500,"text/plain","Error: " + cCatchError]
			ok
		done
	ok
	try
		if isstring(j_xResponse)
			j_oRequest.respond(200,"text/html",j_xResponse)
		but islist(j_xResponse) and len(j_xResponse) = 3
			j_oRequest.respond(j_xResponse[1],j_xResponse[2],j_xResponse[3])
		else
			j_oRequest.respond(500,"text/plain","The handler must return a text or [status, contentType, text]")
		ok
	catch
		j_oExchange.close()
	done

class JavaRequest

	rq_oExchange = NULL
	rq_aParams = []
	rq_cBodyText = ""
	rq_lBodyRead = false
	rq_aQuery = []
	rq_aForm = []
	rq_lFormRead = false

	# A request that the server received: its HttpExchange
	func init  rq_oNew
		rq_oExchange = rq_oNew
		rq_aQuery = jvWebPairs(queryString())

	# the HttpExchange of the JDK, for everything else
	func exchange
		return rq_oExchange

	# the HTTP method: "GET", "POST" ...
	func method
		return rq_oExchange.getRequestMethod()

	# the path of the address, without the query string: "/api/echo"
	func path
		return rq_oExchange.getRequestURI().getRawPath()

	# the whole query string: "q=ring&page=2"
	func queryString
		cQuery = rq_oExchange.getRequestURI().getRawQuery()
		if isstring(cQuery)
			return cQuery
		ok
		return ""

	# a value of the query string ("" when there is none): /search?q=ring --> query("q")
	func query  cName
		return jvWebFind(rq_aQuery,cName)

	# the part :name of the route that matched: the route "/user/:id" and the path "/user/7" give param("id") = "7"
	func param  cName
		return jvWebFind(rq_aParams,cName)

	# the body of the request as a text
	func body
		if not rq_lBodyRead
			rq_lBodyRead = true
			oBytes = rq_oExchange.getRequestBody().readAllBytes()
			rq_cBodyText = jNew("java.lang.String",[oBytes,"UTF-8"]).toString()
		ok
		return rq_cBodyText

	# the value of a header of the request ("" when there is none)
	func header  cName
		cValue = rq_oExchange.getRequestHeaders().getFirst(cName)
		if isstring(cValue)
			return cValue
		ok
		return ""

	# the value of a field of a posted form (application/x-www-form-urlencoded)
	func form  cName
		if not rq_lFormRead
			rq_lFormRead = true
			rq_aForm = jvWebPairs(body())
		ok
		return jvWebFind(rq_aForm,cName)

	# add a header to the response
	func setHeader  cName, cValue
		rq_oExchange.getResponseHeaders().add(cName,cValue)

	# send the response now: the status code, the content type and the text
	func respond  nStatus, cType, cText
		rq_oExchange.getResponseHeaders().set("Content-Type",cType + "; charset=utf-8")
		oBytes = jNew("java.lang.String",[cText]).@getBytes("UTF-8")
		nLength = len(oBytes)
		if nStatus = 204 or nStatus = 304 or method() = "HEAD"
			nLength = -1
		but nLength = 0
			nLength = -1
		ok
		rq_oExchange.sendResponseHeaders(nStatus,nLength)
		if nLength != -1
			oOut = rq_oExchange.getResponseBody()
			oOut.write(oBytes)
			oOut.close()
		else
			rq_oExchange.close()
		ok

class JavaWebServer

	ws_nNumber = 0
	ws_cAddress = ""
	ws_lRunning = false

	# start the server at j_xUrl: "http://localhost:8080", or a port number (0 chooses a free port: see url())
	func init  j_xUrl
		j_cHost = "127.0.0.1"
		j_nPort = 0
		if isnumber(j_xUrl)
			j_nPort = j_xUrl
		else
			j_cRest = j_xUrl
			j_nAt = substr(j_cRest,"://")
			if j_nAt > 0
				j_cRest = substr(j_cRest,j_nAt + 3)
			ok
			j_nSlash = substr(j_cRest,"/")
			if j_nSlash > 0
				j_cRest = left(j_cRest,j_nSlash - 1)
			ok
			j_nColon = substr(j_cRest,":")
			if j_nColon > 0
				j_cHost = left(j_cRest,j_nColon - 1)
				j_nPort = 0 + substr(j_cRest,j_nColon + 1)
			else
				j_cHost = j_cRest
			ok
			if j_cHost = "localhost"
				j_cHost = "127.0.0.1"
			ok
		ok
		jvWebInit()
		j_oAddress = jNew("java.net.InetSocketAddress",[j_cHost,j_nPort])
		j_oServer = jStatic("com.sun.net.httpserver.HttpServer","create",[j_oAddress,0])
		j_oCallback = jCallback("jvWebDispatch(" + (len(aJavaWebServers) + 1) + ")")
		aJavaWebServers + [[],"",0,j_oServer,j_oCallback,false]
		ws_nNumber = len(aJavaWebServers)
		# a pool of threads: a handler that waits for the Ring program (or makes a request of its own) must not stop the server from reading the next request
		j_oServer.setExecutor(jStatic("java.util.concurrent.Executors","newCachedThreadPool",[]))
		j_oServer.createContext(["/",j_oCallback])
		j_oServer.start()
		ws_cAddress = "http://" + j_cHost + ":" + j_oServer.getAddress().getPort()

	# the real address: "http://127.0.0.1:50321"
	func url
		return ws_cAddress

	# the number of requests that were handled
	func requests
		return aJavaWebServers[ws_nNumber][3]

	# the Ring function cHandler answers the requests of the method cMethod to the path cPath (":name" is a part that any text can fill)
	func route  cMethod, cPath, cHandler
		aJavaWebServers[ws_nNumber][1] + [upper(cMethod),cPath,cHandler]
		return self

	# The Ring function cHandler answers the GET requests of the path cPath
	func onGet  cPath, cHandler
		return route("GET",cPath,cHandler)

	# The Ring function cHandler answers the POST requests of the path cPath
	func onPost  cPath, cHandler
		return route("POST",cPath,cHandler)

	# The Ring function cHandler answers the PUT requests of the path cPath
	func onPut  cPath, cHandler
		return route("PUT",cPath,cHandler)

	# The Ring function cHandler answers the DELETE requests of the path cPath
	func onDelete  cPath, cHandler
		return route("DELETE",cPath,cHandler)

	# Send the text of the error of a handler to the client in the answer 500 (true; the default is false: the answer says only "Internal Server Error" and the text is printed by the server)
	func showErrors  lShow
		aJavaWebServers[ws_nNumber][6] = lShow
		return self

	# the Ring function cHandler answers the requests that no route has
	func notFound  cHandler
		aJavaWebServers[ws_nNumber][2] = cHandler
		return self

	# handle the requests that wait, for up to nMilliseconds; true when a request was handled
	func serveOne  nMilliseconds
		return jPump(nMilliseconds) > 0

	# serve requests until stop() is called
	func run
		ws_lRunning = true
		while ws_lRunning
			jPump(100)
		end

	# make run() end (call it from a handler)
	func stop
		ws_lRunning = false

	# stop serving and shut the server down
	func close
		ws_lRunning = false
		aJavaWebServers[ws_nNumber][4].stop(0)

# A list that jJsonText writes as an array (see jJsonArray)
class JavaJsonArray

	jsItems = []

	func init  pItems
		jsItems = pItems
