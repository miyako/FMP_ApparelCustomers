// lbVisits — a new selected row loads the detail pane.

If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		VisitsLoadDetail(Form.selectedRow.ID)
	End if
End if
