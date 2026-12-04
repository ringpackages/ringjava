# The screenshots of the manual that need a window in a later state (a form that is filled, a list with items ...).
# `ringdoc shoot` runs each program in a temporary copy that has the code {injected} before the marker line, waits, photographs the window and closes the program.
# The list: [group, folder, program, png, delay in ms, marker line, injected code, file to delete]. {tab} and {nl} are a tab and a line feed.
# The plain shot of each window of a gallery (gui-01_hello_window.png ...) is made by the gallery itself: ringdoc shoot gui

func javaShots

	cGui = "samples/UsingJava/gui"
	cFx = "samples/UsingJava/ecosystem"
	cMarker = "jAutoClose()"
	aList = [
		["java",cGui,"01_hello_window.ring","gui-01_hello_window-clicked.png",2500,cMarker,"{nl}oButton.doClick(){nl}oButton.doClick(){nl}oButton.doClick(){nl}",""],
		["java",cGui,"02_form.ring","gui-02_form-filled.png",2500,cMarker,"{nl}oName.setText('Ann Taylor'){nl}oEmail.setText('ann@example.com'){nl}oCountry.setSelectedIndex(1){nl}oNews.setSelected(true){nl}",""],
		["java",cGui,"03_todo_list.ring","gui-03_todo_list-added.png",2500,cMarker,"{nl}oField.setText('Write the manual'){nl}oAdd.doClick(){nl}oList.setSelectedIndex(1){nl}",""],
		["java",cGui,"08_calculator.ring","gui-08_calculator-result.png",2500,cMarker,"{nl}cEntry = '1234.5'{nl}show(cEntry){nl}",""],
		["java",cGui,"09_editor.ring","gui-09_editor-text.png",2500,cMarker,"{nl}oArea.setText('RingJava lets Ring use Java.{nl}The window is a JFrame.{nl}The text area is a JTextArea.'){nl}",""],
		["java",cGui,"10_tree.ring","gui-10_tree-selected.png",2500,cMarker,"{nl}oTree.setSelectionRow(1){nl}",""],
		["java","samples/UsingJava/tutorials","ch16_window.ring","tut-ch16_window.png",2500,cMarker,"",""],
		["java","samples/UsingJava/tutorials","ch16_window.ring","tut-ch16_window-greeted.png",2500,cMarker,"{nl}oField.setText('Ann'){nl}oButton.doClick(){nl}",""],
		["java","samples/UsingJava/tutorials","ch17_controls.ring","tut-ch17_controls.png",2500,cMarker,"",""],
		["java","samples/UsingJava/tutorials","ch18_layouts.ring","tut-ch18_layouts.png",2500,cMarker,"",""],
		["java","samples/UsingJava/tutorials","ch19_menus_dialogs.ring","tut-ch19_menus_dialogs.png",2500,cMarker,"",""],
		["java","samples/UsingJava/tutorials","ch20_painting.ring","tut-ch20_painting.png",2500,cMarker,"",""],
		["java","samples/UsingJava/tutorials","ch21_animation.ring","tut-ch21_animation.png",2500,cMarker,"",""],
		["java","samples/UsingJava/tutorials","ch23_builders.ring","tut-ch23_builders.png",2500,cMarker,"",""],
		["java","samples/UsingJava/applications/EightQueens","EightQueens.ring","app-EightQueens.png",3000,cMarker,"{nl}oSolve.doClick(){nl}",""],
		["java",cFx,"05_javafx_hello.ring","fx-05_javafx_hello-clicked.png",4000,cMarker,"{nl}oButton.fire(){nl}oButton.fire(){nl}oButton.fire(){nl}",""]
	]
	for aShot in aList
		aShot[7] = substr(substr(aShot[7],"{nl}",nl),"{tab}",char(9))
	next
	return aList
