// inpSearch — live filter while typing (Get edited text: the data source is
// only committed when the object loses focus).

If (FORM Event.code=On After Keystroke)
	Form.customerRows:=CustomersListRows(Get edited text)
End if
