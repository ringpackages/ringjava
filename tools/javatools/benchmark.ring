# The cost of the calls between Ring and Java: ring tools/javatools/benchmark.ring
# It prints the time of each kind of call (the numbers depend on the computer; compare them with the same program before and after a change).
load "java.ring"

using {
	"java.util"
	"java.lang"
}

nN = 20000
oList = new ArrayList
oSB = new StringBuilder
oList.add(oSB)
timeit("method call, no value (list.size())",nN,"for i = 1 to nN oList.size() next")
timeit("method call, a number (list.add(i))",nN,"for i = 1 to nN oList.add(i) next")
timeit("method call, a text (Integer.parseInt)",nN,"for i = 1 to nN Integer.parseInt('42') next")
timeit("static call (Math.max)",nN,"for i = 1 to nN Math.max(i,5) next")
timeit("call that returns an object (list.get)",nN,"for i = 1 to nN oX = oList.@get(0) next")
timeit("call that returns this (sb.append)",nN,"for i = 1 to nN oSB.append('x') next")
timeit("callMethod()",nN,"for i = 1 to nN oList.callMethod('size',[]) next")
timeit("new X",nN,"for i = 1 to nN oX = new StringBuilder next")
timeit("new X(value)",nN,"for i = 1 to nN oX = new StringBuilder('abc') next")
oBig = new ArrayList
for i = 1 to 1000
	oBig.add(i)
next
timeit("1000 items to a Ring list (toList), 100 times",100,"for k = 1 to 100 a = oBig.toList() next")

func timeit cName, nRuns, cCode
	nStart = clock()
	eval(cCode)
	nMs = (clock() - nStart) / clockspersecond() * 1000
	? cName + ": " + (floor(nMs * 1000 / nRuns * 100) / 100) + " us"
