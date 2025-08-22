# CreateDetailSheets

This lisp takes a selection of text objects and layout tab as a template, and produces a number of layout tabs equal to half of the text objects. Each layout has its name changed to the name of the 2 text items concatinated, both the viewports in the layout are focused on the location of either text item, and lastly the mtext on the layout beneath the viewport serves as a title for that detail so it is renamed to match the text selected.

Things to add before this is considered finished:
- 2 text items during selecton, 1 to use for short layout name, 1 to use as detail title. Or...
- Existing single text item processed into short and long form names **Ideal**
- Make entire lisp iterate text items in backwards order, for some reason autocad puts the selection items in reverse of X,Y order.
- Figure out why if the contents of the text item contain a # >10 w/ a white space it causes the mtext ssget "_X" to return nothing.

