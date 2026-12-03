# Explore a list of sales with jQuery: filter by region and product, sort, and see the totals by product. The window is made with the builders.
load "java.ring"

using {
	"javax.swing.table"
}

# [region, product, units, unit price]
aSales = []
aRegions = ["North","South","East","West"]
aProducts = ["Ring book","Ring course","Java bridge","Coffee"]
aPrices = [30,120,80,4]
for nAt = 1 to 40
	nRegion = (nAt * 7) % 4 + 1
	nProduct = (nAt * 5) % 4 + 1
	aSales + [aRegions[nRegion],aProducts[nProduct],(nAt * 13) % 9 + 1,aPrices[nProduct]]
next

oWin = jWindow("Sales explorer",640,480)
oRegion = jCombo(["All regions","North","South","East","West"],"onRefresh")
oSearch = jField("",14,"onRefresh")
oSort = jCombo(["Product","Units","Revenue"],"onRefresh")
oModel = (new DefaultTableModel).@New([jArray("java.lang.String",["Region","Product","Units","Price","Revenue"]),0])
oTable = new JTable(oModel)
oTotals = jLabel(" ")
oByProduct = jLabel(" ")

oWin.add([jBorder(
		jScroll(oTable),
		jPad(jRow([jLabel("Region"),oRegion,jLabel("Product contains"),oSearch,jLabel("Sort by"),oSort],6),6),
		jPad(jColumn([oTotals,oByProduct],4),6),
		NULL,
		NULL
	),"Center"])
refresh()
jShow(oWin)
jAutoClose()
jMainLoop()

func refresh
	oQuery = jQuery(aSales)
	if oRegion.getSelectedIndex() > 0
		cRegion = oRegion.getSelectedItem()
		oQuery = oQuery.filter("x[1] = '" + cRegion + "'")
	ok
	cText = lower(trim(oSearch.getText()))
	if cText != ""
		oQuery = oQuery.filter("substr(lower(x[2]),'" + substr(cText,"'","' + char(39) + '") + "') > 0")
	ok
	cSort = oSort.getSelectedItem()
	if cSort = "Product"
		oQuery = oQuery.sortBy("x[2]").thenBy("x[1]")
	but cSort = "Units"
		oQuery = oQuery.sortByDesc("x[3]")
	else
		oQuery = oQuery.sortByDesc("x[3] * x[4]")
	ok
	aRows = oQuery.toList()
	oModel.setRowCount(0)
	for aRow in aRows
		oModel.addRow(jArray("java.lang.Object",[aRow[1],aRow[2],aRow[3],aRow[4],aRow[3] * aRow[4]]))
	next
	nTotal = jQuery(aRows).sum("x[3] * x[4]")
	oTotals.setText(" " + len(aRows) + " sales, " + jQuery(aRows).sum("x[3]") + " units, revenue " + nTotal)
	aGroups = jQuery(aRows).groupBy("x[2]").map("x[1] + ': ' + jQuery(x[2]).sum('x[3] * x[4]')").toList()
	oByProduct.setText(" " + jQuery(aGroups).join("   "))

func onRefresh aArgs
	refresh()

# the checks of --selftest: a list of [name, actual, expected]
func selfTest
	aChecks = []
	aChecks + ["all the sales",oModel.getRowCount(),40]
	oRegion.setSelectedIndex(1)
	refresh()
	aChecks + ["one region",oModel.getRowCount(),10]
	oRegion.setSelectedIndex(0)
	oSearch.setText("coffee")
	refresh()
	aChecks + ["a product",oModel.getRowCount(),10]
	oRegion.setSelectedIndex(1)
	refresh()
	aChecks + ["a product in a region",oModel.getRowCount(),0]
	oSearch.setText("o'brien")
	refresh()
	aChecks + ["a quote in the search is not an error",oModel.getRowCount(),0]
	oSearch.setText("")
	return aChecks
