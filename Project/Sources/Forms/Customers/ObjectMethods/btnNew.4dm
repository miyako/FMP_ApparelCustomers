// btnNew — clears the detail pane and moves focus to the first enterable
// field (氏名); the button itself must not keep keyboard focus.

If (FORM Event.code=On Clicked)
	CustomersNew
	GOTO OBJECT(*; "inpName")
End if
