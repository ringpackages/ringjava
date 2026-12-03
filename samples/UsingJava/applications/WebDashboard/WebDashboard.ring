# A small web server with a window: start and stop it, and watch the requests. The handlers are Ring functions; the window shows what they did.
load "java.ring"

oWin = jWindow("Web dashboard",520,380)
oServer = NULL
cBase = ""
nHits = 0
oStart = jButton("Start","onStart")
oStop = jButton("Stop","onStop")
oStop.setEnabled(false)
oAddress = jLabel("not running")
oCount = jLabel("0 requests")
oLog = jTextArea("",12,40)
oLog.setEditable(false)

oWin.add([jBorder(
		jScroll(oLog),
		jPad(jRow([oStart,oStop,oAddress],8),6),
		jPad(oCount,6),
		NULL,
		NULL
	),"Center"])
jShow(oWin)
jAutoClose()
jMainLoop()
if not isnull(oServer)
	oServer.close()
ok

func onStart aArgs
	if isobject(oServer)
		return
	ok
	oServer = new JavaWebServer(0)
	oServer.onGet("/","pageHome")
	oServer.onGet("/time","pageTime")
	oServer.onGet("/hello/:name","pageHello")
	cBase = oServer.url()
	oAddress.setText(cBase)
	oStart.setEnabled(false)
	oStop.setEnabled(true)
	say("server started at " + cBase)

func onStop aArgs
	if isobject(oServer)
		oServer.close()
		oServer = NULL
	ok
	oAddress.setText("not running")
	oStart.setEnabled(true)
	oStop.setEnabled(false)
	say("server stopped")

func say cText
	oLog.append(cText + nl)
	oCount.setText("" + nHits + " requests")

func pageHome oRequest
	nHits++
	say("GET /")
	return "<h1>Web dashboard</h1><p>Try /time and /hello/Ring</p>"

func pageTime oRequest
	nHits++
	say("GET /time")
	return jWebJson([["time",date() + " " + time()]])

func pageHello oRequest
	nHits++
	say("GET " + oRequest.path())
	return "Hello " + oRequest.param("name")

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	oStart.doClick(NULL)
	aChecks + ["the address",left(cBase,7),"http://"]
	aChecks + ["a request",jHttpGet(cBase + "/hello/Ann")[2],"Hello Ann"]
	aChecks + ["the hits",nHits,1]
	oStop.doClick(NULL)
	aChecks + ["stopped",oAddress.getText(),"not running"]
	return aChecks
