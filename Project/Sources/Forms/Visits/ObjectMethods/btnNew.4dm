// btnNew — clears the detail pane and moves focus to the first field of the
// input form (顧客 dropdown); the button itself must not keep keyboard focus.

If (FORM Event.code=On Clicked)
	VisitsNew
	GOTO OBJECT(*; "drpDCustomer")
End if
